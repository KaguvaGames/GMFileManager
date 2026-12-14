// GMFileManager: file system operations on paths (std::filesystem), shared by Windows, macOS, Linux and iOS.
#include "fm_common.h"

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <mutex>

#if defined(_WIN32)
#include <windows.h>
#else
#include <unistd.h>
#endif
#if defined(__APPLE__)
#include <TargetConditionals.h>
#include <mach-o/dyld.h>
#endif
#if defined(__linux__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
#define FM_LOWER_CASE_ASSETS 1
#endif

namespace fs = std::filesystem;

namespace fm
{
    namespace
    {
        std::mutex g_err_mutex;
        std::int32_t g_err_code = Ok;
        std::string g_err_msg;

        fs::path to_path(std::string_view s)
        {
#if defined(_WIN32)
            return fs::u8path(s.begin(), s.end());
#else
            return fs::path(std::string(s));
#endif
        }

        std::string from_path(const fs::path& p)
        {
#if defined(_WIN32)
            return p.generic_u8string();
#else
            return p.string();
#endif
        }

        double to_unix_seconds(fs::file_time_type t)
        {
            using namespace std::chrono;
            const auto sys = time_point_cast<system_clock::duration>(t - fs::file_time_type::clock::now() + system_clock::now());
            return static_cast<double>(duration_cast<seconds>(sys.time_since_epoch()).count());
        }

        std::string ec_text(const std::error_code& ec, std::string_view what, std::string_view location)
        {
            std::string m(what);
            m += " \"";
            m += location;
            m += "\": ";
            m += ec.message();
            return m;
        }

        bool cancelled(const std::atomic<bool>* c) { return c && c->load(); }

#if defined(FM_LOWER_CASE_ASSETS)
        // GameMaker ships included files with lower-case names on Linux and iOS ("My.sf2" becomes "my.sf2"). GameMaker's own file
        // functions hide that, so do the same here: a path inside the game's assets folder that doesn't exist as written
        // is tried in lower case. No other folder is touched: Linux file names are case-sensitive, also on an iPhone.
        std::string included_file(std::string loc)
        {
            static const std::string assets = [] {
#if defined(__APPLE__)
                char exe[4096];
                std::uint32_t size = sizeof(exe);
                if (_NSGetExecutablePath(exe, &size) != 0) return std::string();
                return fs::path(exe).parent_path().string() + "/games/";
#else
                std::error_code ec;
                const auto exe = fs::read_symlink("/proc/self/exe", ec);
                return ec ? std::string() : exe.parent_path().string() + "/assets/";
#endif
            }();
            if (assets.empty() || loc.size() <= assets.size() || loc.compare(0, assets.size(), assets) != 0) return loc;
            if (::access(loc.c_str(), F_OK) == 0) return loc;
            std::string low = loc;
            for (size_t i = assets.size(); i < low.size(); ++i)
                if (low[i] >= 'A' && low[i] <= 'Z') low[i] = static_cast<char>(low[i] - 'A' + 'a');
            return ::access(low.c_str(), F_OK) == 0 ? low : loc;
        }
#endif

        // Copies one file in 1 MB chunks so a copy can be cancelled and counted
        std::int32_t copy_file_chunked(const fs::path& src, const fs::path& dst, std::string& msg, const std::atomic<bool>* cancel, double* bytes)
        {
            std::ifstream in(src, std::ios::binary);
            if (!in)
            {
                msg = "can't open \"" + from_path(src) + "\" for reading";
                std::error_code ec;
                return fs::exists(src, ec) ? PermissionDenied : NotFound;
            }
            std::ofstream out(dst, std::ios::binary | std::ios::trunc);
            if (!out)
            {
                msg = "can't create \"" + from_path(dst) + "\"";
                std::error_code ec;
                return fs::exists(dst.parent_path(), ec) ? PermissionDenied : NotFound;
            }
            std::vector<char> chunk(1 << 20);
            while (in)
            {
                if (cancelled(cancel))
                {
                    out.close();
                    std::error_code ec;
                    fs::remove(dst, ec);
                    msg = "cancelled";
                    return Cancelled;
                }
                in.read(chunk.data(), static_cast<std::streamsize>(chunk.size()));
                const std::streamsize n = in.gcount();
                if (n <= 0) break;
                out.write(chunk.data(), n);
                if (!out)
                {
                    msg = "write failed on \"" + from_path(dst) + "\" (disk full?)";
                    out.close();
                    std::error_code ec;
                    fs::remove(dst, ec);
                    const auto sp = fs::space(dst.parent_path(), ec);
                    return (!ec && sp.available < static_cast<std::uintmax_t>(n)) ? NoSpace : IoError;
                }
                if (bytes) *bytes += static_cast<double>(n);
            }
            if (in.bad())
            {
                msg = "read failed on \"" + from_path(src) + "\"";
                return IoError;
            }
            out.close();
            std::error_code ec;
            fs::last_write_time(dst, fs::last_write_time(src, ec), ec);  // keep the date, like a file manager
            return Ok;
        }

