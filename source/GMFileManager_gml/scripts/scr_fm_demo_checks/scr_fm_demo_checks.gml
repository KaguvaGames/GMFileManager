// GMFileManager demo: helpers for the autotest (obj_fm_tests).

// true = the demo starts the autotest by itself. Phones have no environment variables or command line, so
// tools/windows/fm_android.ps1 -Autotest sets it to true in its copy of the project. Keep it false here.
#macro FM_FORCE_AUTOTEST false

/// @desc Fills a buffer with a pattern that depends on the position (so shifted reads show up)
function fm_test_fill(_buf, _seed)
{
    var _n = buffer_get_size(_buf);
    for (var _i = 0; _i < _n; _i++) buffer_poke(_buf, _i, buffer_u8, (_i * 31 + _seed) & 255);
}

/// @desc true when _count bytes of two buffers are the same
function fm_test_same(_a, _ao, _b, _bo, _count)
{
    for (var _i = 0; _i < _count; _i++)
    {
        if (buffer_peek(_a, _ao + _i, buffer_u8) != buffer_peek(_b, _bo + _i, buffer_u8)) return false;
    }
    return true;
}

/// @desc Tells the Windows dialog helper (tools/windows/fm_dialog_helper.ps1) what to do with the next dialog:
/// "ENTER", "ESC" or "TYPE <text>" (types, then presses Enter). The file sits in the Temp folder.
function fm_test_dialog_command(_cmd)
{
    var _path = (file_manager_get_known_folder(FileManagerFolder.Temp) ?? "") + "gmfm_dialog_cmd.txt";
    file_manager_write_text(_path, _cmd, false);
}
