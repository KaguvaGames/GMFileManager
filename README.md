# GMFileManager

Files and folders outside GameMaker's sandbox, native file dialogs and the browser's file picker, with **one GML API
on every platform**. It joins what used to be four separate extensions (FileManager, External FileManager, Native File
Dialogs, Browser File Picker).

- **File manager**: list (async), info, size, exists, copy / move / delete (files and whole folders), make folders,
  read and write files straight from / into buffers, text in UTF-8, async copy with cancel, free space.
- **Known folders**: Home, Documents, Downloads, Pictures, Music, Videos, Desktop, AppData, Cache, Temp, AppExternal.
- **Dialogs**: open file(s), save, pick folder, save a buffer, export a file; filters in GameMaker's own format
  (`"Images|*.png;*.jpg|All files|*.*"`).
- **Outside the app on mobile**: Android Storage Access Framework (folder and file URIs, permissions kept across
  restarts); iOS document picker with security-scoped bookmarks, and the app's Documents shown in the Files app.
- **Browser**: open file(s) with the page's file picker (the bytes go into an in-memory folder the game reads like any
  other), save a buffer / export a file as a download.

Results of slow work (listing, async copy, dialogs) come back through **callbacks**, called exactly once per request,
on the game's thread, at the start of a later frame. Every function also returns an error code at once, and
`file_manager_last_error()` / `file_manager_last_error_code()` say what the last call did.

Desktop dialogs use [nativefiledialog-extended](https://github.com/btzy/nativefiledialog-extended) 1.4.1 (zlib licence;
`source/.../third_party/nfd/LICENSE`): IFileDialog on Windows, NSOpenPanel / NSSavePanel on macOS, the XDG desktop
portal over D-Bus on Linux (no GTK needed).

## When to use it

**A good choice for:**

- Editors and tools that open and save files anywhere, with the system's own file windows.
- Listing, copying, moving and deleting files and whole folders outside the game's save area.
- Letting players bring in or export a file on phones and in browsers with the same functions.

**Better with something else:**

- Normal saves and settings: buffer_save, buffer_load and the ini functions already work in the game's save area.
- Asking for one file on Windows or a Mac: get_open_filename and get_save_filename are built in.
- Phone games that depend on the file picker: on phones and Macs the pickers were not tried by a person yet.

## Status (2026-12-22)

| Platform | Built | Autotest |
|---|---|---|
| Windows x64 | yes (VS 2022, /W4, no warnings) | **124 / 124 pass**; with real dialogs driven by a key-pressing helper **137 / 137 pass** |
| macOS universal (arm64 + x86_64, 11.0+) | yes | **124 / 124 pass** (dialogs not automated: see the human checklist) |
| HTML5 (browser) | yes (`GMFileManager.js`) | **128 / 128 pass** in headless Edge (file picker / download need a person) |
| iOS (xcframework: arm64, simulator arm64 + x86_64) | yes (`nm`: every symbol inside resolves) | **126 / 126 pass** on a real iPhone 13; pickers not tried |
| Android (Java, SAF; arm64) | yes: demo APK builds (Gradle, target 36, 16.7 MB) | **124 / 124 pass** on an Android 15 emulator (arm64) and on a real Pixel 9 (Android 17); pickers not tried |
| Linux x64 | yes (clang, built on Ubuntu 22.04) | **127 / 127 pass** on Ubuntu 24.04; with real GNOME dialogs driven by a key-pressing helper **140 / 140 pass** |

"Autotest" is the demo's own test page (`rm_fm_tests`): every non-interactive function, error paths included, and a
check that every request's callback came exactly once.

## Quick start

