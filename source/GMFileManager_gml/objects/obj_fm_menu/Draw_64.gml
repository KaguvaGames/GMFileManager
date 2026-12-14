/// Main menu
draw_set_colour(FM_UI_BG);
draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
fm_ui_text(60, 50, "GMFileManager demo", FM_UI_ACCENT);
fm_ui_text(60, 76, version, FM_UI_DIM);

var _x = 60, _y = 130, _w = 360, _h = 60, _gap = 80;
if (fm_ui_button(_x, _y, _w, _h, "File browser")) room_goto(rm_fm_browser);
fm_ui_text(_x + _w + 30, _y + 10, "Known folders, lists, info, new / copy / move / delete, async copy", FM_UI_DIM);
_y += _gap;
if (fm_ui_button(_x, _y, _w, _h, "Dialogs")) room_goto(rm_fm_dialogs);
fm_ui_text(_x + _w + 30, _y + 10, "Open file(s), save, pick folder, save a buffer, export a file", FM_UI_DIM);
_y += _gap;
if (fm_ui_button(_x, _y, _w, _h, "Import / export buffers")) room_goto(rm_fm_buffers);
fm_ui_text(_x + _w + 30, _y + 10, "Load a picked image into a sprite, export a screenshot / a text buffer", FM_UI_DIM);
_y += _gap;
if (fm_ui_button(_x, _y, _w, _h, "Autotest")) room_goto(rm_fm_tests);
fm_ui_text(_x + _w + 30, _y + 10, "Runs every non-interactive check and shows the results", FM_UI_DIM);
_y += _gap;

fm_ui_text(60, 700, "Dialogs need a person: see the README's \"What a human must check\" list.", FM_UI_DIM);
