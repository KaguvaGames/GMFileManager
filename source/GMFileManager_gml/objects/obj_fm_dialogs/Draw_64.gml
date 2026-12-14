/// Dialogs page
if (fm_ui_header("Dialogs", "Desktop: system dialogs. Android: Storage Access Framework. iOS: document picker. Browser: file picker / download.")) { room_goto(rm_fm_menu); exit; }

var _cb = method(id, on_result);
var _x = 40, _y = 90, _w = 300, _h = 48, _gap = 62;
var _open = file_dialog_is_open() ?? false;
for (var _i = 0; _i < array_length(kinds); _i++)
{
    var _yy = _y + _i * _gap;
    if (fm_ui_button(_x, _yy, _w, _h, kinds[_i][0], supported[_i]))
    {
        var _o = new FileDialogOptions();
        _o.title = kinds[_i][0];
        switch (kinds[_i][1])
        {
            case FileDialogKind.Open:
                _o.filters = filters;
                show_request(file_dialog_open_file(_o, _cb));
                break;
            case FileDialogKind.OpenMultiple:
                _o.filters = filters;
                _o.multiple = true;
                show_request(file_dialog_open_file(_o, _cb));
                break;
            case FileDialogKind.Save:
                _o.filters = "Text files|*.txt";
                _o.default_name = "gmfilemanager_save.txt";
                show_request(file_dialog_save_file(_o, _cb));
                break;
            case FileDialogKind.Folder:
                show_request(file_dialog_pick_folder(_o, _cb));
                break;
            case FileDialogKind.SaveBuffer:
            {
                var _text = "Hello from GMFileManager!\nSaved from a GameMaker buffer at " + date_datetime_string(date_current_datetime()) + "\n";
                var _b = buffer_create(string_byte_length(_text), buffer_fixed, 1);
                buffer_write(_b, buffer_text, _text);
                _o.filters = "Text files|*.txt";
                _o.default_name = "gmfilemanager_buffer.txt";
                show_request(file_dialog_save_buffer(_b, 0, buffer_get_size(_b), _o, _cb));
                buffer_delete(_b);  // the bytes were copied by the call
                break;
            }
            case FileDialogKind.Export:
            {
                var _tmp = (file_manager_get_known_folder(FileManagerFolder.Temp) ?? "") + "gmfilemanager_export.txt";
                file_manager_write_text(_tmp, "A file exported by the GMFileManager demo\n", false);
                _o.default_name = "gmfilemanager_export.txt";
                show_request(file_dialog_export_file(_tmp, _o, _cb));
                break;
            }
        }
    }
    fm_ui_text(_x + _w + 16, _yy + 14, supported[_i] ? "supported" : "not on this platform (the callback says Unsupported)", supported[_i] ? FM_UI_DIM : FM_UI_BAD);
}

// A second dialog while one is open: Busy
var _by = _y + array_length(kinds) * _gap + 10;
if (fm_ui_button(_x, _by, _w, _h, "Two dialogs at once (Busy)", supported[0]))
{
    // The first opens; the second is refused with Busy at once, and its callback says Busy on the next frame
    show_request(file_dialog_open_file(undefined, _cb));
    var _second = file_dialog_open_file(undefined, _cb);
    result_text = "second call returned " + fm_error_name(_second);
}

fm_ui_panel(720, 90, 610, 520);
fm_ui_text(736, 100, "Last result" + (_open ? "  (a dialog is open)" : ""), FM_UI_ACCENT);
draw_set_colour(result_ok ? FM_UI_OK : FM_UI_TEXT);
draw_text_ext(736, 130, result_text, 20, 580);