        std::int32_t copy_tree(const fs::path& src, const fs::path& dst, std::string& msg, const std::atomic<bool>* cancel, double* bytes, int depth)
        {
            if (depth > 256)
            {
                msg = "folder tree too deep (link loop?) at \"" + from_path(src) + "\"";
                return IoError;
            }
            std::error_code ec;
            const auto st = fs::status(src, ec);
            if (ec) { msg = ec_text(ec, "can't read", from_path(src)); return map_ec(ec); }
            if (!fs::is_directory(st)) return copy_file_chunked(src, dst, msg, cancel, bytes);

            fs::create_directory(dst, ec);
            if (ec) { msg = ec_text(ec, "can't create folder", from_path(dst)); return map_ec(ec); }
            fs::directory_iterator it(src, fs::directory_options::skip_permission_denied, ec), end;
            if (ec) { msg = ec_text(ec, "can't list", from_path(src)); return map_ec(ec); }
            for (; it != end; it.increment(ec))
            {
                if (ec) { msg = ec_text(ec, "can't list", from_path(src)); return map_ec(ec); }
                if (cancelled(cancel)) { msg = "cancelled"; return Cancelled; }
                const auto r = copy_tree(it->path(), dst / it->path().filename(), msg, cancel, bytes, depth + 1);
                if (r != Ok) return r;
            }
            return Ok;
        }

        bool same_or_inside(const fs::path& a, const fs::path& b)  // b == a or b is inside a
        {
            std::error_code ec;
            const auto ca = fs::weakly_canonical(a, ec);
            if (ec) return false;
            const auto cb = fs::weakly_canonical(b, ec);
            if (ec) return false;
            auto ia = ca.begin(), ib = cb.begin();
            for (; ia != ca.end(); ++ia, ++ib)
            {
                if (ib == cb.end() || *ia != *ib) return false;
            }
            return true;
        }
    }

    const char* err_name(std::int32_t e)
    {
        switch (e)
        {
            case Ok: return "Ok";
            case NotFound: return "NotFound";
            case AlreadyExists: return "AlreadyExists";
            case PermissionDenied: return "PermissionDenied";
            case NotADirectory: return "NotADirectory";
            case IsADirectory: return "IsADirectory";
            case NotEmpty: return "NotEmpty";
            case InvalidArgument: return "InvalidArgument";
            case IoError: return "IoError";
            case Unsupported: return "Unsupported";
            case Cancelled: return "Cancelled";
            case Busy: return "Busy";
            case NoSpace: return "NoSpace";
            case BufferTooSmall: return "BufferTooSmall";
            case NoActivity: return "NoActivity";
            case InvalidRequest: return "InvalidRequest";
            default: return "Unknown";
        }
    }

    void set_error(std::int32_t code, std::string message)
    {
        std::lock_guard<std::mutex> lock(g_err_mutex);
        g_err_code = code;
        g_err_msg = std::move(message);
    }

    void clear_error() { set_error(Ok, std::string()); }

    std::int32_t last_code()
    {
        std::lock_guard<std::mutex> lock(g_err_mutex);
        return g_err_code;
    }

    std::string last_message()
    {
        std::lock_guard<std::mutex> lock(g_err_mutex);
        return g_err_msg;
    }

    std::int32_t fail(std::int32_t code, std::string message)
    {
        set_error(code, std::move(message));
        return code;
    }

