// GMFileManager: the iOS platform layer (the shared C++ core in src/native does the file work).
//   Known folders: the app's own container (Documents is shown in the Files app when the extension option
//   FilesAppSharing is on). Downloads / Pictures / Music / Videos / Desktop don't exist for an app: Unsupported.
//   Dialogs (UIDocumentPickerViewController):
//     Open / OpenMultiple  copies of the picked files in the app's tmp folder (read and change them freely)
//     Folder               the folder itself, with security-scoped access kept as a bookmark (persist = true)
//     SaveBuffer / Export  the export sheet: the player picks where the file goes (iCloud Drive, On My iPhone...)
//     Save                 Unsupported: iOS has no "choose a path to write later" dialog; use SaveBuffer / Export
//   Kept access: folder bookmarks in NSUserDefaults, resolved and opened at start-up, listed by persisted().
#import "GMFileManager_ios.h"

#include "native/fm_common.h"

#import <UIKit/UIKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#include <algorithm>
#include <map>
#include <mutex>

@implementation GMFileManager
@end

// ---------------------------------------------------------------------------------------------------------------------
// The picker's delegate: one per dialog, kept alive until the player answers
// ---------------------------------------------------------------------------------------------------------------------

@interface GMFMPickerDelegate : NSObject <UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate>
{
@public
    fm::DialogRequest req;
    fm::DialogDone done;
    bool finished;
}
@end

namespace
{
    NSString* const kBookmarksKey = @"GMFileManager.bookmarks";  // { path: bookmark data }

    std::mutex g_mutex;
    std::map<std::string, NSURL*> g_open;     // kept folders with access started, by path
    GMFMPickerDelegate* g_delegate = nil;      // the open dialog's delegate (UIKit keeps only a weak reference)

    NSString* ns(const std::string& s)
    {
        NSString* r = [NSString stringWithUTF8String:s.c_str()];
        return r ? r : @"";
    }
    std::string str(NSString* s) { return s ? std::string(s.UTF8String) : std::string(); }

    std::string dir(NSSearchPathDirectory d)
    {
        NSURL* url = [[NSFileManager defaultManager] URLsForDirectory:d inDomains:NSUserDomainMask].firstObject;
        return url ? str(url.path) : std::string();
    }

    std::string trim_slash(std::string p)
    {
        while (p.size() > 1 && p.back() == '/') p.pop_back();
        return p;
    }

    NSDictionary* saved_bookmarks()
    {
        NSDictionary* d = [[NSUserDefaults standardUserDefaults] dictionaryForKey:kBookmarksKey];
        return d ? d : @{};
    }

    void save_bookmark(NSString* path, NSData* data)
    {
        NSMutableDictionary* d = [saved_bookmarks() mutableCopy];
        if (data) d[path] = data;
        else [d removeObjectForKey:path];
        [[NSUserDefaults standardUserDefaults] setObject:d forKey:kBookmarksKey];
    }

    // keeps a picked folder: access stays open for this run, the bookmark brings it back next time
    void keep_folder(NSURL* url)
    {
        NSError* err = nil;
        NSData* data = [url bookmarkDataWithOptions:0 includingResourceValuesForKeys:nil relativeToURL:nil error:&err];
        const std::string path = trim_slash(str(url.path));
        if (data) save_bookmark(ns(path), data);
        std::lock_guard<std::mutex> lock(g_mutex);
        if (g_open.find(path) == g_open.end()) g_open[path] = url;
        else [url stopAccessingSecurityScopedResource];   // already open: one access is enough
    }

    UIViewController* top_controller()
    {
        UIWindow* window = nil;
        if (@available(iOS 13.0, *))
        {
            for (UIScene* scene in UIApplication.sharedApplication.connectedScenes)
            {
                if (![scene isKindOfClass:[UIWindowScene class]]) continue;
                for (UIWindow* w in ((UIWindowScene*)scene).windows)
                    if (w.isKeyWindow) { window = w; break; }
                if (window) break;
            }
        }
        if (!window)
        {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
            window = UIApplication.sharedApplication.keyWindow;
            if (!window) window = UIApplication.sharedApplication.windows.firstObject;
#pragma clang diagnostic pop
        }
        UIViewController* vc = window.rootViewController;
        while (vc.presentedViewController && !vc.presentedViewController.isBeingDismissed) vc = vc.presentedViewController;
        return vc;
    }

