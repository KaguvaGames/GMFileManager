// GMFileManager: the GML API (spec.gmidl) for Windows, macOS, Linux and iOS.
// File work is in fm_fs.cpp; folders and dialogs in the platform files (fm_platform_desktop.cpp + fm_folders_*,
// src/ios/GMFileManager_ios.mm).
//
// Rules kept everywhere:
// - every async function calls its callback exactly once, also when it fails before starting;
// - callbacks go through extgen's GMFunction::call (queued, delivered on the game thread next frame);
// - one dialog at a time (Busy), any number of copies / listings;
// - file_manager_shutdown (finish_fn) cancels everything and joins the worker threads.
#include "GMFileManager_native.h"
#include "fm_common.h"

#include <map>
#include <mutex>
#include <thread>

using gm::wire::GMBuffer;
using gm::wire::GMFunction;

namespace
{
    constexpr const char* kVersion = "1.0.0";

    std::atomic<std::int32_t> g_next_id{ 1 };
    std::int32_t next_id()
    {
        std::int32_t id = g_next_id.fetch_add(1);
        if (id <= 0)  // wrapped after 2^31 requests
        {
            g_next_id.store(2);
            id = 1;
        }
        return id;
    }

    std::once_flag g_started;
    void ensure_started()
    {
        std::call_once(g_started, [] { fm::platform::startup(); });
    }

    // ---- async jobs (copy_async, list) -------------------------------------------------------------------------
    struct Job
    {
        std::int32_t id = 0;
        std::atomic<bool> cancel{ false };
        std::atomic<bool> done{ false };
        std::thread thread;
    };

    std::mutex g_jobs_mutex;
    std::map<std::int32_t, std::shared_ptr<Job>> g_jobs;

    // Joins jobs that have finished (a job can't join its own thread). Call with g_jobs_mutex held.
    void reap_jobs_locked()
    {
        for (auto it = g_jobs.begin(); it != g_jobs.end();)
        {
            if (it->second->done.load())
            {
                if (it->second->thread.joinable()) it->second->thread.join();
                it = g_jobs.erase(it);
            }
            else ++it;
        }
    }

    void start_job(const std::shared_ptr<Job>& job, std::function<void(Job&)> work)
    {
        std::lock_guard<std::mutex> lock(g_jobs_mutex);
        reap_jobs_locked();
        g_jobs[job->id] = job;
        job->thread = std::thread([job, work = std::move(work)] {
            work(*job);
            job->done.store(true);
        });
    }

    // ---- dialogs --------------------------------------------------------------------------------------------------
    struct ActiveDialog
    {
        std::int32_t id = 0;
        std::int32_t kind = fm::KindOpen;
        GMFunction callback;
        std::atomic<bool> fired{ false };
        std::vector<std::uint8_t> bytes;  // SaveBuffer on desktop: written once the user chose a path
        bool has_bytes = false;
        std::string source;               // Export on desktop: copied once the user chose a path
        std::string temp_dir;             // iOS SaveBuffer: deleted when the dialog ends
    };

    std::mutex g_dialog_mutex;
    std::shared_ptr<ActiveDialog> g_dialog;

    gm_structs::FileDialogResult make_dialog_result(std::int32_t id, std::int32_t kind, std::int32_t error, std::string message)
    {
        gm_structs::FileDialogResult r{};
        r.request = id;
        r.kind = kind;
        r.error = error;
        r.success = error == fm::Ok;
        r.cancelled = error == fm::Cancelled;
        r.message = std::move(message);
        return r;
    }