```gml
// Where things are
var _docs = file_manager_get_known_folder(FileManagerFolder.Documents);   // "C:/Users/you/Documents/" (always ends in /)

// Write and read
file_manager_write_text(_docs + "notes.txt", "Hello", false);
var _text = file_manager_read_text(_docs + "notes.txt");

// Into / out of buffers
var _size = file_manager_get_size(_docs + "level.bin");
var _buf = buffer_create(_size, buffer_fixed, 1);
var _n = file_manager_read(_docs + "level.bin", _buf, 0, 0, -1);  // returns the bytes read, or an error (< 0)
buffer_set_used_size(_buf, _n);   // the extension writes through the buffer's address: GameMaker doesn't see it

// List a folder (async)
file_manager_list(_docs, function(_r)
{
    if (!_r.success) { show_debug_message("can't list: " + _r.message); return; }
    for (var _i = 0; _i < array_length(_r.entries); _i++)
    {
        var _e = _r.entries[_i];
        show_debug_message((_e.is_directory ? "[dir] " : "") + _e.name + " " + string(_e.size));
    }
});

// Ask the player for a file
var _o = new FileDialogOptions();
_o.title = "Open a level";
_o.filters = "Levels|*.lvl|All files|*.*";
file_dialog_open_file(_o, function(_r)
{
    if (_r.success) load_level(_r.location);
    else if (!_r.cancelled) show_debug_message("dialog failed: " + _r.message);
});

// Save bytes where the player says (a download in a browser, the export sheet on iOS)
file_dialog_save_buffer(_buf, 0, buffer_get_size(_buf), undefined, function(_r) { /* _r.success, _r.location */ });
```

A **location** is a path with forward slashes on desktop, a path or a `content://` URI on Android, and a path inside
the in-memory folders in a browser. Treat it as an opaque string: pass back exactly what a function gave you.

## API

Errors are `FileManagerError` values (all negative except `Ok`): `NotFound`, `AlreadyExists`, `PermissionDenied`,
`NotADirectory`, `IsADirectory`, `NotEmpty`, `InvalidArgument`, `IoError`, `Unsupported`, `Cancelled`, `Busy`,
`NoSpace`, `BufferTooSmall`, `NoActivity` (Android/iOS: no screen to show a picker on), `InvalidRequest`.

