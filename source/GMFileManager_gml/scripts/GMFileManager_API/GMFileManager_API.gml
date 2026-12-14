// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum FileManagerError
{
    Ok = 0,
    NotFound = -1,
    AlreadyExists = -2,
    PermissionDenied = -3,
    NotADirectory = -4,
    IsADirectory = -5,
    NotEmpty = -6,
    InvalidArgument = -7,
    IoError = -8,
    Unsupported = -9,
    Cancelled = -10,
    Busy = -11,
    NoSpace = -12,
    BufferTooSmall = -13,
    NoActivity = -14,
    InvalidRequest = -15
}

enum FileManagerFolder
{
    Home = 0,
    Documents = 1,
    Downloads = 2,
    Pictures = 3,
    Music = 4,
    Videos = 5,
    Desktop = 6,
    AppData = 7,
    Cache = 8,
    Temp = 9,
    AppExternal = 10
}

enum FileManagerType
{
    None = 0,
    File = 1,
    Directory = 2,
    Other = 3
}

enum FileDialogKind
{
    Open = 0,
    OpenMultiple = 1,
    Save = 2,
    Folder = 3,
    SaveBuffer = 4,
    Export = 5
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.FileManagerInfo}
 */
function FileManagerInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3795719978;

    self.error = undefined;
    self.exists = undefined;
    self.type = undefined;
    self.is_directory = undefined;
    self.name = undefined;
    self.location = undefined;
    self.size = undefined;
    self.modified = undefined;
    self.is_hidden = undefined;
    self.is_readonly = undefined;
    self.is_symlink = undefined;
    self.mime = undefined;

}

/**
 * @returns {Struct.FileDialogOptions}
 */
function FileDialogOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1517134763;

    self.title = undefined;
    self.filters = undefined;
    self.default_path = undefined;
    self.default_name = undefined;
    self.multiple = undefined;
    self.persist = undefined;

}

/**
 * @returns {Struct.FileDialogResult}
 */
function FileDialogResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3814587670;

    self.request = undefined;
    self.success = undefined;
    self.cancelled = undefined;
    self.error = undefined;
    self.message = undefined;
    self.kind = undefined;
    self.locations = undefined;
    self.names = undefined;
    self.location = undefined;

}

/**
 * @returns {Struct.FileManagerResult}
 */
function FileManagerResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3530626027;

    self.request = undefined;
    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.bytes = undefined;

}

/**
 * @returns {Struct.FileManagerListResult}
 */
function FileManagerListResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1959247271;

    self.request = undefined;
    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.location = undefined;
    self.entries = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __FileManagerInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FileManagerInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FileManagerInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: exists, type: Bool
        if (!is_bool(self.exists)) show_error($"{_where} :: self.exists expected bool", true);
        buffer_write(_buffer, buffer_bool, self.exists);

        // field: type, type: Int32
        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: is_directory, type: Bool
        if (!is_bool(self.is_directory)) show_error($"{_where} :: self.is_directory expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_directory);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: location, type: String
        if (!is_string(self.location)) show_error($"{_where} :: self.location expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.location));
        buffer_write(_buffer, buffer_string, self.location);

        // field: size, type: Float64
        if (!is_numeric(self.size)) show_error($"{_where} :: self.size expected number", true);
        buffer_write(_buffer, buffer_f64, self.size);

        // field: modified, type: Float64
        if (!is_numeric(self.modified)) show_error($"{_where} :: self.modified expected number", true);
        buffer_write(_buffer, buffer_f64, self.modified);

        // field: is_hidden, type: Bool
        if (!is_bool(self.is_hidden)) show_error($"{_where} :: self.is_hidden expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_hidden);

        // field: is_readonly, type: Bool
        if (!is_bool(self.is_readonly)) show_error($"{_where} :: self.is_readonly expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_readonly);

        // field: is_symlink, type: Bool
        if (!is_bool(self.is_symlink)) show_error($"{_where} :: self.is_symlink expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_symlink);

        // field: mime, type: String
        if (!is_string(self.mime)) show_error($"{_where} :: self.mime expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.mime));
        buffer_write(_buffer, buffer_string, self.mime);

    }
}

/**
 * @func __FileManagerInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FileManagerInfo}
 * @ignore
 */
function __FileManagerInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FileManagerInfo();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: exists, type: Bool
        self.exists = bool(buffer_read(_buffer, buffer_bool));

        // field: type, type: Int32
        self.type = buffer_read(_buffer, buffer_s32);

        // field: is_directory, type: Bool
        self.is_directory = bool(buffer_read(_buffer, buffer_bool));

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: location, type: String
        buffer_read(_buffer, buffer_u32);
        self.location = buffer_read(_buffer, buffer_string);

        // field: size, type: Float64
        self.size = buffer_read(_buffer, buffer_f64);

        // field: modified, type: Float64
        self.modified = buffer_read(_buffer, buffer_f64);

        // field: is_hidden, type: Bool
        self.is_hidden = bool(buffer_read(_buffer, buffer_bool));

        // field: is_readonly, type: Bool
        self.is_readonly = bool(buffer_read(_buffer, buffer_bool));

        // field: is_symlink, type: Bool
        self.is_symlink = bool(buffer_read(_buffer, buffer_bool));

        // field: mime, type: String
        buffer_read(_buffer, buffer_u32);
        self.mime = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __FileDialogOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FileDialogOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FileDialogOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: title, type: optional<String>
        if (is_undefined(self.title))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.title)) show_error($"{_where} :: self.title expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.title));
            buffer_write(_buffer, buffer_string, self.title);
        }

        // field: filters, type: optional<String>
        if (is_undefined(self.filters))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.filters)) show_error($"{_where} :: self.filters expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.filters));
            buffer_write(_buffer, buffer_string, self.filters);
        }

        // field: default_path, type: optional<String>
        if (is_undefined(self.default_path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.default_path)) show_error($"{_where} :: self.default_path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.default_path));
            buffer_write(_buffer, buffer_string, self.default_path);
        }

        // field: default_name, type: optional<String>
        if (is_undefined(self.default_name))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.default_name)) show_error($"{_where} :: self.default_name expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.default_name));
            buffer_write(_buffer, buffer_string, self.default_name);
        }

        // field: multiple, type: optional<Bool>
        if (is_undefined(self.multiple))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.multiple)) show_error($"{_where} :: self.multiple expected bool", true);
            buffer_write(_buffer, buffer_bool, self.multiple);
        }

        // field: persist, type: optional<Bool>
        if (is_undefined(self.persist))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.persist)) show_error($"{_where} :: self.persist expected bool", true);
            buffer_write(_buffer, buffer_bool, self.persist);
        }

    }
}

/**
 * @func __FileDialogOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FileDialogOptions}
 * @ignore
 */
function __FileDialogOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FileDialogOptions();
    with (_inst)
    {
        // field: title, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.title = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.title = undefined;
        }

        // field: filters, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.filters = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.filters = undefined;
        }

        // field: default_path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.default_path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.default_path = undefined;
        }

        // field: default_name, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.default_name = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.default_name = undefined;
        }

        // field: multiple, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.multiple = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.multiple = undefined;
        }

        // field: persist, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.persist = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.persist = undefined;
        }

    }

    return _inst;
}

/**
 * @func __FileDialogResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FileDialogResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FileDialogResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: request, type: Int32
        if (!is_numeric(self.request)) show_error($"{_where} :: self.request expected number", true);
        buffer_write(_buffer, buffer_s32, self.request);

        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: cancelled, type: Bool
        if (!is_bool(self.cancelled)) show_error($"{_where} :: self.cancelled expected bool", true);
        buffer_write(_buffer, buffer_bool, self.cancelled);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: kind, type: Int32
        if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
        buffer_write(_buffer, buffer_s32, self.kind);

        // field: locations, type: String[]
        if (!is_array(self.locations)) show_error($"{_where} :: self.locations expected array", true);
        var __length__ = array_length(self.locations);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.locations[_i])) show_error($"{_where} :: self.locations[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.locations[_i]));
            buffer_write(_buffer, buffer_string, self.locations[_i]);
        }

        // field: names, type: String[]
        if (!is_array(self.names)) show_error($"{_where} :: self.names expected array", true);
        var __length__ = array_length(self.names);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.names[_i])) show_error($"{_where} :: self.names[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.names[_i]));
            buffer_write(_buffer, buffer_string, self.names[_i]);
        }

        // field: location, type: String
        if (!is_string(self.location)) show_error($"{_where} :: self.location expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.location));
        buffer_write(_buffer, buffer_string, self.location);

    }
}

/**
 * @func __FileDialogResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FileDialogResult}
 * @ignore
 */
