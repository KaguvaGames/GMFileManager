// GMFileManager: macOS known folders (NSFileManager)
#include "fm_common.h"

#import <Foundation/Foundation.h>

namespace fm::platform
{
    namespace
    {
        std::string dir(NSSearchPathDirectory d)
        {
            @autoreleasepool
            {
                NSURL* url = [[NSFileManager defaultManager] URLsForDirectory:d inDomains:NSUserDomainMask].firstObject;
                return url ? std::string(url.path.UTF8String) : std::string();
            }
        }
    }

    const char* name() { return "macos"; }

    std::string known_folder(std::int32_t folder, std::int32_t& err)
    {
        err = Ok;
        @autoreleasepool
        {
            switch (folder)
            {
                case Home: return std::string(NSHomeDirectory().UTF8String);
                case Documents: return dir(NSDocumentDirectory);
                case Downloads: return dir(NSDownloadsDirectory);
                case Pictures: return dir(NSPicturesDirectory);
                case Music: return dir(NSMusicDirectory);
                case Videos: return dir(NSMoviesDirectory);
                case Desktop: return dir(NSDesktopDirectory);
                case AppData: case AppExternal: return dir(NSApplicationSupportDirectory);
                case Cache: return dir(NSCachesDirectory);
                case Temp: return std::string(NSTemporaryDirectory().UTF8String);
                default: err = InvalidArgument; return std::string();
            }
        }
    }
}
