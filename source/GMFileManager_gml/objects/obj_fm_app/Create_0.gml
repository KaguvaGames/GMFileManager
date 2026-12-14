/// GMFileManager demo: app controller (persistent, created once in rm_fm_menu)
/// Autotest: environment variable GMFM_AUTOTEST=1 (Windows) or the command-line flag -autotest (macOS: `open`
/// passes no environment). -dialogtest / GMFM_DIALOG_TEST=1 also runs the Windows dialog checks, which need a
/// helper that presses keys in the dialogs (tools/windows/fm_dialog_helper.ps1).
global.fm_autotest = FM_FORCE_AUTOTEST || environment_get_variable("GMFM_AUTOTEST") == "1";
global.fm_dialog_test = environment_get_variable("GMFM_DIALOG_TEST") == "1";
for (var _i = 1; _i < parameter_count(); _i++)
{
    var _p = parameter_string(_i);
    if (_p == "-autotest") global.fm_autotest = true;
    if (_p == "-dialogtest") global.fm_dialog_test = true;
}

// Log GML errors instead of a dialog that would hang an autotest
exception_unhandled_handler(function(_e)
{
    // a GML error is a struct with longMessage; in a browser a JavaScript error can arrive as it is
    var _text = is_struct(_e) && variable_struct_exists(_e, "longMessage") ? string(_e.longMessage) + "\n" + string(_e.stacktrace) : string(_e);
    var _f = file_text_open_append("gmfm_autotest_crash.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
    show_debug_message("GMFM CRASH: " + _text);
    return 0;
});

display_set_gui_size(1366, 768);
show_debug_message("GMFileManager demo: " + string(file_manager_get_version()) + (global.fm_autotest ? " (autotest)" : ""));
if (global.fm_autotest) room_goto(rm_fm_tests);
