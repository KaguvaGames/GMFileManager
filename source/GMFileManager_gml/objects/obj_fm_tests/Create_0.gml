/// GMFileManager autotest: every non-interactive function, run step by step (async steps wait for their callback).
/// Writes gmfm_autotest_log.txt in the save area; in autotest mode the game ends when done.
/// Every async call's callback is counted: each request must call back exactly once.

lines = [];
passes = 0;
fails = 0;
step_i = 0;
waiting = false;
wait_name = "";
wait_until = 0;
finished = false;
grace = 0;             // frames to wait at the end for late (duplicate) callbacks
calls = {};            // request id -> number of callbacks
started = false;
platform = os_browser != browser_not_a_browser ? "html5" : string(os_type);
cancel_req = 0;
pending_rejects = 0;
expected_reject = {};
dlg_bytes = -1;

log = function(_line)
{
    array_push(lines, _line);
    show_debug_message("GMFM " + _line);
};

check = function(_name, _cond, _detail = "")
{
    if (_cond) { passes++; log("PASS " + _name); }
    else { fails++; log("FAIL " + _name + "  [" + string(_detail) + "] last error: " + file_manager_last_error()); }
};

/// Counts a callback for a request
count_call = function(_request)
{
    var _k = string(_request);
    calls[$ _k] = (calls[$ _k] ?? 0) + 1;
};

/// Marks a request that must call back once
expect_call = function(_request)
{
    var _k = string(_request);
    if (!variable_struct_exists(calls, _k)) calls[$ _k] = 0;
};

wait_for = function(_name, _ms = 20000)
{
    waiting = true;
    wait_name = _name;
    wait_until = current_time + _ms;
};

done_waiting = function() { waiting = false; };

temp = file_manager_get_known_folder(FileManagerFolder.Temp) ?? "";
work = temp + "gmfm_autotest_" + string(floor(date_current_datetime() * 86400) mod 100000000) + "_" + string(get_timer() mod 1000000) + "/";
big_size = 24 * 1024 * 1024;

steps = [];

// ---- library -------------------------------------------------------------------------------------------------------
array_push(steps, function()
{
    var _v = file_manager_get_version();
    check("version", is_string(_v) && string_pos("GMFileManager 1.", _v) == 1, _v);
    log("info: " + string(_v) + " on " + platform);
    check("last error starts Ok", file_manager_last_error_code() == FileManagerError.Ok, file_manager_last_error_code());
});

// ---- known folders ---------------------------------------------------------------------------------------------------
array_push(steps, function()
{
    check("temp folder", temp != "" && string_char_at(temp, string_length(temp)) == "/", temp);
    check("temp exists", file_manager_is_directory(temp), temp);
    var _names = ["Home", "Documents", "Downloads", "Pictures", "Music", "Videos", "Desktop", "AppData", "Cache", "Temp", "AppExternal"];
    for (var _f = 0; _f <= FileManagerFolder.AppExternal; _f++)
    {
        var _p = file_manager_get_known_folder(_f);
        var _code = file_manager_last_error_code();
        log("info: folder " + _names[_f] + " = \"" + _p + "\" " + (_p == "" ? fm_error_name(_code) : ""));
        check("folder " + _names[_f] + " answers", (_p != "" && _code == FileManagerError.Ok) || (_p == "" && (_code == FileManagerError.Unsupported || _code == FileManagerError.NotFound)), fm_error_name(_code));
    }
    var _home = file_manager_get_known_folder(FileManagerFolder.Home);
    check("home exists", _home == "" || file_manager_is_directory(_home), _home);
    var _bad = file_manager_get_known_folder(99);
    check("folder 99 is InvalidArgument", _bad == "" && file_manager_last_error_code() == FileManagerError.InvalidArgument, file_manager_last_error_code());
    check("free space > 0", file_manager_get_free_space(temp) > 0, file_manager_get_free_space(temp));
});