    std::int32_t map_ec(const std::error_code& ec)
    {
        if (!ec) return Ok;
        const auto c = ec.default_error_condition();
        if (c == std::errc::no_such_file_or_directory) return NotFound;
        if (c == std::errc::file_exists) return AlreadyExists;
        if (c == std::errc::permission_denied || c == std::errc::operation_not_permitted || c == std::errc::read_only_file_system) return PermissionDenied;
        if (c == std::errc::not_a_directory) return NotADirectory;
        if (c == std::errc::is_a_directory) return IsADirectory;
        if (c == std::errc::directory_not_empty) return NotEmpty;
        if (c == std::errc::no_space_on_device) return NoSpace;
        if (c == std::errc::invalid_argument || c == std::errc::filename_too_long) return InvalidArgument;
#if defined(_WIN32)
        if (ec.category() == std::system_category())
        {
            switch (ec.value())
            {
                case ERROR_FILE_NOT_FOUND: case ERROR_PATH_NOT_FOUND: case ERROR_INVALID_DRIVE: case ERROR_BAD_NETPATH: return NotFound;
                case ERROR_ACCESS_DENIED: case ERROR_SHARING_VIOLATION: case ERROR_LOCK_VIOLATION: case ERROR_WRITE_PROTECT: return PermissionDenied;
                case ERROR_ALREADY_EXISTS: case ERROR_FILE_EXISTS: return AlreadyExists;
                case ERROR_DIR_NOT_EMPTY: return NotEmpty;
                case ERROR_DISK_FULL: case ERROR_HANDLE_DISK_FULL: return NoSpace;
                case ERROR_DIRECTORY: return NotADirectory;
                case ERROR_INVALID_NAME: case ERROR_BAD_PATHNAME: return InvalidArgument;
                default: break;
            }
        }
#endif
        return IoError;
    }

    bool is_uri(std::string_view location)
    {
        const auto p = location.find("://");
        return p != std::string_view::npos && p > 1;  // "C://x" is not a URI; "content://", "file://" are
    }

    std::string normalize(std::string_view location)
    {
        std::string s(location);
#if defined(_WIN32)
        std::replace(s.begin(), s.end(), '\\', '/');
#endif
        if (s.rfind("file://", 0) == 0) s.erase(0, 7);  // a file:// URL is a path
#if defined(FM_LOWER_CASE_ASSETS)
        s = included_file(std::move(s));
#endif
        return s;
    }

    std::string with_slash(std::string path)
    {
        if (!path.empty() && path.back() != '/' && path.back() != '\\') path += '/';
        return path;
    }

    gm_structs::FileManagerInfo info(std::string_view location)
    {
        gm_structs::FileManagerInfo r{};
        r.error = Ok;
        r.type = TypeNone;
        const std::string loc = normalize(location);
        r.location = loc;
        if (loc.empty()) { r.error = InvalidArgument; return r; }
        if (is_uri(loc)) { r.error = NotFound; return r; }

        const fs::path p = to_path(loc);
        std::string nm = from_path(p.filename());
        if (nm.empty() || nm == ".") nm = from_path(p.parent_path().filename());
        if (nm.empty()) nm = loc;  // a root: "C:/", "/"
        r.name = nm;

        std::error_code ec;
        const auto lst = fs::symlink_status(p, ec);
        if (ec || !fs::exists(lst))
        {
            r.error = ec ? map_ec(ec) : NotFound;
            if (r.error == Ok) r.error = NotFound;
            return r;
        }
        r.is_symlink = fs::is_symlink(lst);
        const auto st = r.is_symlink ? fs::status(p, ec) : lst;
        r.exists = true;
        if (fs::is_directory(st)) r.type = TypeDirectory;
        else if (fs::is_regular_file(st)) r.type = TypeFile;
        else r.type = TypeOther;
        r.is_directory = r.type == TypeDirectory;
        if (r.type == TypeFile)
        {
            const auto sz = fs::file_size(p, ec);
            r.size = ec ? 0.0 : static_cast<double>(sz);
        }
        const auto t = fs::last_write_time(p, ec);
        r.modified = ec ? 0.0 : to_unix_seconds(t);
#if defined(_WIN32)
        const std::wstring w = p.wstring();
        const DWORD attr = GetFileAttributesW(w.c_str());
        if (attr != INVALID_FILE_ATTRIBUTES)
        {
            r.is_hidden = (attr & FILE_ATTRIBUTE_HIDDEN) != 0;
            r.is_readonly = (attr & FILE_ATTRIBUTE_READONLY) != 0 && r.type == TypeFile;
        }
#else
        r.is_hidden = !nm.empty() && nm[0] == '.';
        r.is_readonly = ::access(loc.c_str(), W_OK) != 0;
#endif
        return r;
    }

