/// GMFileManager demo: a small file browser.
/// Everything goes through the extension, so it works outside GameMaker's sandbox, and on Android also inside folders
/// picked with the Storage Access Framework (content:// tree URIs), and in a browser on the files the user picked.

loc = "";              // the folder shown
entries = [];          // FileManagerInfo[] of `loc`, folders first
request = 0;           // the file_manager_list request we wait for (older answers are ignored)
loading = false;
sel = -1;              // selected entry
scroll = 0;
history = [];          // folders we came from (Up uses it where a location has no parent, e.g. content:// URIs)
status = "";
status_ok = true;
counter = 1;           // numbers the "New folder N" / "note N.txt" names
last_click_time = 0;
last_click_index = -1;
info_for = "";         // the selected entry whose info is cached
info = undefined;
info_text = "";

folders = [
    ["Home", FileManagerFolder.Home], ["Documents", FileManagerFolder.Documents], ["Downloads", FileManagerFolder.Downloads],
    ["Pictures", FileManagerFolder.Pictures], ["Music", FileManagerFolder.Music], ["Videos", FileManagerFolder.Videos],
    ["Desktop", FileManagerFolder.Desktop], ["App data", FileManagerFolder.AppData], ["Cache", FileManagerFolder.Cache],
    ["Temp", FileManagerFolder.Temp], ["App external", FileManagerFolder.AppExternal]
];
folder_paths = array_create(array_length(folders), "");
for (var _i = 0; _i < array_length(folders); _i++) folder_paths[_i] = file_manager_get_known_folder(folders[_i][1]) ?? "";

set_status = function(_text, _ok)
{
    status = _text;
    status_ok = _ok;
};

/// Lists `_loc` (async). `_push` keeps the current folder in the history for Up.
open_folder = function(_loc, _push)
{
    if (_loc == "") return;
    if (_push && loc != "") array_push(history, loc);
    loc = _loc;
    refresh();
};

refresh = function()
{
    loading = true;
    sel = -1;
    info_for = "";
    var _me = id;
    request = file_manager_list(loc, method(_me, on_list));
    if (request < 0)
    {
        // the callback still comes with the same error; nothing else to do
        set_status("list: " + fm_error_name(request) + " " + file_manager_last_error(), false);
    }
};

on_list = function(_r)
{
    if (_r.request != request) return;  // an older listing
    loading = false;
    if (!_r.success)
    {
        entries = [];
        set_status("Can't list " + _r.location + ": " + fm_error_name(_r.error) + " " + _r.message, false);
        return;
    }
    entries = _r.entries;
    array_sort(entries, function(_a, _b)
    {
        if (_a.is_directory != _b.is_directory) return _a.is_directory ? -1 : 1;
        var _na = string_lower(_a.name), _nb = string_lower(_b.name);
        return _na < _nb ? -1 : (_na > _nb ? 1 : 0);
    });
    scroll = 0;
    set_status(string(array_length(entries)) + " items", true);
};

go_up = function()
{
    var _p = file_manager_parent(loc);
    if (_p != "")
    {
        open_folder(_p, false);
        return;
    }
    if (array_length(history) > 0)
    {
        var _prev = array_pop(history);
        open_folder(_prev, false);
    }
};

/// A name that does not exist yet in this folder
fresh_name = function(_base, _ext)
{
    var _guard = 0;
    while (_guard < 1000)
    {
        var _n = _base + " " + string(counter) + _ext;
        counter++;
        _guard++;
        var _taken = false;
        for (var _i = 0; _i < array_length(entries); _i++) if (entries[_i].name == _n) _taken = true;
        if (!_taken) return _n;
    }
    return _base + " " + string(get_timer()) + _ext;
};

on_copy = function(_r)
{
    if (_r.success) set_status("Copied " + fm_ui_size(_r.bytes), true);
    else set_status("Copy failed: " + fm_error_name(_r.error) + " " + _r.message, false);
    refresh();
};

on_pick_folder = function(_r)
{
    if (_r.success) open_folder(_r.location, true);
    else set_status("Pick folder: " + fm_dialog_result_text(_r), _r.cancelled);
};

// Start in Documents (or the first folder the platform has)
var _start = folder_paths[1];
for (var _i = 0; _start == "" && _i < array_length(folder_paths); _i++) _start = folder_paths[_i];
if (_start != "") open_folder(_start, false);
else set_status("No known folders on this platform: pick one with the button", false);