| Function | Returns |
|---|---|
| `file_manager_get_version()` | `"GMFileManager 1.0.0 (windows)"` |
| `file_manager_last_error_code()` / `file_manager_last_error()` | what the last call did (code / text) |
| `file_manager_shutdown()` | cancels open dialogs and jobs (the extension's finish function also does it) |
| `file_manager_get_known_folder(folder)` | the folder, ending in `/`; `""` + `Unsupported` where the platform has none |
| `file_manager_exists(loc)` / `file_manager_is_directory(loc)` | bool |
| `file_manager_get_size(loc)` | bytes, or an error (`IsADirectory` for a folder) |
| `file_manager_get_info(loc)` | `FileManagerInfo` {error, exists, type, is_directory, name, location, size, modified (unix seconds), is_hidden, is_readonly, is_symlink, mime} |
| `file_manager_list(loc, callback)` | request id; callback gets `FileManagerListResult` {request, success, error, message, location, entries[]} |
| `file_manager_child(loc, name)` / `file_manager_parent(loc)` | joined / parent location (works for Android folder URIs too) |
| `file_manager_get_free_space(loc)` | bytes free on that volume |
| `file_manager_create_directory(loc, recursive)` | error code (`Ok` when it already exists) |
| `file_manager_create_directory_in(parent, name)` / `file_manager_create_file_in(parent, name, mime)` | the new (or existing) location; the way to make things inside picked folders |
| `file_manager_delete(loc, recursive)` | error code (`NotEmpty` for a full folder without recursive) |
| `file_manager_copy(src, dst, overwrite)` / `file_manager_move(src, dst, overwrite)` | error code; folders are copied / moved whole |
| `file_manager_copy_async(src, dst, overwrite, callback)` | request id; callback gets `FileManagerResult` {request, success, error, message, bytes} |
| `file_manager_cancel(request)` | `Ok`, or `InvalidRequest` when it already finished; the callback then says `Cancelled` and no partial file is left |
| `file_manager_read(loc, buffer, buffer_offset, file_offset, size)` | bytes read (`size` -1 = to the end; `BufferTooSmall` when they don't fit) |
| `file_manager_write(loc, buffer, buffer_offset, size, append)` | bytes written (`size` -1 = rest of the buffer) |
| `file_manager_read_text(loc)` / `file_manager_write_text(loc, text, append)` | UTF-8; a BOM is dropped |
| `file_manager_persisted_count()` / `_get(i)` / `_release(loc)` | places whose access is kept across restarts (Android URIs, iOS folder bookmarks; none on desktop) |
| `file_dialog_is_supported(kind)` / `file_dialog_is_open()` | bool |
| `file_dialog_open_file(options, cb)` | request id; `options.multiple = true` for several files |
| `file_dialog_save_file(options, cb)` | the chosen location; the game then writes there |
| `file_dialog_pick_folder(options, cb)` | the chosen folder (kept when `options.persist`, the default) |
| `file_dialog_save_buffer(buffer, offset, size, options, cb)` | asks where, then writes the bytes (copied at the call: the buffer can be freed at once) |
| `file_dialog_export_file(source, options, cb)` | asks where, then copies the file there |

`FileDialogOptions` (every field optional): `title`, `filters`, `default_path`, `default_name`, `multiple`, `persist`.
Dialog callbacks get `FileDialogResult` {request, success, cancelled, error, message, kind, locations[], names[],
location (the first one)}. Only one dialog at a time: a second call answers `Busy` (and its callback says so).
A call that fails before anything starts (bad range, missing source, unsupported kind) still calls its callback once.

### What each platform does

| | Windows / macOS / Linux | Android | iOS | Browser |
|---|---|---|---|---|
| Known folders | all (AppExternal = AppData) | the app's own folders (no permission); Desktop: `Unsupported` | the app's container: Home, Documents, AppData, Cache, Temp (AppExternal = Documents); others `Unsupported` | `/appdata/`, `/cache/`, `/temp/` in memory; others `Unsupported` |
| Open file(s) | native dialog | SAF picker, `content://` URIs (read access kept if `persist`) | document picker; you get copies in the app's tmp folder | `<input type=file>`; files land in `/picked/<request>/` |
| Save file | native dialog | SAF "create document" (an empty file you then write) | `Unsupported`: use save_buffer / export_file | `Unsupported` |
| Pick folder | native dialog | SAF tree, permission kept: list / create / delete inside it | folder with a security-scoped bookmark, reopened at start | `Unsupported` |
| Save buffer / export | save dialog, then written | SAF "create document", then written | export sheet (Files, iCloud Drive...) | a download (the browser decides where) |

## Extension options

- **iOS FilesAppSharing** (default on): adds `UIFileSharingEnabled` and `LSSupportsOpeningDocumentsInPlace` to the
  Info.plist, so the game's Documents folder shows in the Files app and in Finder / iTunes file sharing.

## Android

Pure Java (extgen `java` mode, `AndroidSource/Java/GMFileManager.java`), no NDK library. Needs minimum SDK 23 (the
demo uses 23, target 36). No storage permission is asked for: the app's own folders need none, and everything else goes
through the system pickers.

## Demo project

`source/GMFileManager_gml/GMFileManager.yyp`:

- **File browser**: known folders, async listing, info, new folder / new text file, duplicate (async copy), delete,
  export, kept places and pick folder.
- **Dialogs**: every dialog kind, and two dialogs at once (shows `Busy`).
- **Import / export buffers**: import a file into a buffer (hex preview, images shown as a sprite), export a
  screenshot, export a CSV made in a buffer.
- **Autotest**: every non-interactive check. Runs by itself with `GMFM_AUTOTEST=1` or `-autotest`; writes
  `gmfm_autotest_log.txt` in the save area (prefixed: the Mac test runner shares one save folder) and ends the game.

## Building and testing

- Bindings are generated by **extgen** from `extensions/GMFileManager/source/spec.gmidl`
  (`tools/extgen.sh` runs it on the Mac and syncs the demo; only `spec.gmidl`, `src/`, the JS file, docs and the demo
  are hand-written).
- Windows: `tools/windows/fm_build.ps1` (DLL), `tools/windows/fm_task.ps1 [-DialogTest]` (builds and runs the
  autotest in the logged-in desktop session; `-DialogTest` also opens the real dialogs and
  `fm_dialog_helper.ps1` presses Enter / Esc / types in them).
- macOS: `tools/mac/fm_run_mac.sh` (dylib + Igor + autotest).
- iOS: on the Mac, `cmake --preset ios-xcframework-native-release` then
  `cmake --build out/build/ios-xcframework-native-release --config Release --target package_ios_xcframework`
  (writes `iOSSourceFromMac/GMFileManager.zip`).
- Android: `tools/windows/fm_android.ps1` (APK signed with the debug key).
  `-Autotest` makes an APK that runs its checks as soon as it opens, for an emulator or a phone.
- Linux: `tools/push_linux.sh` copies the source to the build machine; there, in `extensions/GMFileManager/source`,
  `cmake --preset linux-clang-x64-release` then `cmake --build --preset linux-clang-x64-release` (needs clang, ninja and
  `libdbus-1-dev`; build on Ubuntu 22.04 so the library also loads there). `tools/linux/fm_dialog_helper.py` presses the
  keys in the real dialogs when the demo runs with `GMFM_AUTOTEST=1 GMFM_DIALOG_TEST=1` (X11 session).
- HTML5: GameNetworkingSockets' `tools/html5_check` (Igor `-- HTML5 zip`, headless Edge).

## What a human must check

The autotest can't click real pickers (except on Windows and on Linux with GNOME, where a helper presses the keys). Before a release, on
each platform, with the demo's **Dialogs** page:

1. **macOS**: Open file (filter shows only the listed types, "All files" when given), Open several, Save (default
   name and folder used), Pick folder, Save buffer (the file has the bytes), Export; Esc gives `cancelled`; the dialog
   comes up in front of the game window, and full screen still works afterwards.
2. **Linux**: Open several and filters on GNOME (the rest is automated there), the whole list on KDE; also a desktop without a portal
   (the callback must say `Unsupported` / an error, never hang).
3. **Windows**: Open several, filters, and opening a dialog while the game is full screen.
4. **Android** (a phone with Files by Google, and one with the maker's file app):
   - Open file / several (the content URI reads back with file_manager_read), Save file (an empty file appears, and
     writing to it works), Save buffer and Export (the file has the right bytes and name).
   - Pick folder, then in the **File browser** page: list it, make a folder and a file inside, delete them.
   - Close and reopen the app: the folder is still in "kept places" and can still be listed; Release removes it.
   - Back button on a picker gives `cancelled`; rotating the phone while a picker is open still answers once.
5. **iOS** (a device; the simulator for a first look):
   - Open file / several, Pick folder (list it, make and delete inside), Save buffer and Export (export sheet;
     the file appears where you chose).
   - Restart the app: the picked folder is still kept and listable. Swipe the sheet down: `cancelled`.
   - With FilesAppSharing on, the game's Documents folder shows in the Files app.
6. **Browsers** (Chrome, Firefox, Safari; desktop and phone):
   - Open file and Open several (the bytes are right, the names too), Cancel in the picker (Chrome / Edge / Firefox
     send `cancelled`; Safari may only notice when the page gets the focus back).
   - Save buffer / Export download a file with the right name and bytes.

## Known limits

- Linux: the library needs `libdbus-1.so.3` (every desktop distribution has it) and the dialogs need a desktop portal.
  Closing a dialog counts as `cancelled`. A dialog still open when the game ends stays on the screen until it is closed.
- Linux: GameMaker ships included files with lower-case names. A path inside the game's own `assets` folder that
  doesn't exist as written is also tried in lower case, so `working_directory + "Level.bin"` works. Everywhere else,
  upper and lower case matter.
- Desktop dialogs are modal to the game window on Windows (the game keeps running underneath: its thread isn't
  blocked) and run on the main thread on macOS.
- Android: folders can be copied only between paths (copy the files one by one into a picked folder); a URI can't be
  written before it exists (use `file_manager_create_file_in` or the save dialog).
- iOS: a file picked with Open is a copy; write back with Export. Kept access is for folders.
- Browser: the in-memory folders are lost when the page closes; there is no real disk.
- extgen's HTML5 support has two gaps the JS file works around without touching generated code (see the comments at
  the top of `GMFileManager.js`): the callback dispatcher's handler and the callback handles.

## Support

GMFileManager is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMFileManager: free to use, also in games you sell. Your game's credits must say "Uses GMFileManager by Kaguva Games". See [LICENSE](LICENSE).
nativefiledialog-extended: zlib licence.