// ---- folders -------------------------------------------------------------------------------------------------------
array_push(steps, function()
{
    check("work dir missing first", !file_manager_exists(work));
    check("mkdir recursive", file_manager_create_directory(work + "a/b/c", true) == FileManagerError.Ok, work);
    check("mkdir is a folder", file_manager_is_directory(work + "a/b/c"));
    check("mkdir again is Ok", file_manager_create_directory(work + "a/b/c", false) == FileManagerError.Ok);
    var _r = file_manager_create_directory(work + "x/y", false);
    check("mkdir without parent is NotFound", _r == FileManagerError.NotFound, fm_error_name(_r));
    check("last error code follows", file_manager_last_error_code() == FileManagerError.NotFound && file_manager_last_error() != "");
    var _d = file_manager_create_directory_in(work, "made_in");
    check("create_directory_in", _d != "" && file_manager_is_directory(_d), _d);
    var _bad = file_manager_create_directory_in(work, "a/b");
    check("create_directory_in refuses a/b", _bad == "" && file_manager_last_error_code() == FileManagerError.InvalidArgument, _bad);
    var _c = file_manager_child(work, "q.txt");
    check("child joins", _c == work + "q.txt", _c);
    check("child refuses ..", file_manager_child(work, "..") == "");
    var _p = file_manager_parent(work + "a");
    check("parent of child", _p == work || _p + "/" == work, _p);
    var _p2 = file_manager_parent(work + "a/b/");
    check("parent of folder/", _p2 == work + "a/" || _p2 == work + "a", _p2);
});

// ---- included files on Linux (GameMaker ships them with lower-case names; the extension finds them anyway) -----------
if (os_type == os_linux) array_push(steps, function()
{
    var _f = working_directory + "GMFM_Sample.txt";
    check("included file by its real name", file_manager_exists(_f) && string_pos("GMFileManager sample", file_manager_read_text(_f)) == 1, _f);
    check("copy an included file", file_manager_copy(_f, work + "sample.txt", false) == FileManagerError.Ok && file_manager_get_size(work + "sample.txt") == file_manager_get_size(_f));
    check("case matters outside the assets folder", !file_manager_exists(work + "Sample.txt"));
});

// ---- text ----------------------------------------------------------------------------------------------------------
array_push(steps, function()
{
    var _f = work + "text.txt";
    var _t = "Hello, mundo! ñ é 中文\nline 2";
    check("write_text", file_manager_write_text(_f, _t, false) == FileManagerError.Ok);
    var _back = file_manager_read_text(_f);
    check("read_text round trip", _back == _t, _back);
    check("size is UTF-8 bytes", file_manager_get_size(_f) == string_byte_length(_t), file_manager_get_size(_f));
    check("append text", file_manager_write_text(_f, "!", true) == FileManagerError.Ok && file_manager_read_text(_f) == _t + "!");
    // a BOM is dropped
    var _b = buffer_create(6, buffer_fixed, 1);
    buffer_write(_b, buffer_u8, 0xEF); buffer_write(_b, buffer_u8, 0xBB); buffer_write(_b, buffer_u8, 0xBF);
    buffer_write(_b, buffer_u8, ord("a")); buffer_write(_b, buffer_u8, ord("b")); buffer_write(_b, buffer_u8, ord("c"));
    file_manager_write(work + "bom.txt", _b, 0, 6, false);
    buffer_delete(_b);
    check("BOM dropped", file_manager_read_text(work + "bom.txt") == "abc", file_manager_read_text(work + "bom.txt"));
    var _missing = file_manager_read_text(work + "nope.txt");
    check("read_text missing", _missing == "" && file_manager_last_error_code() == FileManagerError.NotFound, file_manager_last_error_code());
    check("empty file", file_manager_write_text(work + "empty.txt", "", false) == FileManagerError.Ok && file_manager_get_size(work + "empty.txt") == 0);
});

