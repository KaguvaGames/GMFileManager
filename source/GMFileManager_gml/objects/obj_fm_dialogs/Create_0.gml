/// GMFileManager demo: every dialog. Each one calls back exactly once with a FileDialogResult.
result_text = "Press a button";
result_ok = true;
last_request = 0;
filters = "Images|*.png;*.jpg;*.jpeg;*.gif|Text files|*.txt;*.json;*.csv|All files|*.*";

kinds = [
    ["Open a file", FileDialogKind.Open], ["Open several files", FileDialogKind.OpenMultiple], ["Save file (location)", FileDialogKind.Save],
    ["Pick a folder", FileDialogKind.Folder], ["Save a buffer", FileDialogKind.SaveBuffer], ["Export a file", FileDialogKind.Export]
];
supported = array_create(array_length(kinds), false);
for (var _i = 0; _i < array_length(kinds); _i++) supported[_i] = file_dialog_is_supported(kinds[_i][1]) ?? false;

on_result = function(_r)
{
    result_ok = _r.success;
    result_text = "request " + string(_r.request) + " (kind " + string(_r.kind) + ")\n" + fm_dialog_result_text(_r);
    // Save file only gives a location: the game writes it
    if (_r.success && _r.kind == FileDialogKind.Save)
    {
        var _w = file_manager_write_text(_r.location, "Saved by the GMFileManager demo\n", false);
        result_text += "\nwrote it: " + fm_error_name(_w);
    }
    // Opened files: show the size of the first one
    if (_r.success && _r.kind == FileDialogKind.Open)
    {
        result_text += "\nsize of the first: " + fm_ui_size(file_manager_get_size(_r.location));
    }
};

/// The returned id is > 0, or a negative FileManagerError (the callback still comes, with that error)
show_request = function(_id)
{
    last_request = _id;
    if (_id < 0) result_text = "refused at once: " + fm_error_name(_id) + " " + file_manager_last_error();
};
