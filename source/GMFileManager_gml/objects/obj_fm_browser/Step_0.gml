/// Scrolling with the wheel
if (mouse_wheel_down()) scroll = min(scroll + 3, max(0, array_length(entries) - 20));
if (mouse_wheel_up()) scroll = max(0, scroll - 3);
if (keyboard_check_pressed(vk_backspace)) go_up();
