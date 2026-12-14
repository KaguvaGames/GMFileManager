// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMFileManagerInternal : NSObject
- (char*)__EXT_NATIVE__file_manager_get_version;
- (double)__EXT_NATIVE__file_manager_last_error_code;
- (char*)__EXT_NATIVE__file_manager_last_error;
- (double)__EXT_NATIVE__file_manager_shutdown;
- (char*)__EXT_NATIVE__file_manager_get_known_folder:(double)folder;
- (double)__EXT_NATIVE__file_manager_exists:(char*)location;
- (double)__EXT_NATIVE__file_manager_is_directory:(char*)location;
- (double)__EXT_NATIVE__file_manager_get_size:(char*)location;
- (double)__EXT_NATIVE__file_manager_get_info:(char*)location arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__file_manager_list:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (char*)__EXT_NATIVE__file_manager_child:(char*)location arg1:(char*)name;
- (char*)__EXT_NATIVE__file_manager_parent:(char*)location;
- (double)__EXT_NATIVE__file_manager_get_free_space:(char*)location;
- (double)__EXT_NATIVE__file_manager_create_directory:(char*)location arg1:(double)recursive;
- (char*)__EXT_NATIVE__file_manager_create_directory_in:(char*)parent arg1:(char*)name;
- (char*)__EXT_NATIVE__file_manager_create_file_in:(char*)parent arg1:(char*)name arg2:(char*)mime;
- (double)__EXT_NATIVE__file_manager_delete:(char*)location arg1:(double)recursive;
- (double)__EXT_NATIVE__file_manager_copy:(char*)source arg1:(char*)destination arg2:(double)overwrite;
- (double)__EXT_NATIVE__file_manager_move:(char*)source arg1:(char*)destination arg2:(double)overwrite;
- (double)__EXT_NATIVE__file_manager_copy_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__file_manager_cancel:(double)request;
- (double)__EXT_NATIVE__file_manager_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__file_manager_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (char*)__EXT_NATIVE__file_manager_read_text:(char*)location;
- (double)__EXT_NATIVE__file_manager_write_text:(char*)location arg1:(char*)text arg2:(double)append;
- (double)__EXT_NATIVE__file_manager_persisted_count;
- (char*)__EXT_NATIVE__file_manager_persisted_get:(double)index;
- (double)__EXT_NATIVE__file_manager_persisted_release:(char*)location;
- (double)__EXT_NATIVE__file_dialog_is_supported:(double)kind;
- (double)__EXT_NATIVE__file_dialog_is_open;
- (double)__EXT_NATIVE__file_dialog_open_file:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__file_dialog_save_file:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__file_dialog_pick_folder:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__file_dialog_save_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__file_dialog_export_file:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__GMFileManager_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMFileManager_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

