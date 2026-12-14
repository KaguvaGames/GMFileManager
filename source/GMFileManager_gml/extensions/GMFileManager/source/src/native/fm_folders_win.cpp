// GMFileManager: Windows known folders (SHGetKnownFolderPath)
#include "fm_common.h"

#include <windows.h>
#include <knownfolders.h>
#include <shlobj.h>

namespace fm::platform
{
    namespace
    {
        std::string utf8(const wchar_t* w)
        {
            if (!w || !*w) return std::string();
            const int n = WideCharToMultiByte(CP_UTF8, 0, w, -1, nullptr, 0, nullptr, nullptr);
            std::string s(static_cast<size_t>(n > 0 ? n - 1 : 0), '\0');
            if (n > 1) WideCharToMultiByte(CP_UTF8, 0, w, -1, s.data(), n, nullptr, nullptr);
            return s;
        }

        std::string known(REFKNOWNFOLDERID id)
        {
            PWSTR p = nullptr;
            std::string s;
            if (SUCCEEDED(SHGetKnownFolderPath(id, KF_FLAG_DEFAULT, nullptr, &p))) s = utf8(p);
            if (p) CoTaskMemFree(p);
            return s;
        }
    }

    const char* name() { return "windows"; }

    std::string known_folder(std::int32_t folder, std::int32_t& err)
    {
        err = Ok;
        switch (folder)
        {
            case Home: return known(FOLDERID_Profile);
            case Documents: return known(FOLDERID_Documents);
            case Downloads: return known(FOLDERID_Downloads);
            case Pictures: return known(FOLDERID_Pictures);
            case Music: return known(FOLDERID_Music);
            case Videos: return known(FOLDERID_Videos);
            case Desktop: return known(FOLDERID_Desktop);
            case AppData: case AppExternal: return known(FOLDERID_RoamingAppData);
            case Cache: return known(FOLDERID_LocalAppData);
            case Temp:
            {
                wchar_t buf[MAX_PATH + 2] = {};
                const DWORD n = GetTempPathW(MAX_PATH + 1, buf);
                return n ? utf8(buf) : std::string();
            }
            default: err = InvalidArgument; return std::string();
        }
    }
}
