// GMFileManager: shared declarations of the C++ implementation (Windows, macOS, Linux, iOS).
// Android has its own Java implementation (AndroidSource/Java/GMFileManager.java) and the browser its own JavaScript
// (extensions/GMFileManager/GMFileManager.js); all three follow spec.gmidl.
#pragma once

#include <atomic>
#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <string_view>
#include <system_error>
#include <utility>
#include <vector>

#include "native/GMFileManagerInternal_native.h"

namespace fm
{
    // FileManagerError (spec.gmidl)
    enum Err : std::int32_t
    {
        Ok = 0,
        NotFound = -1,
        AlreadyExists = -2,
        PermissionDenied = -3,
        NotADirectory = -4,
        IsADirectory = -5,
        NotEmpty = -6,
        InvalidArgument = -7,
        IoError = -8,
        Unsupported = -9,
        Cancelled = -10,
        Busy = -11,
        NoSpace = -12,
        BufferTooSmall = -13,
        NoActivity = -14,
        InvalidRequest = -15,
    };

    // FileManagerFolder
    enum Folder : std::int32_t
    {
        Home = 0, Documents, Downloads, Pictures, Music, Videos, Desktop, AppData, Cache, Temp, AppExternal, FolderCount
    };

    // FileManagerType
    enum Type : std::int32_t { TypeNone = 0, TypeFile = 1, TypeDirectory = 2, TypeOther = 3 };

    // FileDialogKind
    enum Kind : std::int32_t { KindOpen = 0, KindOpenMultiple = 1, KindSave = 2, KindFolder = 3, KindSaveBuffer = 4, KindExport = 5 };

    const char* err_name(std::int32_t e);

    // ---- last error (guarded by a mutex: it is read and written from the game thread only, but async workers
    //      may report through it too) ------------------------------------------------------------------------------
    void set_error(std::int32_t code, std::string message);
    void clear_error();
    std::int32_t last_code();
    std::string last_message();

    // Returns `code` after storing it with a message, so failures read: return fail(Err::X, "why");
    std::int32_t fail(std::int32_t code, std::string message);

    // Maps a std::error_code (generic or system category) to a FileManagerError
    std::int32_t map_ec(const std::error_code& ec);

    // ---- file system (fm_fs.cpp) ----------------------------------------------------------------------------------
    // Every function returns an Err (Ok on success) and fills `msg` on failure.
    bool is_uri(std::string_view location);
    std::string normalize(std::string_view location);  // forward slashes on Windows, no change elsewhere
    gm_structs::FileManagerInfo info(std::string_view location);
    std::int32_t list(std::string_view location, std::vector<gm_structs::FileManagerInfo>& out, std::string& msg,
                      const std::atomic<bool>* cancel);
    std::int32_t make_dir(std::string_view location, bool recursive, std::string& msg);
    std::int32_t remove(std::string_view location, bool recursive, std::string& msg);
    // Copies a file or a whole folder; `bytes` counts what was copied; `cancel` stops it between chunks
    std::int32_t copy(std::string_view src, std::string_view dst, bool overwrite, std::string& msg,
                      const std::atomic<bool>* cancel, double* bytes);
    std::int32_t move(std::string_view src, std::string_view dst, bool overwrite, std::string& msg);
    double file_size(std::string_view location, std::string& msg);   // or a negative Err
    double free_space(std::string_view location, std::string& msg);  // or a negative Err
    double read(std::string_view location, std::uint8_t* dst, double capacity, double file_offset, double size, std::string& msg);
    double write(std::string_view location, const std::uint8_t* src, double size, bool append, std::string& msg);
    std::string child(std::string_view location, std::string_view name);
    std::string parent(std::string_view location);
    std::string with_slash(std::string path);

    // ---- platform layer (fm_platform_*.cpp / .mm) -----------------------------------------------------------------
    struct Filter
    {
        std::string name;        // "Images"
        std::vector<std::string> extensions;  // {"png", "jpg"} without dots
    };

    // GameMaker's filter format "Images|*.png;*.jpg|All files|*.*" -> filters ("*.*" / "*" entries are dropped:
    // every dialog also offers all files where the OS allows it)
    std::vector<Filter> parse_filters(std::string_view text);

    struct DialogRequest
    {
        std::int32_t id = 0;
        std::int32_t kind = KindOpen;
        std::string title;
        std::vector<Filter> filters;
        std::string default_path;
        std::string default_name;
        bool multiple = false;
        bool persist = true;
        // SaveBuffer / Export: the file to save (a temporary copy of the buffer, or the source file)
        std::string source;
    };

    struct DialogOutcome
    {
        std::int32_t error = Ok;     // Ok, Cancelled or a failure
        std::string message;
        std::vector<std::string> locations;
        std::vector<std::string> names;
    };

    using DialogDone = std::function<void(DialogOutcome)>;

    namespace platform
    {
        const char* name();  // "windows", "macos", "linux", "ios"
        // "" + Unsupported when there is no such folder here
        std::string known_folder(std::int32_t folder, std::int32_t& err);
        bool dialog_supported(std::int32_t kind);
        // Shows the dialog without blocking the caller where the OS allows it. Must call done() exactly once, on any
        // thread. For KindSaveBuffer / KindExport the platform either shows a save dialog (desktop: done() gets the
        // chosen path and the caller copies req.source there) or exports req.source itself (iOS: done() gets the
        // destination and nothing is left to do); export_is_final() says which.
        void dialog_start(const DialogRequest& req, DialogDone done);
        bool export_is_final();
        // Kept access (iOS bookmarks); desktop keeps nothing
        std::vector<std::string> persisted();
        std::int32_t persisted_release(std::string_view location);
        void startup();
        void shutdown();
    }
}