// ---- info ----------------------------------------------------------------------------------------------------------
array_push(steps, function()
{
    var _i = file_manager_get_info(work + "text.txt");
    check("info exists", _i.exists && _i.error == FileManagerError.Ok, _i.error);
    check("info file", _i.type == FileManagerType.File && !_i.is_directory, _i.type);
    check("info name", _i.name == "text.txt", _i.name);
    check("info size", _i.size == file_manager_get_size(work + "text.txt"), _i.size);
    check("info modified", _i.modified > 1700000000 && _i.modified < 4102444800, _i.modified);
    check("info location", _i.location == work + "text.txt", _i.location);
    check("info not readonly", !_i.is_readonly);
    var _d = file_manager_get_info(work + "a");
    check("info folder", _d.exists && _d.is_directory && _d.type == FileManagerType.Directory && _d.name == "a", _d.name);
    var _m = file_manager_get_info(work + "missing.bin");
    check("info missing", !_m.exists && _m.error == FileManagerError.NotFound && _m.type == FileManagerType.None, _m.error);
    check("size of folder is IsADirectory", file_manager_get_size(work + "a") == FileManagerError.IsADirectory, file_manager_get_size(work + "a"));
    check("size of missing is NotFound", file_manager_get_size(work + "zz") == FileManagerError.NotFound);
    check("exists empty string false", !file_manager_exists(""));
});

// ---- buffers -------------------------------------------------------------------------------------------------------
array_push(steps, function()
{
    var _f = work + "data.bin";
    var _a = buffer_create(1000, buffer_fixed, 1);
    fm_test_fill(_a, 7);
    check("write buffer", file_manager_write(_f, _a, 0, 1000, false) == 1000);
    check("size 1000", file_manager_get_size(_f) == 1000);
    var _b = buffer_create(1000, buffer_fixed, 1);
    check("read all", file_manager_read(_f, _b, 0, 0, -1) == 1000);
    check("same bytes", fm_test_same(_a, 0, _b, 0, 1000));
    var _c = buffer_create(64, buffer_fixed, 1);
    check("read range", file_manager_read(_f, _c, 10, 100, 50) == 50);
    check("range bytes", fm_test_same(_a, 100, _c, 10, 50));
    var _r1 = file_manager_read(_f, _c, 0, 990, 50);
    check("read past end gives the rest", _r1 == 10, _r1);
    var _r2 = file_manager_read(_f, _c, 0, 2000, 10);
    check("read at end gives 0", _r2 == 0, _r2);
    var _r = file_manager_read(_f, _c, 0, 0, -1);
    check("too small is BufferTooSmall", _r == FileManagerError.BufferTooSmall, fm_error_name(_r));
    var _r3 = file_manager_read(_f, _c, 65, 0, 1);
    check("bad buffer offset", _r3 == FileManagerError.InvalidArgument, _r3);
    var _r4 = file_manager_write(_f, _c, 60, 10, false);
    check("write range outside", _r4 == FileManagerError.InvalidArgument, _r4);
    check("append", file_manager_write(_f, _a, 500, 500, true) == 500 && file_manager_get_size(_f) == 1500, file_manager_get_size(_f));
    var _d = buffer_create(1500, buffer_fixed, 1);
    file_manager_read(_f, _d, 0, 0, -1);
    check("appended bytes", fm_test_same(_a, 500, _d, 1000, 500));
    var _r5 = file_manager_write(work + "rest.bin", _a, 900, -1, false);
    check("write size -1 = rest", _r5 == 100, _r5);
    var _r6 = file_manager_write(work + "nope/x.bin", _a, 0, 1, false);
    check("write into missing folder", _r6 == FileManagerError.NotFound, fm_error_name(_r6));
    var _r7 = file_manager_write(work + "a", _a, 0, 1, false);
    check("write onto a folder", _r7 == FileManagerError.IsADirectory, fm_error_name(_r7));
    var _r8 = file_manager_read(work + "a", _b, 0, 0, -1);
    check("read a folder", _r8 == FileManagerError.IsADirectory, fm_error_name(_r8));
    // a grow buffer: the extension sees its current size
    var _g = buffer_create(16, buffer_grow, 1);
    check("grow buffer too small", file_manager_read(_f, _g, 0, 0, -1) == FileManagerError.BufferTooSmall);
    buffer_resize(_g, 1500);
    check("grow buffer after resize", file_manager_read(_f, _g, 0, 0, -1) == 1500);
    buffer_delete(_a); buffer_delete(_b); buffer_delete(_c); buffer_delete(_d); buffer_delete(_g);
    var _lb = fm_load_buffer(_f);
    check("fm_load_buffer + used size", _lb >= 0 && buffer_get_size(_lb) == 1500 && buffer_get_used_size(_lb) == 1500, _lb);
    if (_lb >= 0) buffer_delete(_lb);
});