    API_AVAILABLE(ios(14.0)) NSArray<UTType*>* content_types(const fm::DialogRequest& r)
    {
        if (r.kind == fm::KindFolder) return @[ UTTypeFolder ];
        NSMutableArray<UTType*>* types = [NSMutableArray array];
        for (const auto& f : r.filters)
            for (const auto& e : f.extensions)
            {
                UTType* t = [UTType typeWithFilenameExtension:ns(e)];
                if (t && ![types containsObject:t]) [types addObject:t];
            }
        if (types.count == 0) [types addObject:UTTypeItem];
        return types;
    }

    void finish(GMFMPickerDelegate* d, fm::DialogOutcome out)
    {
        if (!d || d->finished) return;
        d->finished = true;
        auto done = d->done;
        if (g_delegate == d) g_delegate = nil;
        if (done) done(std::move(out));
    }

    void present(fm::DialogRequest req, fm::DialogDone done)
    {
        UIViewController* top = top_controller();
        if (!top)
        {
            fm::DialogOutcome out;
            out.error = fm::NoActivity;
            out.message = "no view controller to show the picker from";
            done(std::move(out));
            return;
        }

        const bool exporting = req.kind == fm::KindSaveBuffer || req.kind == fm::KindExport;
        UIDocumentPickerViewController* picker = nil;
        if (@available(iOS 14.0, *))
        {
            if (exporting)
                picker = [[UIDocumentPickerViewController alloc] initForExportingURLs:@[ [NSURL fileURLWithPath:ns(req.source)] ] asCopy:YES];
            else
                picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:content_types(req) asCopy:(req.kind != fm::KindFolder)];
        }
        else
        {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
            if (exporting)
                picker = [[UIDocumentPickerViewController alloc] initWithURL:[NSURL fileURLWithPath:ns(req.source)] inMode:UIDocumentPickerModeExportToService];
            else if (req.kind == fm::KindFolder)
                picker = [[UIDocumentPickerViewController alloc] initWithDocumentTypes:@[ @"public.folder" ] inMode:UIDocumentPickerModeOpen];
            else
                picker = [[UIDocumentPickerViewController alloc] initWithDocumentTypes:@[ @"public.item" ] inMode:UIDocumentPickerModeImport];
#pragma clang diagnostic pop
        }

        GMFMPickerDelegate* d = [GMFMPickerDelegate new];
        d->req = req;
        d->done = std::move(done);
        d->finished = false;
        g_delegate = d;
        picker.delegate = d;
        picker.presentationController.delegate = d;   // swiping the sheet down counts as cancel
        picker.allowsMultipleSelection = !exporting && req.kind != fm::KindFolder && (req.multiple || req.kind == fm::KindOpenMultiple);
        if (@available(iOS 13.0, *))
        {
            if (!req.default_path.empty()) picker.directoryURL = [NSURL fileURLWithPath:ns(req.default_path) isDirectory:YES];
        }
        if (!req.title.empty()) picker.title = ns(req.title);
        [top presentViewController:picker animated:YES completion:nil];
    }

    void present_main(void* ctx)
    {
        auto* p = static_cast<std::pair<fm::DialogRequest, fm::DialogDone>*>(ctx);
        @autoreleasepool { present(std::move(p->first), std::move(p->second)); }
        delete p;
    }

    fm::DialogOutcome cancelled(const char* why)
    {
        fm::DialogOutcome out;
        out.error = fm::Cancelled;
        out.message = why;
        return out;
    }
}

@implementation GMFMPickerDelegate

- (void)documentPicker:(UIDocumentPickerViewController*)controller didPickDocumentsAtURLs:(NSArray<NSURL*>*)urls
{
    fm::DialogOutcome out;
    for (NSURL* url in urls)
    {
        if (req.kind == fm::KindFolder)
        {
            // the folder is outside the app: access must be started (and is kept for the run, and as a bookmark)
            if (![url startAccessingSecurityScopedResource])
            {
                out.error = fm::PermissionDenied;
                out.message = "no access to the picked folder";
                break;
            }
            if (req.persist) keep_folder(url);
            else
            {
                std::lock_guard<std::mutex> lock(g_mutex);
                g_open[trim_slash(str(url.path))] = url;   // open for this run only
            }
        }
        out.locations.push_back(trim_slash(str(url.path)));
        out.names.push_back(str(url.lastPathComponent));
    }
    if (out.error == fm::Ok && out.locations.empty()) out = cancelled("nothing was picked");
    finish(self, std::move(out));
}

