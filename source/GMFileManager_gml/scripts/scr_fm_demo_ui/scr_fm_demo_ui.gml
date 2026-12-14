// GMFileManager demo: a tiny immediate-mode UI (buttons, panels, text) shared by every page.

#macro FM_UI_BG        make_colour_rgb(24, 27, 33)
#macro FM_UI_PANEL     make_colour_rgb(36, 40, 49)
#macro FM_UI_BUTTON    make_colour_rgb(52, 58, 72)
#macro FM_UI_HOVER     make_colour_rgb(72, 96, 140)
#macro FM_UI_DISABLED  make_colour_rgb(44, 46, 52)
#macro FM_UI_TEXT      make_colour_rgb(226, 230, 238)
#macro FM_UI_DIM       make_colour_rgb(140, 148, 162)
#macro FM_UI_OK        make_colour_rgb(110, 210, 140)
#macro FM_UI_BAD       make_colour_rgb(240, 110, 100)
#macro FM_UI_ACCENT    make_colour_rgb(250, 200, 90)

/// @desc The mouse position in GUI space
function fm_ui_mx() { return device_mouse_x_to_gui(0); }
function fm_ui_my() { return device_mouse_y_to_gui(0); }

/// @desc Draws a button and returns true on the frame it is clicked (call from Draw GUI)
function fm_ui_button(_x, _y, _w, _h, _label, _enabled = true)
{
    var _mx = fm_ui_mx(), _my = fm_ui_my();
    var _hover = _enabled && point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_enabled ? (_hover ? FM_UI_HOVER : FM_UI_BUTTON) : FM_UI_DISABLED);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    draw_set_colour(_enabled ? FM_UI_TEXT : FM_UI_DIM);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_x + _w / 2, _y + _h / 2, _label);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    return _hover && mouse_check_button_pressed(mb_left);
}

/// @desc A filled panel
function fm_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(FM_UI_PANEL);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 10, 10, false);
}

/// @desc Text in a colour (top-left aligned)
function fm_ui_text(_x, _y, _text, _colour = FM_UI_TEXT)
{
    draw_set_colour(_colour);
    draw_text(_x, _y, _text);
}

/// @desc Text cut to a width, keeping the end (the useful part of a path)
function fm_ui_text_fit(_x, _y, _text, _width, _colour = FM_UI_TEXT)
{
    var _t = string(_text);
    if (string_width(_t) > _width)
    {
        var _len = string_length(_t);
        var _n = _len;
        var _guard = 0;
        while (_n > 1 && string_width("..." + string_copy(_t, _len - _n + 1, _n)) > _width && _guard < 4096)
        {
            _n--;
            _guard++;
        }
        _t = "..." + string_copy(_t, _len - _n + 1, _n);
    }
    fm_ui_text(_x, _y, _t, _colour);
}

/// @desc Clears the screen and draws a page header with a Back button; returns true when Back is clicked
function fm_ui_header(_title, _subtitle = "")
{
    draw_set_colour(FM_UI_BG);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    fm_ui_text(24, 16, _title, FM_UI_ACCENT);
    if (_subtitle != "") fm_ui_text(24, 38, _subtitle, FM_UI_DIM);
    return fm_ui_button(display_get_gui_width() - 124, 14, 100, 36, "Back");
}

/// @desc "1.5 MB" for a byte count
function fm_ui_size(_bytes)
{
    if (_bytes < 0) return "-";
    if (_bytes < 1024) return string(_bytes) + " B";
    if (_bytes < 1024 * 1024) return string_format(_bytes / 1024, 1, 1) + " KB";
    if (_bytes < 1024 * 1024 * 1024) return string_format(_bytes / (1024 * 1024), 1, 1) + " MB";
    return string_format(_bytes / (1024 * 1024 * 1024), 1, 2) + " GB";
}

/// @desc Two digits
function fm_ui_2(_n) { return (_n < 10 ? "0" : "") + string(_n); }

/// @desc "2026-12-09 17:05" (UTC) for Unix seconds
function fm_ui_date(_unix)
{
    if (_unix <= 0) return "";
    var _tz = date_get_timezone();
    date_set_timezone(timezone_utc);
    var _d = date_inc_second(date_create_datetime(1970, 1, 1, 0, 0, 0), _unix);
    var _s = string(date_get_year(_d)) + "-" + fm_ui_2(date_get_month(_d)) + "-" + fm_ui_2(date_get_day(_d)) + " " +
             fm_ui_2(date_get_hour(_d)) + ":" + fm_ui_2(date_get_minute(_d));
    date_set_timezone(_tz);
    return _s;
}

/// @desc The name of a FileManagerError value
function fm_error_name(_e)
{
    switch (_e)
    {
        case FileManagerError.Ok: return "Ok";
        case FileManagerError.NotFound: return "NotFound";
        case FileManagerError.AlreadyExists: return "AlreadyExists";
        case FileManagerError.PermissionDenied: return "PermissionDenied";
        case FileManagerError.NotADirectory: return "NotADirectory";
        case FileManagerError.IsADirectory: return "IsADirectory";
        case FileManagerError.NotEmpty: return "NotEmpty";
        case FileManagerError.InvalidArgument: return "InvalidArgument";
        case FileManagerError.IoError: return "IoError";
        case FileManagerError.Unsupported: return "Unsupported";
        case FileManagerError.Cancelled: return "Cancelled";
        case FileManagerError.Busy: return "Busy";
        case FileManagerError.NoSpace: return "NoSpace";
        case FileManagerError.BufferTooSmall: return "BufferTooSmall";
        case FileManagerError.NoActivity: return "NoActivity";
        case FileManagerError.InvalidRequest: return "InvalidRequest";
    }
    return "Error " + string(_e);
}

/// @desc Reads a whole file into a new buffer, or returns -1 (file_manager_last_error() says why).
/// The extension writes through the buffer's memory, so the used size is set here by hand: buffer_copy,
/// buffer_save and the sprite / audio functions look at it.
function fm_load_buffer(_location)
{
    var _size = file_manager_get_size(_location);
    if (_size < 0) return -1;
    var _buf = buffer_create(max(1, _size), buffer_fixed, 1);
    var _n = file_manager_read(_location, _buf, 0, 0, -1);
    if (_n < 0)
    {
        buffer_delete(_buf);
        return -1;
    }
    buffer_set_used_size(_buf, _n);
    return _buf;
}

/// @desc A short text for a FileDialogResult
function fm_dialog_result_text(_r)
{
    if (_r.success)
    {
        var _s = "OK: " + string(array_length(_r.locations)) + " item(s)";
        for (var _i = 0; _i < min(array_length(_r.locations), 6); _i++) _s += "\n  " + _r.names[_i] + "  <" + _r.locations[_i] + ">";
        return _s;
    }
    return (_r.cancelled ? "Cancelled" : fm_error_name(_r.error)) + (_r.message != "" ? ": " + _r.message : "");
}