// ---- create_file_in, copy, move, delete ------------------------------------------------------------------------------
array_push(steps, function()
{
    var _n = file_manager_create_file_in(work, "new.txt", "text/plain");
    check("create_file_in", _n == work + "new.txt" && file_manager_exists(_n) && file_manager_get_size(_n) == 0, _n);
    file_manager_write_text(_n, "keep", false);
    var _again = file_manager_create_file_in(work, "new.txt", "");
    check("create_file_in keeps an existing file", _again == _n && file_manager_read_text(_n) == "keep", _again);
    var _x = file_manager_create_file_in(work, "a", "");
    check("create_file_in over a folder", _x == "" && file_manager_last_error_code() == FileManagerError.IsADirectory, _x);
    var _y = file_manager_create_file_in(work + "nope", "z.txt", "");
    check("create_file_in missing folder", _y == "" && file_manager_last_error_code() == FileManagerError.NotFound, _y);

    check("copy file", file_manager_copy(work + "data.bin", work + "copy.bin", false) == FileManagerError.Ok);
    check("copy size", file_manager_get_size(work + "copy.bin") == 1500);
    var _r = file_manager_copy(work + "data.bin", work + "copy.bin", false);
    check("copy no overwrite", _r == FileManagerError.AlreadyExists, fm_error_name(_r));
    check("copy overwrite", file_manager_copy(work + "text.txt", work + "copy.bin", true) == FileManagerError.Ok && file_manager_get_size(work + "copy.bin") == file_manager_get_size(work + "text.txt"));
    var _r2 = file_manager_copy(work + "none", work + "x", false);
    check("copy missing", _r2 == FileManagerError.NotFound, fm_error_name(_r2));
    var _r3 = file_manager_copy(work + "data.bin", work + "nope/x", false);
    check("copy into missing folder", _r3 == FileManagerError.NotFound, fm_error_name(_r3));

    file_manager_write_text(work + "a/b/c/deep.txt", "deep", false);
    file_manager_write_text(work + "a/top.txt", "top", false);
    check("copy folder", file_manager_copy(work + "a", work + "a2", false) == FileManagerError.Ok);
    check("copied tree", file_manager_read_text(work + "a2/b/c/deep.txt") == "deep" && file_manager_read_text(work + "a2/top.txt") == "top");
    var _r4 = file_manager_copy(work + "a", work + "a/inside", false);
    check("copy into itself refused", _r4 == FileManagerError.InvalidArgument, fm_error_name(_r4));

    check("move (rename)", file_manager_move(work + "copy.bin", work + "moved.bin", false) == FileManagerError.Ok);
    check("moved: source gone", !file_manager_exists(work + "copy.bin") && file_manager_exists(work + "moved.bin"));
    var _r5 = file_manager_move(work + "moved.bin", work + "data.bin", false);
    check("move no overwrite", _r5 == FileManagerError.AlreadyExists, fm_error_name(_r5));
    check("move overwrite", file_manager_move(work + "moved.bin", work + "data.bin", true) == FileManagerError.Ok && !file_manager_exists(work + "moved.bin"));
    check("move folder", file_manager_move(work + "a2", work + "a3", false) == FileManagerError.Ok && file_manager_read_text(work + "a3/b/c/deep.txt") == "deep");
    var _r6 = file_manager_move(work + "a3", work + "a3/b/x", false);
    check("move into itself refused", _r6 == FileManagerError.InvalidArgument, fm_error_name(_r6));
    var _r7 = file_manager_move(work + "none", work + "x", false);
    check("move missing", _r7 == FileManagerError.NotFound, fm_error_name(_r7));

    var _d = file_manager_delete(work + "a3", false);
    check("delete non-empty folder", _d == FileManagerError.NotEmpty, fm_error_name(_d));
    check("delete recursive", file_manager_delete(work + "a3", true) == FileManagerError.Ok && !file_manager_exists(work + "a3"));
    check("delete file", file_manager_delete(work + "rest.bin", false) == FileManagerError.Ok && !file_manager_exists(work + "rest.bin"));
    var _d2 = file_manager_delete(work + "rest.bin", false);
    check("delete missing", _d2 == FileManagerError.NotFound, fm_error_name(_d2));
    check("delete empty folder", file_manager_delete(work + "made_in", false) == FileManagerError.Ok);
    var _d3 = file_manager_delete("", true);
    check("delete empty string", _d3 == FileManagerError.InvalidArgument, fm_error_name(_d3));
});