    std::int32_t list(std::string_view location, std::vector<gm_structs::FileManagerInfo>& out, std::string& msg, const std::atomic<bool>* cancel)
    {
        const std::string loc = normalize(location);
        if (loc.empty()) { msg = "empty location"; return InvalidArgument; }
        if (is_uri(loc)) { msg = "not a path: \"" + loc + "\""; return NotFound; }
        const fs::path p = to_path(loc);
        std::error_code ec;
        const auto st = fs::status(p, ec);
        if (ec || !fs::exists(st)) { msg = "no such folder \"" + loc + "\""; return ec ? map_ec(ec) : NotFound; }
        if (!fs::is_directory(st)) { msg = "\"" + loc + "\" is a file"; return NotADirectory; }
        fs::directory_iterator it(p, fs::directory_options::skip_permission_denied, ec), end;
        if (ec) { msg = ec_text(ec, "can't list", loc); return map_ec(ec); }
        for (; it != end; it.increment(ec))
        {
            if (ec) { msg = ec_text(ec, "can't list", loc); return map_ec(ec); }
            if (cancelled(cancel)) { msg = "cancelled"; return Cancelled; }
            out.push_back(info(from_path(it->path())));
        }
        return Ok;
    }

    std::int32_t make_dir(std::string_view location, bool recursive, std::string& msg)
    {
        const std::string loc = normalize(location);
        if (loc.empty() || is_uri(loc)) { msg = loc.empty() ? "empty location" : "not a path: \"" + loc + "\" (use file_manager_create_directory_in)"; return InvalidArgument; }
        const fs::path p = to_path(loc);
        std::error_code ec;
        const auto st = fs::status(p, ec);
        if (fs::exists(st))
        {
            if (fs::is_directory(st)) return Ok;
            msg = "a file named \"" + loc + "\" exists";
            return AlreadyExists;
        }
        if (recursive) fs::create_directories(p, ec);
        else fs::create_directory(p, ec);
        if (ec) { msg = ec_text(ec, "can't create folder", loc); return map_ec(ec); }
        return Ok;
    }

    std::int32_t remove(std::string_view location, bool recursive, std::string& msg)
    {
        const std::string loc = normalize(location);
        if (loc.empty() || is_uri(loc)) { msg = loc.empty() ? "empty location" : "not a path: \"" + loc + "\""; return loc.empty() ? InvalidArgument : NotFound; }
        const fs::path p = to_path(loc);
        std::error_code ec;
        const auto st = fs::symlink_status(p, ec);
        if (!fs::exists(st)) { msg = "\"" + loc + "\" does not exist"; return NotFound; }
        if (p == p.root_path() || p.relative_path().empty()) { msg = "refusing to delete a root"; return InvalidArgument; }
        if (fs::is_directory(st) && !recursive)
        {
            if (!fs::is_empty(p, ec)) { msg = "\"" + loc + "\" is not empty (pass recursive = true)"; return NotEmpty; }
            fs::remove(p, ec);
        }
        else if (fs::is_directory(st))
        {
            fs::remove_all(p, ec);
        }
        else
        {
#if defined(_WIN32)
            // remove() fails on read-only files on Windows: clear the flag first, as Explorer does
            const std::wstring w = p.wstring();
            const DWORD attr = GetFileAttributesW(w.c_str());
            if (attr != INVALID_FILE_ATTRIBUTES && (attr & FILE_ATTRIBUTE_READONLY)) SetFileAttributesW(w.c_str(), attr & ~static_cast<DWORD>(FILE_ATTRIBUTE_READONLY));
#endif
            fs::remove(p, ec);
        }
        if (ec) { msg = ec_text(ec, "can't delete", loc); return map_ec(ec); }
        return Ok;
    }

    std::int32_t copy(std::string_view src_loc, std::string_view dst_loc, bool overwrite, std::string& msg, const std::atomic<bool>* cancel, double* bytes)
    {
        const std::string s = normalize(src_loc), d = normalize(dst_loc);
        if (s.empty() || d.empty()) { msg = "empty location"; return InvalidArgument; }
        if (is_uri(s) || is_uri(d)) { msg = "not a path"; return NotFound; }
        const fs::path src = to_path(s), dst = to_path(d);
        std::error_code ec;
        const auto sst = fs::status(src, ec);
        if (!fs::exists(sst)) { msg = "\"" + s + "\" does not exist"; return NotFound; }
        if (same_or_inside(src, dst)) { msg = "can't copy \"" + s + "\" into itself"; return InvalidArgument; }
        if (fs::exists(fs::symlink_status(dst, ec)))
        {
            if (!overwrite) { msg = "\"" + d + "\" exists (pass overwrite = true)"; return AlreadyExists; }
            const auto r = remove(d, true, msg);
            if (r != Ok) return r;
        }
        if (!fs::is_directory(fs::status(dst.parent_path(), ec)) && !dst.parent_path().empty())
        {
            msg = "the folder \"" + from_path(dst.parent_path()) + "\" does not exist";
            return NotFound;
        }
        const auto r = copy_tree(src, dst, msg, cancel, bytes, 0);
        if (r != Ok && fs::is_directory(sst))
        {
            std::error_code ec2;
            fs::remove_all(dst, ec2);  // no half-copied folder left behind
        }
        return r;
    }

