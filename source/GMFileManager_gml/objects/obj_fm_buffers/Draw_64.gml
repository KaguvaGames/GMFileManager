/// Import / export page
if (fm_ui_header("Import / export buffers", "Bytes in and out of GameMaker buffers, wherever the user chooses")) { room_goto(rm_fm_menu); exit; }

var _can_open = file_dialog_is_supported(FileDialogKind.Open) ?? false;
var _can_save = file_dialog_is_supported(FileDialogKind.SaveBuffer) ?? false;
if (fm_ui_button(40, 90, 320, 48, "Import a file / image...", _can_open))
{
    var _o = new FileDialogOptions();
    _o.filters = "Images|*.png;*.jpg;*.jpeg;*.gif|All files|*.*";
    file_dialog_open_file(_o, method(id, on_import));
}
if (fm_ui_button(40, 150, 320, 48, "Export a screenshot (PNG)...", _can_save))
{
    // surface -> PNG file in the sandbox -> export it
    var _png = "gmfm_screenshot.png";
    surface_save(application_surface, _png);
    // GameMaker wrote it in the save area: find it through the extension (game_save_id is a full path)
    var _o = new FileDialogOptions();
    _o.default_name = "screenshot.png";
    _o.filters = "PNG images|*.png";
    file_dialog_export_file(game_save_id + _png, _o, method(id, on_export));
}
if (fm_ui_button(40, 210, 320, 48, "Export a text buffer...", _can_save))
{
    var _csv = "name,score\nAda,1200\nLinus,980\n";
    var _b = buffer_create(string_byte_length(_csv), buffer_fixed, 1);
    buffer_write(_b, buffer_text, _csv);
    var _o = new FileDialogOptions();
    _o.default_name = "scores.csv";
    _o.filters = "CSV files|*.csv";
    file_dialog_save_buffer(_b, 0, buffer_get_size(_b), _o, method(id, on_export));
    buffer_delete(_b);
}

fm_ui_panel(400, 90, 930, 640);
draw_set_colour(info_ok ? FM_UI_TEXT : FM_UI_BAD);
draw_text_ext(416, 104, info_text, 20, 900);
if (hex != "") fm_ui_text(416, 160, "first bytes: " + hex, FM_UI_DIM);
if (sprite_exists(spr))
{
    var _s = min(1, 520 / max(1, sprite_get_width(spr)), 520 / max(1, sprite_get_height(spr)));
    draw_sprite_ext(spr, 0, 416, 196, _s, _s, 0, c_white, 1);
}