// ---- list (async) ------------------------------------------------------------------------------------------------------
array_push(steps, function()
{
    // 300 entries: far more than the 8 KB a direct return could carry
    file_manager_create_directory(work + "many", false);
    for (var _i = 0; _i < 300; _i++) file_manager_write_text(work + "many/file_" + string(_i) + ".txt", string(_i), false);
    file_manager_create_directory(work + "many/sub", false);
    var _req = file_manager_list(work + "many", function(_r)
    {
        count_call(_r.request);
        check("list many success", _r.success && _r.error == FileManagerError.Ok, _r.message);
        check("list many count", array_length(_r.entries) == 301, array_length(_r.entries));
        var _dirs = 0, _ok = false, _found = false;
        for (var _k = 0; _k < array_length(_r.entries); _k++)
        {
            var _e = _r.entries[_k];
            if (_e.is_directory) _dirs++;
            if (_e.name == "file_123.txt") { _found = true; _ok = _e.size == 3 && _e.location == work + "many/file_123.txt"; }
        }
        check("list many folder", _dirs == 1, _dirs);
        check("list many entry", _found && _ok);
        check("list location", _r.location == work + "many" || _r.location == work + "many/", _r.location);
        done_waiting();
    });
    check("list returns a request", _req > 0, _req);
    expect_call(_req);
    wait_for("list many");
});

array_push(steps, function()
{
    var _req = file_manager_list(work + "text.txt", function(_r)
    {
        count_call(_r.request);
        check("list a file is NotADirectory", !_r.success && _r.error == FileManagerError.NotADirectory && array_length(_r.entries) == 0, _r.error);
        done_waiting();
    });
    expect_call(_req);
    wait_for("list a file");
});

array_push(steps, function()
{
    var _req = file_manager_list(work + "missing", function(_r)
    {
        count_call(_r.request);
        check("list missing is NotFound", !_r.success && _r.error == FileManagerError.NotFound, _r.error);
        done_waiting();
    });
    expect_call(_req);
    wait_for("list missing");
});

// ---- copy_async / cancel ---------------------------------------------------------------------------------------------
array_push(steps, function()
{
    var _b = buffer_create(big_size, buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u32, 0x12345678, big_size);
    check("big file written", file_manager_write(work + "big.bin", _b, 0, big_size, false) == big_size);
    buffer_delete(_b);
    var _req = file_manager_copy_async(work + "big.bin", work + "big_copy.bin", false, function(_r)
    {
        count_call(_r.request);
        check("copy_async success", _r.success && _r.error == FileManagerError.Ok, _r.message);
        check("copy_async bytes", _r.bytes == big_size, _r.bytes);
        check("copy_async size", file_manager_get_size(work + "big_copy.bin") == big_size);
        done_waiting();
    });
    check("copy_async request", _req > 0, _req);
    expect_call(_req);
    wait_for("copy_async", 60000);
});

array_push(steps, function()
{
    var _req = file_manager_copy_async(work + "big.bin", work + "big_copy.bin", false, function(_r)
    {
        count_call(_r.request);
        check("copy_async exists is AlreadyExists", !_r.success && _r.error == FileManagerError.AlreadyExists, _r.error);
        done_waiting();
    });
    expect_call(_req);
    wait_for("copy_async exists");
});

array_push(steps, function()
{
    cancel_req = file_manager_copy_async(work + "big.bin", work + "big_cancel.bin", false, function(_r)
    {
        count_call(_r.request);
        // a very fast disk may finish first: both answers are correct, but a cancelled copy leaves nothing
        if (_r.error == FileManagerError.Cancelled) check("cancelled copy leaves no file", !_r.success && !file_manager_exists(work + "big_cancel.bin"));
        else check("copy finished before the cancel", _r.success && file_manager_get_size(work + "big_cancel.bin") == big_size, _r.error);
        log("info: cancel result " + fm_error_name(_r.error));
        done_waiting();
    });
    expect_call(cancel_req);
    var _c = file_manager_cancel(cancel_req);
    check("cancel answers", _c == FileManagerError.Ok || _c == FileManagerError.InvalidRequest, fm_error_name(_c));
    var _u = file_manager_cancel(987654321);
    check("cancel unknown request", _u == FileManagerError.InvalidRequest, fm_error_name(_u));
    wait_for("copy_async cancel", 60000);
});