    // Ends a dialog exactly once: builds the result, calls the callback, frees the slot
    void finish_dialog(const std::shared_ptr<ActiveDialog>& d, fm::DialogOutcome out)
    {
        if (d->fired.exchange(true)) return;

        // Desktop save dialogs for SaveBuffer / Export: do the write now
        if (out.error == fm::Ok && !out.locations.empty() && (d->kind == fm::KindSaveBuffer || d->kind == fm::KindExport) &&
            !fm::platform::export_is_final())
        {
            std::string msg;
            if (d->has_bytes)
            {
                const double w = fm::write(out.locations[0], d->bytes.data(), static_cast<double>(d->bytes.size()), false, msg);
                if (w < 0) { out.error = static_cast<std::int32_t>(w); out.message = msg; }
            }
            else if (!d->source.empty())
            {
                const auto r = fm::copy(d->source, out.locations[0], true, msg, nullptr, nullptr);
                if (r != fm::Ok) { out.error = r; out.message = msg; }
            }
        }

        auto r = make_dialog_result(d->id, d->kind, out.error, out.message);
        if (out.error == fm::Ok)
        {
            r.locations = std::move(out.locations);
            r.names = std::move(out.names);
            while (r.names.size() < r.locations.size())
            {
                const std::string& loc = r.locations[r.names.size()];
                std::string trimmed = loc;
                while (trimmed.size() > 1 && (trimmed.back() == '/' || trimmed.back() == '\\')) trimmed.pop_back();
                const auto slash = trimmed.find_last_of("/\\");
                r.names.push_back(slash == std::string::npos ? trimmed : trimmed.substr(slash + 1));
            }
            if (!r.locations.empty()) r.location = r.locations[0];
            if (r.locations.empty())
            {
                r.success = false;
                r.error = fm::Cancelled;
                r.cancelled = true;
                r.message = "nothing picked";
            }
        }
        if (!d->temp_dir.empty())
        {
            std::string msg;
            fm::remove(d->temp_dir, true, msg);
        }
        {
            std::lock_guard<std::mutex> lock(g_dialog_mutex);
            if (g_dialog == d) g_dialog.reset();
        }
        if (d->callback) d->callback.call(r);
    }

    // Fails a dialog call before it starts: the callback still comes (next frame), and the call returns the error
    std::int32_t reject_dialog(const GMFunction& callback, std::int32_t kind, std::int32_t error, std::string message)
    {
        const std::int32_t id = next_id();
        if (callback) callback.call(make_dialog_result(id, kind, error, message));
        return fm::fail(error, std::move(message));
    }

    std::int32_t start_dialog(std::int32_t kind, const std::optional<gm_structs::FileDialogOptions>& options, const GMFunction& callback,
                              const std::string& source, const std::uint8_t* bytes, size_t byte_count, bool has_bytes)
    {
        ensure_started();
        fm::clear_error();
        if (!callback) return fm::fail(fm::InvalidArgument, "no callback");

        fm::DialogRequest req;
        req.kind = kind;
        if (options)
        {
            req.title = options->title.value_or("");
            req.filters = fm::parse_filters(options->filters.value_or(""));
            req.default_path = fm::normalize(options->default_path.value_or(""));
            req.default_name = options->default_name.value_or("");
            req.multiple = options->multiple.value_or(false);
            req.persist = options->persist.value_or(true);
        }
        if (kind == fm::KindOpen && req.multiple) req.kind = fm::KindOpenMultiple;

        if (!fm::platform::dialog_supported(req.kind))
            return reject_dialog(callback, kind, fm::Unsupported, std::string("this dialog is not available on ") + fm::platform::name());

        auto d = std::make_shared<ActiveDialog>();
        d->kind = kind;
        d->callback = callback;
        {
            std::lock_guard<std::mutex> lock(g_dialog_mutex);
            if (g_dialog) return reject_dialog(callback, kind, fm::Busy, "a dialog is already open");
            d->id = next_id();
            g_dialog = d;
        }
        req.id = d->id;

        if (kind == fm::KindSaveBuffer || kind == fm::KindExport)
        {
            if (req.default_name.empty())
            {
                const auto slash = source.find_last_of("/\\");
                req.default_name = source.empty() ? "file.dat" : (slash == std::string::npos ? source : source.substr(slash + 1));
            }
            if (fm::platform::export_is_final())
            {
                // iOS: the export sheet needs a real file with the final name
                if (has_bytes)
                {
                    std::int32_t err = fm::Ok;
                    const std::string dir = fm::platform::known_folder(fm::Temp, err) + "gmfilemanager_export_" + std::to_string(d->id);
                    std::string msg;
                    fm::make_dir(dir, true, msg);
                    const std::string tmp = dir + "/" + req.default_name;
                    const double w = fm::write(tmp, bytes, static_cast<double>(byte_count), false, msg);
                    d->temp_dir = dir;
                    if (w < 0)
                    {
                        fm::DialogOutcome out;
                        out.error = static_cast<std::int32_t>(w);
                        out.message = msg;
                        finish_dialog(d, std::move(out));
                        return fm::fail(static_cast<std::int32_t>(w), msg);
                    }
                    req.source = tmp;
                }
                else req.source = source;
            }
            else
            {
                if (has_bytes)
                {
                    d->bytes.assign(bytes, bytes + byte_count);
                    d->has_bytes = true;
                }
                d->source = source;
            }
        }

        const std::int32_t id = d->id;
        std::weak_ptr<ActiveDialog> weak = d;
        fm::platform::dialog_start(req, [weak](fm::DialogOutcome out) {
            if (auto dd = weak.lock()) finish_dialog(dd, std::move(out));
        });
        return id;
    }

