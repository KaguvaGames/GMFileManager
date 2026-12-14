// GMFileManager: dialogs on Windows, macOS and Linux through nativefiledialog-extended.
// - Windows / Linux: each dialog runs on its own thread (NFD_Init / NFD_Quit there), so the game keeps running. The
//   Windows dialog is owned by the game window (taken from the calling thread), so it stays on top of it.
// - macOS: AppKit panels must run on the main thread, so the dialog is queued on the main dispatch queue and runs
//   modally on the next turn of the run loop (the game pauses while it is open, as with every macOS panel).
// Known folders are in fm_folders_win.cpp / fm_folders_linux.cpp / fm_folders_mac.mm.
// Not built for iOS (src/CMakeLists.txt leaves it out there).
#include "fm_common.h"

#include <nfd.h>

#include <thread>

#if defined(_WIN32)
#include <windows.h>
#elif defined(__APPLE__)
#include <dispatch/dispatch.h>
#endif

namespace fm::platform
{
    namespace
    {
        struct Job
        {
            DialogRequest req;
            DialogDone done;
            void* parent = nullptr;
        };

        std::string nfd_error(const char* what)
        {
            const char* e = NFD_GetError();
            std::string m = what;
            if (e && *e)
            {
                m += ": ";
                m += e;
            }
            NFD_ClearError();
            return m;
        }

        std::string native_default_path(const std::string& p)
        {
            std::string s = p;
#if defined(_WIN32)
            for (auto& c : s)
                if (c == '/') c = '\\';
            while (s.size() > 3 && s.back() == '\\') s.pop_back();  // IFileDialog dislikes "C:\dir\"
#endif
            return s;
        }

        void run(Job& job)
        {
            DialogOutcome out;
            const DialogRequest& r = job.req;
            if (NFD_Init() != NFD_OKAY)
            {
                out.error = IoError;
                out.message = nfd_error("the dialog could not start");
                job.done(std::move(out));
                return;
            }

            // filters: NFD wants "png,jpg"
            std::vector<std::string> specs;
            std::vector<nfdu8filteritem_t> items;
            specs.reserve(r.filters.size());
            for (const auto& f : r.filters)
            {
                std::string spec;
                for (const auto& e : f.extensions)
                {
                    if (!spec.empty()) spec += ',';
                    spec += e;
                }
                specs.push_back(spec);
            }
            for (size_t i = 0; i < r.filters.size(); ++i) items.push_back({ r.filters[i].name.c_str(), specs[i].c_str() });

            const std::string def = native_default_path(r.default_path);
            nfdwindowhandle_t parent{ NFD_WINDOW_HANDLE_TYPE_UNSET, nullptr };
#if defined(_WIN32)
            if (job.parent) parent = { NFD_WINDOW_HANDLE_TYPE_WINDOWS, job.parent };
#endif
            const char* title = r.title.empty() ? nullptr : r.title.c_str();
            nfdresult_t res = NFD_ERROR;

            if (r.kind == KindOpen)
            {
                nfdu8char_t* path = nullptr;
                nfdopendialogu8args_t a{};
                a.filterList = items.empty() ? nullptr : items.data();
                a.filterCount = static_cast<nfdfiltersize_t>(items.size());
                a.defaultPath = def.empty() ? nullptr : def.c_str();
                a.parentWindow = parent;
                a.title = title;
                res = NFD_OpenDialogU8_With(&path, &a);
                if (res == NFD_OKAY && path)
                {
                    out.locations.push_back(normalize(path));
                    NFD_FreePathU8(path);
                }
            }
            else if (r.kind == KindOpenMultiple)
            {
                const nfdpathset_t* set = nullptr;
                nfdopendialogu8args_t a{};
                a.filterList = items.empty() ? nullptr : items.data();
                a.filterCount = static_cast<nfdfiltersize_t>(items.size());
                a.defaultPath = def.empty() ? nullptr : def.c_str();
                a.parentWindow = parent;
                a.title = title;
                res = NFD_OpenDialogMultipleU8_With(&set, &a);
                if (res == NFD_OKAY && set)
                {
                    nfdpathsetsize_t n = 0;
                    NFD_PathSet_GetCount(set, &n);
                    for (nfdpathsetsize_t i = 0; i < n; ++i)
                    {
                        nfdu8char_t* p = nullptr;
                        if (NFD_PathSet_GetPathU8(set, i, &p) == NFD_OKAY && p)
                        {
                            out.locations.push_back(normalize(p));
                            NFD_PathSet_FreePathU8(p);
                        }
                    }
                    NFD_PathSet_Free(set);
                }
            }
            else if (r.kind == KindSave || r.kind == KindSaveBuffer || r.kind == KindExport)
            {
                nfdu8char_t* path = nullptr;
                nfdsavedialogu8args_t a{};
                a.filterList = items.empty() ? nullptr : items.data();
                a.filterCount = static_cast<nfdfiltersize_t>(items.size());
                a.defaultPath = def.empty() ? nullptr : def.c_str();
                a.defaultName = r.default_name.empty() ? nullptr : r.default_name.c_str();
                a.parentWindow = parent;
                a.title = title;
                res = NFD_SaveDialogU8_With(&path, &a);
                if (res == NFD_OKAY && path)
                {
                    out.locations.push_back(normalize(path));
                    NFD_FreePathU8(path);
                }
            }
            else if (r.kind == KindFolder)
            {
                nfdu8char_t* path = nullptr;
                nfdpickfolderu8args_t a{};
                a.defaultPath = def.empty() ? nullptr : def.c_str();
                a.parentWindow = parent;
                a.title = title;
                res = NFD_PickFolderU8_With(&path, &a);
                if (res == NFD_OKAY && path)
                {
                    out.locations.push_back(normalize(path));
                    NFD_FreePathU8(path);
                }
            }

            if (res == NFD_CANCEL)
            {
                out.error = Cancelled;
                out.message = "cancelled";
            }
            else if (res != NFD_OKAY)
            {
                out.error = IoError;
                out.message = nfd_error("the dialog failed");
            }
            NFD_Quit();
            job.done(std::move(out));
        }
    }

    bool dialog_supported(std::int32_t kind)
    {
        return kind >= KindOpen && kind <= KindExport;
    }

    bool export_is_final() { return false; }

    void dialog_start(const DialogRequest& req, DialogDone done)
    {
        auto* job = new Job{ req, std::move(done), nullptr };
#if defined(_WIN32)
        // The calling thread is the game thread: its active window is the game window
        HWND owner = GetActiveWindow();
        if (!owner) owner = GetForegroundWindow();
        job->parent = owner;
        std::thread([job] {
            run(*job);
            delete job;
        }).detach();  // a modal dialog can't be interrupted: shutdown leaves it to the OS (the result is ignored)
#elif defined(__APPLE__)
        dispatch_async_f(dispatch_get_main_queue(), job, [](void* p) {
            auto* j = static_cast<Job*>(p);
            run(*j);
            delete j;
        });
#else
        std::thread([job] {
            run(*job);
            delete job;
        }).detach();
#endif
    }

    std::vector<std::string> persisted() { return {}; }

    std::int32_t persisted_release(std::string_view) { return NotFound; }

    void startup() {}

    void shutdown() {}
}