// ---- kept access -----------------------------------------------------------------------------------------------------
array_push(steps, function()
{
    var _n = file_manager_persisted_count();
    check("persisted count >= 0", _n >= 0, _n);
    log("info: persisted " + string(_n));
    var _g = file_manager_persisted_get(_n + 5);
    check("persisted_get bad index", _g == "" && file_manager_last_error_code() == FileManagerError.InvalidArgument, file_manager_last_error_code());
    var _rel = file_manager_persisted_release(work + "never");
    check("persisted_release unknown", _rel == FileManagerError.NotFound, fm_error_name(_rel));
});

// ---- dialogs that fail before opening (no human needed) ---------------------------------------------------------------
array_push(steps, function()
{
    check("no dialog open", !file_dialog_is_open());
    var _kinds = ["Open", "OpenMultiple", "Save", "Folder", "SaveBuffer", "Export"];
    var _s = "";
    for (var _k = 0; _k <= FileDialogKind.Export; _k++) _s += _kinds[_k] + "=" + string(file_dialog_is_supported(_k)) + " ";
    log("info: dialogs " + _s);
    check("kind 99 unsupported", !file_dialog_is_supported(99));

    expected_reject = {};
    var _cb = function(_r)
    {
        count_call(_r.request);
        var _want = expected_reject[$ string(_r.kind)] ?? -999;
        check("rejected dialog kind " + string(_r.kind) + " calls back " + fm_error_name(_want),
              !_r.success && !_r.cancelled && _r.error == _want && array_length(_r.locations) == 0 && _r.location == "", _r.error);
        pending_rejects--;
        if (pending_rejects <= 0) done_waiting();
    };
    // these callbacks may come during the call or a frame later: count them before calling
    pending_rejects = 2 + !file_dialog_is_supported(FileDialogKind.Save) + !file_dialog_is_supported(FileDialogKind.Folder);
    expected_reject[$ string(FileDialogKind.Export)] = FileManagerError.NotFound;
    var _e = file_dialog_export_file(work + "does_not_exist.txt", undefined, _cb);
    check("export missing returns NotFound", _e == FileManagerError.NotFound, _e);
    var _b = buffer_create(4, buffer_fixed, 1);
    expected_reject[$ string(FileDialogKind.SaveBuffer)] = FileManagerError.InvalidArgument;
    var _s2 = file_dialog_save_buffer(_b, 2, 10, undefined, _cb);
    buffer_delete(_b);
    check("save_buffer bad range returns InvalidArgument", _s2 == FileManagerError.InvalidArgument, _s2);
    // the kinds this platform lacks answer Unsupported through the callback
    if (!file_dialog_is_supported(FileDialogKind.Save))
    {
        expected_reject[$ string(FileDialogKind.Save)] = FileManagerError.Unsupported;
        check("save_file unsupported returns Unsupported", file_dialog_save_file(undefined, _cb) == FileManagerError.Unsupported);
    }
    if (!file_dialog_is_supported(FileDialogKind.Folder))
    {
        expected_reject[$ string(FileDialogKind.Folder)] = FileManagerError.Unsupported;
        check("pick_folder unsupported returns Unsupported", file_dialog_pick_folder(undefined, _cb) == FileManagerError.Unsupported);
    }
    if (pending_rejects > 0) wait_for("rejected dialogs");
});

