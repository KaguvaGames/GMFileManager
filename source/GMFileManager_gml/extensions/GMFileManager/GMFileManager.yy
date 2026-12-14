{
  "$GMExtension": "",
  "%Name": "GMFileManager",
  "androidactivityinject": null,
  "androidclassname": "GMFileManager",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMFileManager",
  "copyToTargets": -1,
  "description": "Files outside the sandbox, native file dialogs and the browser file picker",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -33,
      "filename": "GMFileManager.ext",
      "final": "file_manager_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__file_manager_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__file_manager_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_get_known_folder",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} folder\n@returns {String}",
          "externalName": "__EXT_NATIVE__file_manager_get_known_folder",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_get_known_folder",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_exists",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_is_directory",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_is_directory",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_is_directory",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_get_size",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_get_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_get_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_get_info",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} location\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_manager_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_list",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_list",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_manager_list",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_child",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} location\n@param {String} name\n@returns {String}",
          "externalName": "__EXT_NATIVE__file_manager_child",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_child",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_parent",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {String}",
          "externalName": "__EXT_NATIVE__file_manager_parent",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_parent",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_get_free_space",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_get_free_space",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_get_free_space",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_create_directory",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} location\n@param {Real} recursive\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_create_directory",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_create_directory",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_create_directory_in",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} parent\n@param {String} name\n@returns {String}",
          "externalName": "__EXT_NATIVE__file_manager_create_directory_in",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_create_directory_in",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_create_file_in",
          "argCount": 3,
          "args": [
            1,
            1,
            1
          ],
          "documentation": "@param {String} parent\n@param {String} name\n@param {String} mime\n@returns {String}",
          "externalName": "__EXT_NATIVE__file_manager_create_file_in",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_create_file_in",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_delete",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} location\n@param {Real} recursive\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_delete",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_delete",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_copy",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} source\n@param {String} destination\n@param {Real} overwrite\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_copy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_copy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_move",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} source\n@param {String} destination\n@param {Real} overwrite\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_move",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_move",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_copy_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_copy_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_manager_copy_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_cancel",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} request\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_cancel",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_cancel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_manager_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_manager_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_read_text",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {String}",
          "externalName": "__EXT_NATIVE__file_manager_read_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_read_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_write_text",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} location\n@param {String} text\n@param {Real} append\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_write_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_write_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_persisted_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_persisted_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_persisted_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_persisted_get",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE__file_manager_persisted_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_persisted_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_persisted_release",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_manager_persisted_release",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_manager_persisted_release",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_dialog_is_supported",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} kind\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_dialog_is_supported",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_dialog_is_supported",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_dialog_is_open",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__file_dialog_is_open",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "file_dialog_is_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_open_file",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_dialog_open_file",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_dialog_open_file",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_save_file",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_dialog_save_file",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_dialog_save_file",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_pick_folder",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_dialog_pick_folder",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_dialog_pick_folder",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_save_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_dialog_save_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_dialog_save_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_export_file",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__file_dialog_export_file",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__file_dialog_export_file",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMFileManager_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMFileManager_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMFileManager_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMFileManager_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMFileManager_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMFileManager_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMFileManager.dll",
          "name": "GMFileManager.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMFileManager.dylib",
          "name": "libGMFileManager.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMFileManager.so",
          "name": "libGMFileManager.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 32,
      "filename": "GMFileManager.js",
      "final": "file_manager_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "file_manager_get_version",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "file_manager_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "file_manager_last_error",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "file_manager_shutdown",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_get_known_folder",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} folder\n@returns {String}",
          "externalName": "file_manager_get_known_folder",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_get_known_folder",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_exists",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "file_manager_exists",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_is_directory",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "file_manager_is_directory",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_is_directory",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_get_size",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "file_manager_get_size",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_get_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_get_info",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} location\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__file_manager_get_info",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_manager_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_list",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__file_manager_list",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_manager_list",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_child",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} location\n@param {String} name\n@returns {String}",
          "externalName": "file_manager_child",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_child",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_parent",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {String}",
          "externalName": "file_manager_parent",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_parent",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_get_free_space",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "file_manager_get_free_space",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_get_free_space",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_create_directory",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} location\n@param {Real} recursive\n@returns {Real}",
          "externalName": "file_manager_create_directory",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_create_directory",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_create_directory_in",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} parent\n@param {String} name\n@returns {String}",
          "externalName": "file_manager_create_directory_in",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_create_directory_in",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_create_file_in",
          "argCount": 3,
          "args": [
            1,
            1,
            1
          ],
          "documentation": "@param {String} parent\n@param {String} name\n@param {String} mime\n@returns {String}",
          "externalName": "file_manager_create_file_in",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_create_file_in",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_delete",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} location\n@param {Real} recursive\n@returns {Real}",
          "externalName": "file_manager_delete",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_delete",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_copy",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} source\n@param {String} destination\n@param {Real} overwrite\n@returns {Real}",
          "externalName": "file_manager_copy",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_copy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_move",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} source\n@param {String} destination\n@param {Real} overwrite\n@returns {Real}",
          "externalName": "file_manager_move",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_move",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_copy_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__file_manager_copy_async",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_manager_copy_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_cancel",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} request\n@returns {Real}",
          "externalName": "file_manager_cancel",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_cancel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__file_manager_read",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_manager_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_manager_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__file_manager_write",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_manager_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_read_text",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {String}",
          "externalName": "file_manager_read_text",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_read_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_write_text",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} location\n@param {String} text\n@param {Real} append\n@returns {Real}",
          "externalName": "file_manager_write_text",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_write_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_persisted_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "file_manager_persisted_count",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_persisted_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_persisted_get",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {String}",
          "externalName": "file_manager_persisted_get",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_persisted_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_manager_persisted_release",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} location\n@returns {Real}",
          "externalName": "file_manager_persisted_release",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_manager_persisted_release",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_dialog_is_supported",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} kind\n@returns {Real}",
          "externalName": "file_dialog_is_supported",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_dialog_is_supported",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "file_dialog_is_open",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "file_dialog_is_open",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "file_dialog_is_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_open_file",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__file_dialog_open_file",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_dialog_open_file",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_save_file",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__file_dialog_save_file",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_dialog_save_file",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_pick_folder",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__file_dialog_pick_folder",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_dialog_pick_folder",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_save_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__file_dialog_save_buffer",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_dialog_save_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__file_dialog_export_file",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__file_dialog_export_file",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__file_dialog_export_file",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMFileManager_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__GMFileManager_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__GMFileManager_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMFileManager_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__GMFileManager_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__GMFileManager_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 5,
      "name": "",
      "origname": "",
      "ProxyFiles": [],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "\r\n<YYIosPlist>\r\n<toExpand condition='${YYEXTOPT_GMFileManager_FilesAppSharing}'>\r\n<key>UIFileSharingEnabled</key>\r\n<true/>\r\n<key>LSSupportsOpeningDocumentsInPlace</key>\r\n<true/>\r\n</toExpand>\r\n</YYIosPlist>\r\n",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "UniformTypeIdentifiers.framework",
      "embed": 0,
      "name": "UniformTypeIdentifiers.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMFileManager.xcframework",
      "embed": 0,
      "name": "GMFileManager.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "MIT",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMFileManager",
  "options": [
    {
      "$GMExtensionOption": "",
      "%Name": "__label_ios",
      "defaultValue": "iOS OPTIONS:",
      "description": "",
      "displayName": "",
      "exportToINI": false,
      "extensionId": null,
      "guid": "aba16b6f-4c3b-563b-a36b-80c5df5c4aec",
      "hidden": false,
      "listItems": [],
      "name": "__label_ios",
      "optType": 5,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "FilesAppSharing",
      "defaultValue": "True",
      "description": "Adds UIFileSharingEnabled and LSSupportsOpeningDocumentsInPlace to Info.plist, so the game's Documents folder (FileManagerFolder.Documents / AppExternal) is visible in the Files app and in Finder.",
      "displayName": "Show Documents in the Files app",
      "exportToINI": false,
      "extensionId": null,
      "guid": "86bdfaaa-31ea-5bb4-9453-43020b8c1c27",
      "hidden": false,
      "listItems": [],
      "name": "FilesAppSharing",
      "optType": 0,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    }
  ],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMFileManager",
    "path": "folders/GMFileManager.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}