    bool valid_name(std::string_view name)
    {
        if (name.empty() || name == "." || name == "..") return false;
        return name.find_first_of("/\\") == std::string_view::npos;
    }
}

// =====================================================================================================================
// Library
// =====================================================================================================================

std::string file_manager_get_version()
{
    return std::string("GMFileManager ") + kVersion + " (" + fm::platform::name() + ")";
}

std::int32_t file_manager_last_error_code() { return fm::last_code(); }

std::string file_manager_last_error() { return fm::last_message(); }

void file_manager_shutdown()
{
    std::shared_ptr<ActiveDialog> d;
    {
        std::lock_guard<std::mutex> lock(g_dialog_mutex);
        d = g_dialog;
    }
    if (d)
    {
        fm::DialogOutcome out;
        out.error = fm::Cancelled;
        out.message = "the extension shut down";
        finish_dialog(d, std::move(out));
    }
    std::map<std::int32_t, std::shared_ptr<Job>> jobs;
    {
        std::lock_guard<std::mutex> lock(g_jobs_mutex);
        jobs.swap(g_jobs);
    }
    for (auto& entry : jobs) entry.second->cancel.store(true);
    for (auto& entry : jobs)
    {
        if (entry.second->thread.joinable()) entry.second->thread.join();
    }
    fm::platform::shutdown();
}

// =====================================================================================================================
// Folders and information
// =====================================================================================================================

std::string file_manager_get_known_folder(std::int32_t folder)
{
    ensure_started();
    fm::clear_error();
    if (folder < 0 || folder >= fm::FolderCount)
    {
        fm::fail(fm::InvalidArgument, "unknown FileManagerFolder " + std::to_string(folder));
        return std::string();
    }
    std::int32_t err = fm::Ok;
    std::string p = fm::platform::known_folder(folder, err);
    if (p.empty())
    {
        fm::fail(err == fm::Ok ? fm::Unsupported : err, std::string("no such folder on ") + fm::platform::name());
        return std::string();
    }
    return fm::with_slash(fm::normalize(p));
}

bool file_manager_exists(std::string_view location)
{
    fm::clear_error();
    const auto i = fm::info(location);
    if (i.error != fm::Ok && i.error != fm::NotFound) fm::set_error(i.error, "can't check \"" + std::string(location) + "\"");
    return i.exists;
}

bool file_manager_is_directory(std::string_view location)
{
    fm::clear_error();
    const auto i = fm::info(location);
    if (i.error != fm::Ok && i.error != fm::NotFound) fm::set_error(i.error, "can't check \"" + std::string(location) + "\"");
    return i.exists && i.is_directory;
}

double file_manager_get_size(std::string_view location)
{
    fm::clear_error();
    std::string msg;
    const double r = fm::file_size(location, msg);
    if (r < 0) fm::set_error(static_cast<std::int32_t>(r), msg);
    return r;
}

gm_structs::FileManagerInfo file_manager_get_info(std::string_view location)
{
    fm::clear_error();
    auto i = fm::info(location);
    if (i.error != fm::Ok) fm::set_error(i.error, std::string(fm::err_name(i.error)) + ": \"" + std::string(location) + "\"");
    return i;
}

