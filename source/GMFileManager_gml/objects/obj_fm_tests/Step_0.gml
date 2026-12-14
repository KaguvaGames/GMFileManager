/// Runs one step per frame; async steps wait for their callback (or time out)
if (!started)
{
    if (!global.fm_autotest && !keyboard_check_pressed(vk_enter) && !mouse_check_button_pressed(mb_left)) exit;
    started = true;
    log("start " + date_datetime_string(date_current_datetime()));
}
if (finished) exit;

if (waiting)
{
    if (current_time > wait_until)
    {
        check(wait_name + " (callback)", false, "timed out");
        waiting = false;
    }
    exit;
}

if (step_i < array_length(steps))
{
    var _s = steps[step_i];
    step_i++;
    _s();
    exit;
}

// every request called back exactly once (wait a few frames for duplicates)
grace++;
if (grace < 30) exit;
var _keys = variable_struct_get_names(calls);
var _bad = "";
for (var _i = 0; _i < array_length(_keys); _i++) if (calls[$ _keys[_i]] != 1) _bad += _keys[_i] + "x" + string(calls[$ _keys[_i]]) + " ";
check("every callback exactly once (" + string(array_length(_keys)) + " requests)", _bad == "", _bad);

finished = true;
log("RESULT pass=" + string(passes) + " fail=" + string(fails));
var _f = file_text_open_write("gmfm_autotest_log.txt");
for (var _i = 0; _i < array_length(lines); _i++) { file_text_write_string(_f, lines[_i]); file_text_writeln(_f); }
file_text_close(_f);
if (global.fm_autotest) game_end();