function __FileDialogResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FileDialogResult();
    with (_inst)
    {
        // field: request, type: Int32
        self.request = buffer_read(_buffer, buffer_s32);

        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: cancelled, type: Bool
        self.cancelled = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: kind, type: Int32
        self.kind = buffer_read(_buffer, buffer_s32);

        // field: locations, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.locations = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.locations[_i] = buffer_read(_buffer, buffer_string);
        }

        // field: names, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.names = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.names[_i] = buffer_read(_buffer, buffer_string);
        }

        // field: location, type: String
        buffer_read(_buffer, buffer_u32);
        self.location = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __FileManagerResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FileManagerResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FileManagerResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: request, type: Int32
        if (!is_numeric(self.request)) show_error($"{_where} :: self.request expected number", true);
        buffer_write(_buffer, buffer_s32, self.request);

        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: bytes, type: Float64
        if (!is_numeric(self.bytes)) show_error($"{_where} :: self.bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes);

    }
}

/**
 * @func __FileManagerResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FileManagerResult}
 * @ignore
 */
function __FileManagerResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FileManagerResult();
    with (_inst)
    {
        // field: request, type: Int32
        self.request = buffer_read(_buffer, buffer_s32);

        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: bytes, type: Float64
        self.bytes = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __FileManagerListResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FileManagerListResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FileManagerListResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: request, type: Int32
        if (!is_numeric(self.request)) show_error($"{_where} :: self.request expected number", true);
        buffer_write(_buffer, buffer_s32, self.request);

        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: location, type: String
        if (!is_string(self.location)) show_error($"{_where} :: self.location expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.location));
        buffer_write(_buffer, buffer_string, self.location);

        // field: entries, type: struct FileManagerInfo[]
        if (!is_array(self.entries)) show_error($"{_where} :: self.entries expected array", true);
        var __length__ = array_length(self.entries);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.entries[_i].__uid != 3795719978) show_error($"{_where} :: self.entries[_i] expected FileManagerInfo", true);
            __FileManagerInfo_encode(self.entries[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __FileManagerListResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FileManagerListResult}
 * @ignore
 */
function __FileManagerListResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FileManagerListResult();
    with (_inst)
    {
        // field: request, type: Int32
        self.request = buffer_read(_buffer, buffer_s32);

        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: location, type: String
        buffer_read(_buffer, buffer_u32);
        self.location = buffer_read(_buffer, buffer_string);

        // field: entries, type: struct FileManagerInfo[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.entries = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.entries[_i] = __FileManagerInfo_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function file_manager_get_version (no wrapper is required)


// Skipping function file_manager_last_error_code (no wrapper is required)


// Skipping function file_manager_last_error (no wrapper is required)


// Skipping function file_manager_shutdown (no wrapper is required)


// Skipping function file_manager_get_known_folder (no wrapper is required)


// Skipping function file_manager_exists (no wrapper is required)


// Skipping function file_manager_is_directory (no wrapper is required)


// Skipping function file_manager_get_size (no wrapper is required)


/**
 * @param {String} _location
 * @returns {Struct.FileManagerInfo}
 */
function file_manager_get_info(_location)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __file_manager_get_info(_location, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __FileManagerInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {String} _location
 * @param {Function} _callback
 * @returns {Real}
 */
function file_manager_list(_location, _callback)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFileManager_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _location, type: String
    if (!is_string(_location)) show_error($"{_GMFUNCTION_} :: _location expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_location));
    buffer_write(__args_buffer__, buffer_string, _location);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __file_manager_list(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function file_manager_child (no wrapper is required)


// Skipping function file_manager_parent (no wrapper is required)


// Skipping function file_manager_get_free_space (no wrapper is required)


// Skipping function file_manager_create_directory (no wrapper is required)


// Skipping function file_manager_create_directory_in (no wrapper is required)


// Skipping function file_manager_create_file_in (no wrapper is required)


// Skipping function file_manager_delete (no wrapper is required)


// Skipping function file_manager_copy (no wrapper is required)


// Skipping function file_manager_move (no wrapper is required)


/**
 * @param {String} _source
 * @param {String} _destination
 * @param {Bool} _overwrite
 * @param {Function} _callback
 * @returns {Real}
 */
function file_manager_copy_async(_source, _destination, _overwrite, _callback)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFileManager_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: String
    if (!is_string(_source)) show_error($"{_GMFUNCTION_} :: _source expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_source));
    buffer_write(__args_buffer__, buffer_string, _source);

    // param: _destination, type: String
    if (!is_string(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_destination));
    buffer_write(__args_buffer__, buffer_string, _destination);

    // param: _overwrite, type: Bool
    if (!is_bool(_overwrite)) show_error($"{_GMFUNCTION_} :: _overwrite expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _overwrite);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __file_manager_copy_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function file_manager_cancel (no wrapper is required)


/**
 * @param {String} _location
 * @param {Id.Buffer} _buffer
 * @param {Real} _buffer_offset
 * @param {Real} _file_offset
 * @param {Real} _size
 * @returns {Real}
 */
function file_manager_read(_location, _buffer, _buffer_offset, _file_offset, _size)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _location, type: String
    if (!is_string(_location)) show_error($"{_GMFUNCTION_} :: _location expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_location));
    buffer_write(__args_buffer__, buffer_string, _location);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFileManager_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _buffer_offset, type: Float64
    if (!is_numeric(_buffer_offset)) show_error($"{_GMFUNCTION_} :: _buffer_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _buffer_offset);

    // param: _file_offset, type: Float64
    if (!is_numeric(_file_offset)) show_error($"{_GMFUNCTION_} :: _file_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _file_offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    var __return_value__ = __file_manager_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _location
 * @param {Id.Buffer} _buffer
 * @param {Real} _buffer_offset
 * @param {Real} _size
 * @param {Bool} _append
 * @returns {Real}
 */
function file_manager_write(_location, _buffer, _buffer_offset, _size, _append)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _location, type: String
    if (!is_string(_location)) show_error($"{_GMFUNCTION_} :: _location expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_location));
    buffer_write(__args_buffer__, buffer_string, _location);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFileManager_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _buffer_offset, type: Float64
    if (!is_numeric(_buffer_offset)) show_error($"{_GMFUNCTION_} :: _buffer_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _buffer_offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _append, type: Bool
    if (!is_bool(_append)) show_error($"{_GMFUNCTION_} :: _append expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _append);

    var __return_value__ = __file_manager_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function file_manager_read_text (no wrapper is required)


// Skipping function file_manager_write_text (no wrapper is required)


// Skipping function file_manager_persisted_count (no wrapper is required)


// Skipping function file_manager_persisted_get (no wrapper is required)


// Skipping function file_manager_persisted_release (no wrapper is required)


// Skipping function file_dialog_is_supported (no wrapper is required)


// Skipping function file_dialog_is_open (no wrapper is required)


/**
 * @param {Struct.FileDialogOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function file_dialog_open_file(_options, _callback)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFileManager_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _options, type: optional<struct FileDialogOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1517134763) show_error($"{_GMFUNCTION_} :: _options expected FileDialogOptions", true);
        __FileDialogOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __file_dialog_open_file(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Struct.FileDialogOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function file_dialog_save_file(_options, _callback)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFileManager_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _options, type: optional<struct FileDialogOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1517134763) show_error($"{_GMFUNCTION_} :: _options expected FileDialogOptions", true);
        __FileDialogOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __file_dialog_save_file(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Struct.FileDialogOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function file_dialog_pick_folder(_options, _callback)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFileManager_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _options, type: optional<struct FileDialogOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1517134763) show_error($"{_GMFUNCTION_} :: _options expected FileDialogOptions", true);
        __FileDialogOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __file_dialog_pick_folder(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Struct.FileDialogOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function file_dialog_save_buffer(_buffer, _offset, _size, _options, _callback)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFileManager_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFileManager_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _options, type: optional<struct FileDialogOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1517134763) show_error($"{_GMFUNCTION_} :: _options expected FileDialogOptions", true);
        __FileDialogOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __file_dialog_save_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _source
 * @param {Struct.FileDialogOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function file_dialog_export_file(_source, _options, _callback)
{
    var __available__ = __GMFileManager_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFileManager_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: String
    if (!is_string(_source)) show_error($"{_GMFUNCTION_} :: _source expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_source));
    buffer_write(__args_buffer__, buffer_string, _source);

    // param: _options, type: optional<struct FileDialogOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1517134763) show_error($"{_GMFUNCTION_} :: _options expected FileDialogOptions", true);
        __FileDialogOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __file_dialog_export_file(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMFileManager_get_decoders()
{
    static __decoders__ = [
        __FileManagerInfo_decode,
        __FileDialogOptions_decode,
        __FileDialogResult_decode,
        __FileManagerResult_decode,
        __FileManagerListResult_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMFileManager_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMFileManager_invocation_handler, __GMFileManager_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMFileManager_is_available()
{
    static __available__ = extension_exists("GMFileManager");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export FileManagerError, FileManagerFolder, FileManagerType, FileDialogKind, FileManagerInfo, FileDialogOptions, FileDialogResult, FileManagerResult, FileManagerListResult, file_manager_get_info, file_manager_list, file_manager_copy_async, file_manager_read, file_manager_write, file_dialog_open_file, file_dialog_save_file, file_dialog_pick_folder, file_dialog_save_buffer, file_dialog_export_file
