/// File browser page
if (fm_ui_header("File browser", "Known folders on the left; double-click a folder to open it")) { room_goto(rm_fm_menu); exit; }

// ---- left: known folders, kept locations, pick a folder --------------------------------------------------------------
fm_ui_panel(16, 64, 220, 688);
var _y = 76;
for (var _i = 0; _i < array_length(folders); _i++)
{
    if (fm_ui_button(26, _y, 200, 32, folders[_i][0], folder_paths[_i] != "")) { history = []; open_folder(folder_paths[_i], false); }
    _y += 38;
}
_y += 6;
var _pick_ok = file_dialog_is_supported(FileDialogKind.Folder) ?? false;
if (fm_ui_button(26, _y, 200, 32, "Pick a folder...", _pick_ok && !(file_dialog_is_open() ?? false)))
{
    file_dialog_pick_folder(new FileDialogOptions(), method(id, on_pick_folder));
}
_y += 44;
var _kept = file_manager_persisted_count() ?? 0;
fm_ui_text(26, _y, "Kept access (" + string(_kept) + "):", FM_UI_DIM);
_y += 22;
for (var _i = 0; _i < min(_kept, 5); _i++)
{
    var _k = file_manager_persisted_get(_i);
    if (fm_ui_button(26, _y, 200, 28, string_copy(_k, max(1, string_length(_k) - 22), 23))) open_folder(_k, true);
    _y += 32;
}

// ---- toolbar -----------------------------------------------------------------------------------------------------
var _tx = 252;
if (fm_ui_button(_tx, 64, 70, 32, "Up")) go_up();
if (fm_ui_button(_tx + 76, 64, 90, 32, "Refresh", loc != "")) refresh();
if (fm_ui_button(_tx + 172, 64, 120, 32, "New folder", loc != ""))
{
    var _r = file_manager_create_directory_in(loc, fresh_name("New folder", ""));
    if (_r == "") set_status("New folder: " + fm_error_name(file_manager_last_error_code()) + " " + file_manager_last_error(), false);
    refresh();
}
if (fm_ui_button(_tx + 298, 64, 120, 32, "New text file", loc != ""))
{
    var _f = file_manager_create_file_in(loc, fresh_name("note", ".txt"), "text/plain");
    if (_f == "") set_status("New file: " + fm_error_name(file_manager_last_error_code()) + " " + file_manager_last_error(), false);
    else file_manager_write_text(_f, "Written by GMFileManager on " + date_datetime_string(date_current_datetime()) + "\n", false);
    refresh();
}
var _has_sel = sel >= 0 && sel < array_length(entries);
if (fm_ui_button(_tx + 424, 64, 110, 32, "Duplicate", _has_sel))
{
    var _e = entries[sel];
    var _dot = string_last_pos(".", _e.name);
    var _base = (_dot > 1 && !_e.is_directory) ? string_copy(_e.name, 1, _dot - 1) : _e.name;
    var _ext = (_dot > 1 && !_e.is_directory) ? string_delete(_e.name, 1, _dot - 1) : "";
    var _nn = fresh_name(_base + " copy", _ext);
    // create the target first: that works for paths and for Android content:// folders alike
    var _dst = _e.is_directory ? file_manager_create_directory_in(loc, _nn) : file_manager_create_file_in(loc, _nn, _e.mime);
    if (_dst == "") set_status("Duplicate: " + file_manager_last_error(), false);
    else file_manager_copy_async(_e.location, _dst, true, method(id, on_copy));
}
if (fm_ui_button(_tx + 540, 64, 90, 32, "Delete", _has_sel))
{
    var _rd = file_manager_delete(entries[sel].location, true);
    set_status(_rd == FileManagerError.Ok ? "Deleted " + entries[sel].name : "Delete: " + fm_error_name(_rd) + " " + file_manager_last_error(), _rd == FileManagerError.Ok);
    refresh();
}
if (fm_ui_button(_tx + 636, 64, 150, 32, "Export file...", _has_sel && !entries[sel].is_directory && (file_dialog_is_supported(FileDialogKind.Export) ?? false)))
{
    var _me = id;
    file_dialog_export_file(entries[sel].location, new FileDialogOptions(), method(_me, function(_r) { set_status("Export: " + fm_dialog_result_text(_r), _r.success); }));
}