- (void)documentPickerWasCancelled:(UIDocumentPickerViewController*)controller
{
    finish(self, cancelled("cancelled"));
}

- (void)presentationControllerDidDismiss:(UIPresentationController*)presentationController
{
    finish(self, cancelled("cancelled"));
}

@end

// ---------------------------------------------------------------------------------------------------------------------
// fm::platform for iOS
// ---------------------------------------------------------------------------------------------------------------------

namespace fm::platform
{
    const char* name() { return "ios"; }

    std::string known_folder(std::int32_t folder, std::int32_t& err)
    {
        err = Ok;
        @autoreleasepool
        {
            switch (folder)
            {
                case Home: return str(NSHomeDirectory());
                case Documents: case AppExternal: return dir(NSDocumentDirectory);
                case AppData: return dir(NSApplicationSupportDirectory);
                case Cache: return dir(NSCachesDirectory);
                case Temp: return str(NSTemporaryDirectory());
                case Downloads: case Pictures: case Music: case Videos: case Desktop: err = Unsupported; return std::string();
                default: err = InvalidArgument; return std::string();
            }
        }
    }

    bool dialog_supported(std::int32_t kind)
    {
        switch (kind)
        {
            case KindOpen: case KindOpenMultiple: case KindFolder: case KindSaveBuffer: case KindExport: return true;
            default: return false;   // KindSave: no such dialog on iOS
        }
    }

    bool export_is_final() { return true; }

    void dialog_start(const DialogRequest& req, DialogDone done)
    {
        // UIKit only on the main thread
        auto* p = new std::pair<DialogRequest, DialogDone>(req, std::move(done));
        dispatch_async_f(dispatch_get_main_queue(), p, present_main);
    }

    std::vector<std::string> persisted()
    {
        std::vector<std::string> out;
        @autoreleasepool
        {
            for (NSString* path in saved_bookmarks()) out.push_back(str(path));
        }
        std::sort(out.begin(), out.end());
        return out;
    }

    std::int32_t persisted_release(std::string_view location)
    {
        @autoreleasepool
        {
            const std::string path = trim_slash(normalize(location));
            NSString* key = ns(path);
            const bool saved = saved_bookmarks()[key] != nil;
            NSURL* url = nil;
            {
                std::lock_guard<std::mutex> lock(g_mutex);
                auto it = g_open.find(path);
                if (it != g_open.end()) { url = it->second; g_open.erase(it); }
            }
            if (url) [url stopAccessingSecurityScopedResource];
            if (saved) save_bookmark(key, nil);
            return (saved || url) ? Ok : NotFound;
        }
    }

    void startup()
    {
        @autoreleasepool
        {
            // open every kept folder again; a bookmark that no longer resolves is dropped, a stale one renewed
            NSDictionary* all = saved_bookmarks();
            for (NSString* path in all)
            {
                BOOL stale = NO;
                NSError* err = nil;
                NSURL* url = [NSURL URLByResolvingBookmarkData:all[path] options:0 relativeToURL:nil bookmarkDataIsStale:&stale error:&err];
                if (!url) { save_bookmark(path, nil); continue; }
                if (![url startAccessingSecurityScopedResource]) continue;
                const std::string now = trim_slash(str(url.path));
                if (stale || now != str(path))
                {
                    save_bookmark(path, nil);
                    NSData* fresh = [url bookmarkDataWithOptions:0 includingResourceValuesForKeys:nil relativeToURL:nil error:nil];
                    if (fresh) save_bookmark(ns(now), fresh);
                }
                std::lock_guard<std::mutex> lock(g_mutex);
                g_open[now] = url;
            }
        }
    }

    void shutdown()
    {
        std::map<std::string, NSURL*> open;
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            open.swap(g_open);
        }
        for (auto& e : open) [e.second stopAccessingSecurityScopedResource];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (g_delegate) finish(g_delegate, cancelled("the extension shut down"));
        });
    }
}