// ---- dialog checks: a helper presses the keys (tools/windows/fm_dialog_helper.ps1) -----------------------------------
if (global.fm_dialog_test)
{
    array_push(steps, function()
    {
        dlg_bytes = buffer_create(777, buffer_fixed, 1);
        fm_test_fill(dlg_bytes, 3);
        fm_test_dialog_command("ENTER");
        var _o = new FileDialogOptions();
        _o.title = "GMFM test save buffer";
        _o.default_path = work;
        _o.default_name = "dlg_saved.bin";
        _o.filters = "Binary|*.bin";
        var _req = file_dialog_save_buffer(dlg_bytes, 0, 777, _o, function(_r)
        {
            count_call(_r.request);
            check("dialog save_buffer success", _r.success && _r.kind == FileDialogKind.SaveBuffer, fm_dialog_result_text(_r));
            check("dialog save_buffer location", string_ends_with(_r.location, "dlg_saved.bin") && array_length(_r.names) == 1 && _r.names[0] == "dlg_saved.bin", _r.location);
            var _b = buffer_create(777, buffer_fixed, 1);
            var _n = file_manager_read(work + "dlg_saved.bin", _b, 0, 0, -1);
            check("dialog save_buffer bytes", _n == 777 && fm_test_same(dlg_bytes, 0, _b, 0, 777), _n);
            buffer_delete(_b);
            done_waiting();
        });
        check("dialog save_buffer request", _req > 0, _req);
        expect_call(_req);
        check("dialog is open", file_dialog_is_open());
        var _busy = file_dialog_open_file(undefined, function(_r)
        {
            count_call(_r.request);
            check("second dialog callback Busy", !_r.success && _r.error == FileManagerError.Busy, _r.error);
        });
        check("second dialog returns Busy", _busy == FileManagerError.Busy, _busy);
        wait_for("dialog save_buffer", 90000);
    });

    array_push(steps, function()
    {
        buffer_delete(dlg_bytes);
        fm_test_dialog_command("TYPE dlg_saved.bin");
        var _o = new FileDialogOptions();
        _o.title = "GMFM test open";
        _o.default_path = work;
        var _req = file_dialog_open_file(_o, function(_r)
        {
            count_call(_r.request);
            check("dialog open success", _r.success && array_length(_r.locations) == 1, fm_dialog_result_text(_r));
            check("dialog open location", _r.location == work + "dlg_saved.bin", _r.location);
            done_waiting();
        });
        expect_call(_req);
        wait_for("dialog open", 90000);
    });

    array_push(steps, function()
    {
        fm_test_dialog_command("ESC");
        var _o = new FileDialogOptions();
        _o.title = "GMFM test cancel";
        _o.default_path = work;
        var _req = file_dialog_open_file(_o, function(_r)
        {
            count_call(_r.request);
            check("dialog cancel", !_r.success && _r.cancelled && _r.error == FileManagerError.Cancelled, fm_dialog_result_text(_r));
            done_waiting();
        });
        expect_call(_req);
        wait_for("dialog cancel", 90000);
    });

    array_push(steps, function()
    {
        fm_test_dialog_command("ENTER");
        var _o = new FileDialogOptions();
        _o.title = "GMFM test export";
        _o.default_path = work;
        _o.default_name = "exported.txt";
        var _req = file_dialog_export_file(work + "text.txt", _o, function(_r)
        {
            count_call(_r.request);
            check("dialog export success", _r.success, fm_dialog_result_text(_r));
            check("dialog export copy", file_manager_read_text(work + "exported.txt") == file_manager_read_text(work + "text.txt"));
            done_waiting();
        });
        expect_call(_req);
        wait_for("dialog export", 90000);
    });

    array_push(steps, function()
    {
        fm_test_dialog_command("ENTER");
        var _o = new FileDialogOptions();
        _o.title = "GMFM test folder";
        _o.default_path = work + "many";
        var _req = file_dialog_pick_folder(_o, function(_r)
        {
            count_call(_r.request);
            log("info: pick_folder gave " + fm_dialog_result_text(_r));
            check("dialog folder success", _r.success && file_manager_is_directory(_r.location), fm_dialog_result_text(_r));
            done_waiting();
        });
        expect_call(_req);
        wait_for("dialog folder", 90000);
    });
}

// ---- clean up ----------------------------------------------------------------------------------------------------------
array_push(steps, function()
{
    check("clean up", file_manager_delete(work, true) == FileManagerError.Ok);
    check("clean up gone", !file_manager_exists(work));
});
