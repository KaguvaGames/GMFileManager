// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMFileManager_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMFileManager_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__file_manager_get_version();
GMEXPORT double __EXT_NATIVE__file_manager_last_error_code();
GMEXPORT char* __EXT_NATIVE__file_manager_last_error();
GMEXPORT double __EXT_NATIVE__file_manager_shutdown();
GMEXPORT char* __EXT_NATIVE__file_manager_get_known_folder(double folder);
GMEXPORT double __EXT_NATIVE__file_manager_exists(char* location);
GMEXPORT double __EXT_NATIVE__file_manager_is_directory(char* location);
GMEXPORT double __EXT_NATIVE__file_manager_get_size(char* location);
GMEXPORT double __EXT_NATIVE__file_manager_get_info(char* location, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__file_manager_list(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT char* __EXT_NATIVE__file_manager_child(char* location, char* name);
GMEXPORT char* __EXT_NATIVE__file_manager_parent(char* location);
GMEXPORT double __EXT_NATIVE__file_manager_get_free_space(char* location);
GMEXPORT double __EXT_NATIVE__file_manager_create_directory(char* location, double recursive);
GMEXPORT char* __EXT_NATIVE__file_manager_create_directory_in(char* parent, char* name);
GMEXPORT char* __EXT_NATIVE__file_manager_create_file_in(char* parent, char* name, char* mime);
GMEXPORT double __EXT_NATIVE__file_manager_delete(char* location, double recursive);
GMEXPORT double __EXT_NATIVE__file_manager_copy(char* source, char* destination, double overwrite);
GMEXPORT double __EXT_NATIVE__file_manager_move(char* source, char* destination, double overwrite);
GMEXPORT double __EXT_NATIVE__file_manager_copy_async(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__file_manager_cancel(double request);
GMEXPORT double __EXT_NATIVE__file_manager_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__file_manager_write(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT char* __EXT_NATIVE__file_manager_read_text(char* location);
GMEXPORT double __EXT_NATIVE__file_manager_write_text(char* location, char* text, double append);
GMEXPORT double __EXT_NATIVE__file_manager_persisted_count();
GMEXPORT char* __EXT_NATIVE__file_manager_persisted_get(double index);
GMEXPORT double __EXT_NATIVE__file_manager_persisted_release(char* location);
GMEXPORT double __EXT_NATIVE__file_dialog_is_supported(double kind);
GMEXPORT double __EXT_NATIVE__file_dialog_is_open();
GMEXPORT double __EXT_NATIVE__file_dialog_open_file(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__file_dialog_save_file(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__file_dialog_pick_folder(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__file_dialog_save_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__file_dialog_export_file(char* __arg_buffer, double __arg_buffer_length);

