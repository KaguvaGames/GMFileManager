// GMFileManager: Linux known folders (XDG base directories and xdg-user-dirs)
#include "fm_common.h"

#include <cstdlib>
#include <fstream>
#include <pwd.h>
#include <unistd.h>

namespace fm::platform
{
    namespace
    {
        std::string env(const char* name)
        {
            const char* v = std::getenv(name);
            return v ? std::string(v) : std::string();
        }

        std::string home()
        {
            std::string h = env("HOME");
            if (h.empty())
            {
                if (const passwd* pw = getpwuid(getuid())) h = pw->pw_dir ? pw->pw_dir : "";
            }
            return h;
        }

        // ~/.config/user-dirs.dirs: XDG_DOCUMENTS_DIR="$HOME/Documents"
        std::string user_dir(const char* key, const char* fallback)
        {
            const std::string h = home();
            std::string cfg = env("XDG_CONFIG_HOME");
            if (cfg.empty()) cfg = h + "/.config";
            std::ifstream in(cfg + "/user-dirs.dirs");
            std::string line;
            const std::string want = std::string(key) + "=";
            while (std::getline(in, line))
            {
                if (line.rfind(want, 0) != 0) continue;
                std::string v = line.substr(want.size());
                if (v.size() >= 2 && v.front() == '"' && v.back() == '"') v = v.substr(1, v.size() - 2);
                if (v.rfind("$HOME", 0) == 0) v = h + v.substr(5);
                if (!v.empty() && v != h && v != h + "/") return v;
            }
            return h + "/" + fallback;
        }

        std::string xdg(const char* var, const char* fallback)
        {
            std::string v = env(var);
            return v.empty() ? home() + "/" + fallback : v;
        }
    }

    const char* name() { return "linux"; }

    std::string known_folder(std::int32_t folder, std::int32_t& err)
    {
        err = Ok;
        switch (folder)
        {
            case Home: return home();
            case Documents: return user_dir("XDG_DOCUMENTS_DIR", "Documents");
            case Downloads: return user_dir("XDG_DOWNLOAD_DIR", "Downloads");
            case Pictures: return user_dir("XDG_PICTURES_DIR", "Pictures");
            case Music: return user_dir("XDG_MUSIC_DIR", "Music");
            case Videos: return user_dir("XDG_VIDEOS_DIR", "Videos");
            case Desktop: return user_dir("XDG_DESKTOP_DIR", "Desktop");
            case AppData: case AppExternal: return xdg("XDG_DATA_HOME", ".local/share");
            case Cache: return xdg("XDG_CACHE_HOME", ".cache");
            case Temp:
            {
                std::string t = env("TMPDIR");
                return t.empty() ? std::string("/tmp") : t;
            }
            default: err = InvalidArgument; return std::string();
        }
    }
}