    std::int32_t move(std::string_view src_loc, std::string_view dst_loc, bool overwrite, std::string& msg)
    {
        const std::string s = normalize(src_loc), d = normalize(dst_loc);
        if (s.empty() || d.empty()) { msg = "empty location"; return InvalidArgument; }
        if (is_uri(s) || is_uri(d)) { msg = "not a path"; return NotFound; }
        const fs::path src = to_path(s), dst = to_path(d);
        std::error_code ec;
        if (!fs::exists(fs::symlink_status(src, ec))) { msg = "\"" + s + "\" does not exist"; return NotFound; }
        if (src == dst) return Ok;
        if (same_or_inside(src, dst)) { msg = "can't move \"" + s + "\" into itself"; return InvalidArgument; }
        if (fs::exists(fs::symlink_status(dst, ec)))
        {
            if (!overwrite) { msg = "\"" + d + "\" exists (pass overwrite = true)"; return AlreadyExists; }
            const auto r = remove(d, true, msg);
            if (r != Ok) return r;
        }
        fs::rename(src, dst, ec);
        if (!ec) return Ok;
        if (ec.default_error_condition() == std::errc::cross_device_link
#if defined(_WIN32)
            || ec.value() == ERROR_NOT_SAME_DEVICE
#endif
        )
        {
            double b = 0;
            auto r = copy(s, d, false, msg, nullptr, &b);
            if (r != Ok) return r;
            return remove(s, true, msg);
        }
        msg = ec_text(ec, "can't move", s);
        return map_ec(ec);
    }

    double file_size(std::string_view location, std::string& msg)
    {
        const std::string loc = normalize(location);
        if (loc.empty()) { msg = "empty location"; return InvalidArgument; }
        if (is_uri(loc)) { msg = "not a path"; return NotFound; }
        std::error_code ec;
        const fs::path p = to_path(loc);
        const auto st = fs::status(p, ec);
        if (!fs::exists(st)) { msg = "\"" + loc + "\" does not exist"; return NotFound; }
        if (fs::is_directory(st)) { msg = "\"" + loc + "\" is a folder"; return IsADirectory; }
        const auto sz = fs::file_size(p, ec);
        if (ec) { msg = ec_text(ec, "can't read the size of", loc); return map_ec(ec); }
        return static_cast<double>(sz);
    }

    double free_space(std::string_view location, std::string& msg)
    {
        const std::string loc = normalize(location);
        if (loc.empty()) { msg = "empty location"; return InvalidArgument; }
        if (is_uri(loc)) { msg = "not a path"; return Unsupported; }
        std::error_code ec;
        fs::path p = to_path(loc);
        while (!p.empty() && !fs::exists(p, ec)) p = p.parent_path();  // a file not written yet: ask its volume
        const auto sp = fs::space(p.empty() ? to_path(loc) : p, ec);
        if (ec) { msg = ec_text(ec, "can't read free space of", loc); return map_ec(ec); }
        return static_cast<double>(sp.available);
    }