std::int32_t file_manager_list(std::string_view location, const GMFunction& callback)
{
    fm::clear_error();
    if (!callback) return fm::fail(fm::InvalidArgument, "no callback");
    auto job = std::make_shared<Job>();
    job->id = next_id();
    const std::string loc(location);
    start_job(job, [loc, callback](Job& j) {
        gm_structs::FileManagerListResult r{};
        r.request = j.id;
        r.location = fm::normalize(loc);
        std::vector<gm_structs::FileManagerInfo> entries;
        r.error = fm::list(loc, entries, r.message, &j.cancel);
        r.success = r.error == fm::Ok;
        if (r.success) r.entries = std::move(entries);
        callback.call(r);
    });
    return job->id;
}

std::string file_manager_child(std::string_view location, std::string_view name)
{
    fm::clear_error();
    if (!valid_name(name))
    {
        fm::fail(fm::InvalidArgument, "bad name \"" + std::string(name) + "\"");
        return std::string();
    }
    if (fm::is_uri(fm::normalize(location)))
    {
        fm::fail(fm::NotFound, "not a path");
        return std::string();
    }
    return fm::child(location, name);
}

std::string file_manager_parent(std::string_view location)
{
    fm::clear_error();
    auto p = fm::parent(location);
    if (p.empty()) fm::set_error(fm::NotFound, "no parent for \"" + std::string(location) + "\"");
    return p;
}

double file_manager_get_free_space(std::string_view location)
{
    fm::clear_error();
    std::string msg;
    const double r = fm::free_space(location, msg);
    if (r < 0) fm::set_error(static_cast<std::int32_t>(r), msg);
    return r;
}

// =====================================================================================================================
// Changing files and folders
// =====================================================================================================================

std::int32_t file_manager_create_directory(std::string_view location, bool recursive)
{
    fm::clear_error();
    std::string msg;
    const auto r = fm::make_dir(location, recursive, msg);
    if (r != fm::Ok) fm::set_error(r, msg);
    return r;
}

std::string file_manager_create_directory_in(std::string_view parent, std::string_view name)
{
    fm::clear_error();
    if (!valid_name(name))
    {
        fm::fail(fm::InvalidArgument, "bad name \"" + std::string(name) + "\"");
        return std::string();
    }
    const auto pinfo = fm::info(parent);
    if (!pinfo.exists || !pinfo.is_directory)
    {
        fm::fail(pinfo.exists ? fm::NotADirectory : fm::NotFound, "no folder \"" + std::string(parent) + "\"");
        return std::string();
    }
    const std::string path = fm::child(parent, name);
    std::string msg;
    const auto r = fm::make_dir(path, false, msg);
    if (r != fm::Ok)
    {
        fm::fail(r, msg);
        return std::string();
    }
    return path;
}

std::string file_manager_create_file_in(std::string_view parent, std::string_view name, std::string_view /*mime*/)
{
    fm::clear_error();
    if (!valid_name(name))
    {
        fm::fail(fm::InvalidArgument, "bad name \"" + std::string(name) + "\"");
        return std::string();
    }
    const auto pinfo = fm::info(parent);
    if (!pinfo.exists || !pinfo.is_directory)
    {
        fm::fail(pinfo.exists ? fm::NotADirectory : fm::NotFound, "no folder \"" + std::string(parent) + "\"");
        return std::string();
    }
    const std::string path = fm::child(parent, name);
    const auto i = fm::info(path);
    if (i.exists)
    {
        if (i.is_directory)
        {
            fm::fail(fm::IsADirectory, "a folder named \"" + std::string(name) + "\" exists");
            return std::string();
        }
        return path;
    }
    std::string msg;
    const double w = fm::write(path, nullptr, 0, false, msg);
    if (w < 0)
    {
        fm::fail(static_cast<std::int32_t>(w), msg);
        return std::string();
    }
    return path;
}

std::int32_t file_manager_delete(std::string_view location, bool recursive)
{
    fm::clear_error();
    std::string msg;
    const auto r = fm::remove(location, recursive, msg);
    if (r != fm::Ok) fm::set_error(r, msg);
    return r;
}

