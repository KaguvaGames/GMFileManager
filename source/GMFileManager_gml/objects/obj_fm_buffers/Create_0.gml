/// GMFileManager demo: import a picked file into a buffer (and a sprite), export buffers.
spr = -1;           // a sprite made from a picked image
info_text = "Import an image (png / jpg / gif) or any file; export a screenshot or a text buffer.";
info_ok = true;
hex = "";           // the first bytes of the imported file
want_shot = false;  // take a screenshot on the next Draw GUI end

on_import = function(_r)
{
    if (!_r.success) { info_text = "Import: " + fm_dialog_result_text(_r); info_ok = _r.cancelled; return; }
    var _buf = fm_load_buffer(_r.location);
    if (_buf < 0) { info_text = "Read failed: " + file_manager_last_error(); info_ok = false; return; }
    var _n = buffer_get_size(_buf);
    hex = "";
    for (var _i = 0; _i < min(_n, 32); _i++)
    {
        var _b = buffer_peek(_buf, _i, buffer_u8);
        hex += string_char_at("0123456789ABCDEF", (_b >> 4) + 1) + string_char_at("0123456789ABCDEF", (_b & 15) + 1) + " ";
    }
    info_text = "Imported " + _r.names[0] + ": " + fm_ui_size(_n);
    info_ok = true;
    // An image? Save the bytes in the sandbox and let GameMaker decode them.
    var _lower = string_lower(_r.names[0]);
    if (string_ends_with(_lower, ".png") || string_ends_with(_lower, ".jpg") || string_ends_with(_lower, ".jpeg") || string_ends_with(_lower, ".gif"))
    {
        var _ext = string_copy(_lower, string_last_pos(".", _lower), 5);
        var _local = "gmfm_import" + _ext;
        buffer_save(_buf, _local);
        if (sprite_exists(spr)) sprite_delete(spr);
        spr = sprite_add(_local, 1, false, false, 0, 0);
        info_text += sprite_exists(spr) ? "  -> sprite " + string(sprite_get_width(spr)) + "x" + string(sprite_get_height(spr)) : "  (not an image GameMaker can read)";
    }
    buffer_delete(_buf);
};

on_export = function(_r)
{
    info_text = "Export: " + fm_dialog_result_text(_r);
    info_ok = _r.success || _r.cancelled;
};
