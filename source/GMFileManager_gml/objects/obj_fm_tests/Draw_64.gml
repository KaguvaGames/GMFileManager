/// Autotest page
if (fm_ui_header("Autotest", started ? "" : "Click or press Enter to run every non-interactive check")) { room_goto(rm_fm_menu); exit; }
fm_ui_text(24, 64, "pass " + string(passes) + "   fail " + string(fails) + (finished ? "   done" : (waiting ? "   waiting: " + wait_name : "")), fails == 0 ? FM_UI_OK : FM_UI_BAD);
var _n = array_length(lines);
var _first = max(0, _n - 28);
for (var _i = _first; _i < _n; _i++)
{
    var _l = lines[_i];
    fm_ui_text_fit(24, 92 + (_i - _first) * 22, _l, display_get_gui_width() - 48, string_pos("FAIL", _l) == 1 ? FM_UI_BAD : (string_pos("PASS", _l) == 1 ? FM_UI_TEXT : FM_UI_DIM));
}