std::int32_t file_manager_copy(std::string_view source, std::string_view destination, bool overwrite)
{
    fm::clear_error();
    std::string msg;
    double bytes = 0;
    const auto r = fm::copy(source, destination, overwrite, msg, nullptr, &bytes);
    if (r != fm::Ok) fm::set_error(r, msg);
    return r;
}

std::int32_t file_manager_move(std::string_view source, std::string_view destination, bool overwrite)
{
    fm::clear_error();
    std::string msg;
    const auto r = fm::move(source, destination, overwrite, msg);
    if (r != fm::Ok) fm::set_error(r, msg);
    return r;
}

std::int32_t file_manager_copy_async(std::string_view source, std::string_view destination, bool overwrite, const GMFunction& callback)
{
    fm::clear_error();
    if (!callback) return fm::fail(fm::InvalidArgument, "no callback");
    auto job = std::make_shared<Job>();
    job->id = next_id();
    const std::string src(source), dst(destination);
    start_job(job, [src, dst, overwrite, callback](Job& j) {
        gm_structs::FileManagerResult r{};
        r.request = j.id;
        double bytes = 0;
        r.error = fm::copy(src, dst, overwrite, r.message, &j.cancel, &bytes);
        r.success = r.error == fm::Ok;
        r.bytes = bytes;
        callback.call(r);
    });
    return job->id;
}

std::int32_t file_manager_cancel(std::int32_t request)
{
    fm::clear_error();
    std::lock_guard<std::mutex> lock(g_jobs_mutex);
    const auto it = g_jobs.find(request);
    if (it == g_jobs.end() || it->second->done.load()) return fm::fail(fm::InvalidRequest, "no running request " + std::to_string(request));
    it->second->cancel.store(true);
    return fm::Ok;
}

// =====================================================================================================================
// Reading and writing
// =====================================================================================================================

double file_manager_read(std::string_view location, GMBuffer buffer, double buffer_offset, double file_offset, double size)
{
    fm::clear_error();
    const double len = static_cast<double>(buffer.length());
    if (!buffer.data() || buffer_offset < 0 || buffer_offset > len || file_offset < 0)
        return fm::fail(fm::InvalidArgument, "bad buffer_offset / file_offset");
    std::string msg;
    const double r = fm::read(location, static_cast<std::uint8_t*>(buffer.data()) + static_cast<size_t>(buffer_offset), len - buffer_offset, file_offset, size, msg);
    if (r < 0) fm::set_error(static_cast<std::int32_t>(r), msg);
    return r;
}

double file_manager_write(std::string_view location, GMBuffer buffer, double buffer_offset, double size, bool append)
{
    fm::clear_error();
    const double len = static_cast<double>(buffer.length());
    if (size < 0) size = len - buffer_offset;
    if (!buffer.data() || buffer_offset < 0 || size < 0 || buffer_offset + size > len)
        return fm::fail(fm::InvalidArgument, "the range is outside the buffer (" + std::to_string(static_cast<long long>(len)) + " bytes)");
    std::string msg;
    const double r = fm::write(location, static_cast<const std::uint8_t*>(buffer.data()) + static_cast<size_t>(buffer_offset), size, append, msg);
    if (r < 0) fm::set_error(static_cast<std::int32_t>(r), msg);
    return r;
}

std::string file_manager_read_text(std::string_view location)
{
    fm::clear_error();
    std::string msg;
    const double sz = fm::file_size(location, msg);
    if (sz < 0)
    {
        fm::fail(static_cast<std::int32_t>(sz), msg);
        return std::string();
    }
    std::string text(static_cast<size_t>(sz), '\0');
    const double r = fm::read(location, reinterpret_cast<std::uint8_t*>(text.data()), sz, 0, -1, msg);
    if (r < 0)
    {
        fm::fail(static_cast<std::int32_t>(r), msg);
        return std::string();
    }
    text.resize(static_cast<size_t>(r));
    if (text.size() >= 3 && static_cast<unsigned char>(text[0]) == 0xEF && static_cast<unsigned char>(text[1]) == 0xBB && static_cast<unsigned char>(text[2]) == 0xBF)
        text.erase(0, 3);
    const auto nul = text.find('\0');  // GameMaker strings end at the first NUL
    if (nul != std::string::npos) text.resize(nul);
    return text;
}