    double read(std::string_view location, std::uint8_t* dst, double capacity, double file_offset, double size, std::string& msg)
    {
        const std::string loc = normalize(location);
        if (loc.empty()) { msg = "empty location"; return InvalidArgument; }
        if (is_uri(loc)) { msg = "not a path"; return NotFound; }
        const fs::path p = to_path(loc);
        std::error_code ec;
        const auto st = fs::status(p, ec);
        if (!fs::exists(st)) { msg = "\"" + loc + "\" does not exist"; return NotFound; }
        if (fs::is_directory(st)) { msg = "\"" + loc + "\" is a folder"; return IsADirectory; }
        const double total = static_cast<double>(fs::file_size(p, ec));
        if (ec) { msg = ec_text(ec, "can't read", loc); return map_ec(ec); }
        if (file_offset > total) file_offset = total;
        const double rest = total - file_offset;
        const double want = size < 0 ? rest : std::min(size, rest);
        if (want > capacity)
        {
            msg = "the buffer has room for " + std::to_string(static_cast<long long>(capacity)) + " bytes, " +
                  std::to_string(static_cast<long long>(want)) + " to read";
            return BufferTooSmall;
        }
        std::ifstream in(p, std::ios::binary);
        if (!in) { msg = "can't open \"" + loc + "\" for reading"; return PermissionDenied; }
        in.seekg(static_cast<std::streamoff>(file_offset));
        double done = 0;
        while (done < want && in)
        {
            const std::streamsize n = static_cast<std::streamsize>(std::min(want - done, 64.0 * 1024 * 1024));
            in.read(reinterpret_cast<char*>(dst) + static_cast<size_t>(done), n);
            const auto got = in.gcount();
            if (got <= 0) break;
            done += static_cast<double>(got);
        }
        if (in.bad()) { msg = "read failed on \"" + loc + "\""; return IoError; }
        return done;
    }

    double write(std::string_view location, const std::uint8_t* src, double size, bool append, std::string& msg)
    {
        const std::string loc = normalize(location);
        if (loc.empty()) { msg = "empty location"; return InvalidArgument; }
        if (is_uri(loc)) { msg = "not a path"; return NotFound; }
        const fs::path p = to_path(loc);
        std::error_code ec;
        if (fs::is_directory(p, ec)) { msg = "\"" + loc + "\" is a folder"; return IsADirectory; }
        if (!p.parent_path().empty() && !fs::is_directory(p.parent_path(), ec)) { msg = "the folder of \"" + loc + "\" does not exist"; return NotFound; }
        std::ofstream out(p, std::ios::binary | (append ? std::ios::app : std::ios::trunc));
        if (!out) { msg = "can't open \"" + loc + "\" for writing"; return PermissionDenied; }
        if (size > 0) out.write(reinterpret_cast<const char*>(src), static_cast<std::streamsize>(size));
        out.flush();
        if (!out)
        {
            msg = "write failed on \"" + loc + "\" (disk full?)";
            const auto sp = fs::space(p.parent_path(), ec);
            return (!ec && static_cast<double>(sp.available) < size) ? NoSpace : IoError;
        }
        return size;
    }

    std::string child(std::string_view location, std::string_view name)
    {
        std::string base = normalize(location);
        if (base.empty()) return std::string(name);
        return with_slash(base) + std::string(name);
    }

    std::string parent(std::string_view location)
    {
        std::string s = normalize(location);
        if (s.empty() || is_uri(s)) return std::string();
        while (s.size() > 1 && s.back() == '/') s.pop_back();
        const fs::path p = to_path(s);
        if (p == p.root_path() || !p.has_relative_path()) return std::string();
        const fs::path par = p.parent_path();
        if (par.empty()) return std::string();
        return with_slash(from_path(par));
    }

    std::vector<Filter> parse_filters(std::string_view text)
    {
        std::vector<Filter> out;
        std::vector<std::string> parts;
        std::string cur;
        for (char c : text)
        {
            if (c == '|') { parts.push_back(cur); cur.clear(); }
            else cur += c;
        }
        parts.push_back(cur);
        if (parts.size() == 1 && !parts[0].empty()) parts.insert(parts.begin(), parts[0]);  // "*.png" alone
        for (size_t i = 0; i + 1 < parts.size(); i += 2)
        {
            Filter f;
            f.name = parts[i];
            std::string pat;
            const std::string& list = parts[i + 1];
            for (size_t j = 0; j <= list.size(); ++j)
            {
                if (j == list.size() || list[j] == ';' || list[j] == ',')
                {
                    std::string e = pat;
                    pat.clear();
                    while (!e.empty() && (e.front() == ' ')) e.erase(0, 1);
                    while (!e.empty() && (e.back() == ' ')) e.pop_back();
                    if (e.rfind("*.", 0) == 0) e.erase(0, 2);
                    else if (!e.empty() && e[0] == '.') e.erase(0, 1);
                    if (e.empty() || e == "*" || e == "*.*") continue;
                    f.extensions.push_back(e);
                }
                else pat += list[j];
            }
            if (!f.extensions.empty()) out.push_back(f);
        }
        return out;
    }
}