// ---- the list ----------------------------------------------------------------------------------------------------
fm_ui_panel(252, 104, 760, 610);
fm_ui_text_fit(264, 112, loc == "" ? "(no folder)" : loc, 730, FM_UI_ACCENT);
if (loading) fm_ui_text(264, 136, "Loading...", FM_UI_DIM);
var _row_h = 26, _list_y = 140, _rows = 21;
var _mx = fm_ui_mx(), _my = fm_ui_my();
for (var _r = 0; _r < _rows; _r++)
{
    var _i = scroll + _r;
    if (_i >= array_length(entries)) break;
    var _e = entries[_i];
    var _ry = _list_y + _r * _row_h;
    var _hover = point_in_rectangle(_mx, _my, 256, _ry, 1008, _ry + _row_h - 2);
    if (_i == sel || _hover)
    {
        draw_set_colour(_i == sel ? FM_UI_HOVER : FM_UI_BUTTON);
        draw_rectangle(256, _ry, 1008, _ry + _row_h - 2, false);
    }
    fm_ui_text_fit(266, _ry + 4, (_e.is_directory ? "[DIR] " : "") + _e.name, 470, _e.is_hidden ? FM_UI_DIM : FM_UI_TEXT);
    if (!_e.is_directory) fm_ui_text(750, _ry + 4, fm_ui_size(_e.size), FM_UI_DIM);
    fm_ui_text(860, _ry + 4, fm_ui_date(_e.modified), FM_UI_DIM);
    if (_hover && mouse_check_button_pressed(mb_left))
    {
        if (_i == last_click_index && current_time - last_click_time < 400 && _e.is_directory)
        {
            open_folder(_e.location, true);
            break;
        }
        sel = _i;
        last_click_index = _i;
        last_click_time = current_time;
    }
}
if (array_length(entries) > _rows) fm_ui_text(264, 690, string(scroll + 1) + "-" + string(min(scroll + _rows, array_length(entries))) + " of " + string(array_length(entries)) + " (wheel scrolls)", FM_UI_DIM);

// ---- the selected entry's info -----------------------------------------------------------------------------------
fm_ui_panel(1022, 104, 328, 610);
if (_has_sel)
{
    if (info_for != entries[sel].location)  // cached: on Android a content:// query is not free
    {
        info_for = entries[sel].location;
        info = file_manager_get_info(info_for);
        info_text = (!info.is_directory && info.size > 0 && info.size <= 4096) ? file_manager_read_text(info_for) : "";
    }
    var _inf = info;
    var _iy = 116;
    var _lines = [
        ["name", _inf.name], ["type", _inf.is_directory ? "folder" : (_inf.type == FileManagerType.File ? "file" : "other")],
        ["size", fm_ui_size(_inf.size)], ["modified", fm_ui_date(_inf.modified)], ["hidden", string(_inf.is_hidden)],
        ["read-only", string(_inf.is_readonly)], ["symlink", string(_inf.is_symlink)], ["mime", _inf.mime], ["error", fm_error_name(_inf.error)]
    ];
    for (var _l = 0; _l < array_length(_lines); _l++)
    {
        fm_ui_text(1034, _iy, _lines[_l][0], FM_UI_DIM);
        fm_ui_text_fit(1124, _iy, _lines[_l][1], 216);
        _iy += 24;
    }
    fm_ui_text(1034, _iy + 6, "location", FM_UI_DIM);
    fm_ui_text_fit(1034, _iy + 28, _inf.location, 306);
    if (info_text != "")
    {
        fm_ui_text(1034, _iy + 60, "first lines:", FM_UI_DIM);
        draw_set_colour(FM_UI_TEXT);
        draw_text_ext(1034, _iy + 82, string_copy(info_text, 1, 400), 18, 300);
    }
}
else fm_ui_text(1034, 116, "Select an entry", FM_UI_DIM);

fm_ui_text(24, 728, status, status_ok ? FM_UI_OK : FM_UI_BAD);