std::int32_t file_manager_write_text(std::string_view location, std::string_view text, bool append)
{
    fm::clear_error();
    std::string msg;
    const double r = fm::write(location, reinterpret_cast<const std::uint8_t*>(text.data()), static_cast<double>(text.size()), append, msg);
    if (r < 0) return fm::fail(static_cast<std::int32_t>(r), msg);
    return fm::Ok;
}

// =====================================================================================================================
// Kept access
// =====================================================================================================================

std::int32_t file_manager_persisted_count()
{
    ensure_started();
    fm::clear_error();
    return static_cast<std::int32_t>(fm::platform::persisted().size());
}

std::string file_manager_persisted_get(std::int32_t index)
{
    ensure_started();
    fm::clear_error();
    const auto all = fm::platform::persisted();
    if (index < 0 || index >= static_cast<std::int32_t>(all.size()))
    {
        fm::fail(fm::InvalidArgument, "index " + std::to_string(index) + " is outside 0.." + std::to_string(static_cast<int>(all.size()) - 1));
        return std::string();
    }
    return all[static_cast<size_t>(index)];
}

std::int32_t file_manager_persisted_release(std::string_view location)
{
    ensure_started();
    fm::clear_error();
    const auto r = fm::platform::persisted_release(location);
    if (r != fm::Ok) fm::set_error(r, "\"" + std::string(location) + "\" was not kept");
    return r;
}

// =====================================================================================================================
// Dialogs
// =====================================================================================================================

bool file_dialog_is_supported(std::int32_t kind)
{
    fm::clear_error();
    return fm::platform::dialog_supported(kind);
}

bool file_dialog_is_open()
{
    std::lock_guard<std::mutex> lock(g_dialog_mutex);
    return static_cast<bool>(g_dialog);
}

std::int32_t file_dialog_open_file(const std::optional<gm_structs::FileDialogOptions>& options, const GMFunction& callback)
{
    return start_dialog(fm::KindOpen, options, callback, std::string(), nullptr, 0, false);
}

std::int32_t file_dialog_save_file(const std::optional<gm_structs::FileDialogOptions>& options, const GMFunction& callback)
{
    return start_dialog(fm::KindSave, options, callback, std::string(), nullptr, 0, false);
}

std::int32_t file_dialog_pick_folder(const std::optional<gm_structs::FileDialogOptions>& options, const GMFunction& callback)
{
    return start_dialog(fm::KindFolder, options, callback, std::string(), nullptr, 0, false);
}

std::int32_t file_dialog_save_buffer(GMBuffer buffer, double offset, double size, const std::optional<gm_structs::FileDialogOptions>& options, const GMFunction& callback)
{
    fm::clear_error();
    const double len = static_cast<double>(buffer.length());
    if (size < 0) size = len - offset;
    if (!buffer.data() || offset < 0 || size < 0 || offset + size > len)
        return reject_dialog(callback, fm::KindSaveBuffer, fm::InvalidArgument, "the range is outside the buffer (" + std::to_string(static_cast<long long>(len)) + " bytes)");
    const auto* p = static_cast<const std::uint8_t*>(buffer.data()) + static_cast<size_t>(offset);
    return start_dialog(fm::KindSaveBuffer, options, callback, std::string(), p, static_cast<size_t>(size), true);
}

std::int32_t file_dialog_export_file(std::string_view source, const std::optional<gm_structs::FileDialogOptions>& options, const GMFunction& callback)
{
    fm::clear_error();
    const auto i = fm::info(source);
    if (!i.exists || i.is_directory)
        return reject_dialog(callback, fm::KindExport, i.exists ? fm::IsADirectory : fm::NotFound, "\"" + std::string(source) + "\" is not a file");
    return start_dialog(fm::KindExport, options, callback, fm::normalize(source), nullptr, 0, false);
}
