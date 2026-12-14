/**
 * @function_partial file_manager_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial file_manager_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial file_manager_shutdown
 * @function_end
 */

/**
 * @function_partial file_manager_get_known_folder
 * @param {Real} folder
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial file_manager_exists
 * @param {String} location
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial file_manager_is_directory
 * @param {String} location
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial file_manager_get_size
 * @param {String} location
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_get_info
 * @param {String} location
 * @returns {Struct.FileManagerInfo}
 * @function_end
 */

/**
 * @function_partial file_manager_list
 * @param {String} location
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_child
 * @param {String} location
 * @param {String} name
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial file_manager_parent
 * @param {String} location
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial file_manager_get_free_space
 * @param {String} location
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_create_directory
 * @param {String} location
 * @param {Bool} recursive
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_create_directory_in
 * @param {String} parent
 * @param {String} name
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial file_manager_create_file_in
 * @param {String} parent
 * @param {String} name
 * @param {String} mime
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial file_manager_delete
 * @param {String} location
 * @param {Bool} recursive
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_copy
 * @param {String} source
 * @param {String} destination
 * @param {Bool} overwrite
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_move
 * @param {String} source
 * @param {String} destination
 * @param {Bool} overwrite
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_copy_async
 * @param {String} source
 * @param {String} destination
 * @param {Bool} overwrite
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_cancel
 * @param {Real} request
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_read
 * @param {String} location
 * @param {Buffer} buffer
 * @param {Real} buffer_offset
 * @param {Real} file_offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_write
 * @param {String} location
 * @param {Buffer} buffer
 * @param {Real} buffer_offset
 * @param {Real} size
 * @param {Bool} append
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_read_text
 * @param {String} location
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial file_manager_write_text
 * @param {String} location
 * @param {String} text
 * @param {Bool} append
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_persisted_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_manager_persisted_get
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial file_manager_persisted_release
 * @param {String} location
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_dialog_is_supported
 * @param {Real} kind
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial file_dialog_is_open
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial file_dialog_open_file
 * @param {Struct.FileDialogOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_dialog_save_file
 * @param {Struct.FileDialogOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_dialog_pick_folder
 * @param {Struct.FileDialogOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_dialog_save_buffer
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Struct.FileDialogOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial file_dialog_export_file
 * @param {String} source
 * @param {Struct.FileDialogOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial FileManagerInfo
 * @member {Real} error
 * @member {Bool} exists
 * @member {Real} type
 * @member {Bool} is_directory
 * @member {String} name
 * @member {String} location
 * @member {Real} size
 * @member {Real} modified
 * @member {Bool} is_hidden
 * @member {Bool} is_readonly
 * @member {Bool} is_symlink
 * @member {String} mime
 * @struct_end
 */

/**
 * @struct_partial FileDialogOptions
 * @member {String} [title]
 * @member {String} [filters]
 * @member {String} [default_path]
 * @member {String} [default_name]
 * @member {Bool} [multiple]
 * @member {Bool} [persist]
 * @struct_end
 */

/**
 * @struct_partial FileDialogResult
 * @member {Real} request
 * @member {Bool} success
 * @member {Bool} cancelled
 * @member {Real} error
 * @member {String} message
 * @member {Real} kind
 * @member {Array[String]} locations
 * @member {Array[String]} names
 * @member {String} location
 * @struct_end
 */

/**
 * @struct_partial FileManagerResult
 * @member {Real} request
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Real} bytes
 * @struct_end
 */

/**
 * @struct_partial FileManagerListResult
 * @member {Real} request
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {String} location
 * @member {Array[Struct.FileManagerInfo]} entries
 * @struct_end
 */

/**
 * @enum_partial FileManagerError
 * @member Ok
 * @member NotFound
 * @member AlreadyExists
 * @member PermissionDenied
 * @member NotADirectory
 * @member IsADirectory
 * @member NotEmpty
 * @member InvalidArgument
 * @member IoError
 * @member Unsupported
 * @member Cancelled
 * @member Busy
 * @member NoSpace
 * @member BufferTooSmall
 * @member NoActivity
 * @member InvalidRequest
 * @enum_end
 */

/**
 * @enum_partial FileManagerFolder
 * @member Home
 * @member Documents
 * @member Downloads
 * @member Pictures
 * @member Music
 * @member Videos
 * @member Desktop
 * @member AppData
 * @member Cache
 * @member Temp
 * @member AppExternal
 * @enum_end
 */

/**
 * @enum_partial FileManagerType
 * @member None
 * @member File
 * @member Directory
 * @member Other
 * @enum_end
 */

/**
 * @enum_partial FileDialogKind
 * @member Open
 * @member OpenMultiple
 * @member Save
 * @member Folder
 * @member SaveBuffer
 * @member Export
 * @enum_end
 */

