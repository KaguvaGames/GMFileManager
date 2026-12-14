// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import java.util.Optional;
import java.util.List;

public interface GMFileManagerInterface {
    public String file_manager_get_version();
    public int file_manager_last_error_code();
    public String file_manager_last_error();
    public void file_manager_shutdown();
    public String file_manager_get_known_folder(int folder);
    public boolean file_manager_exists(String location);
    public boolean file_manager_is_directory(String location);
    public double file_manager_get_size(String location);
    public FileManagerInfo file_manager_get_info(String location);
    public int file_manager_list(String location, GMFunction callback);
    public String file_manager_child(String location, String name);
    public String file_manager_parent(String location);
    public double file_manager_get_free_space(String location);
    public int file_manager_create_directory(String location, boolean recursive);
    public String file_manager_create_directory_in(String parent, String name);
    public String file_manager_create_file_in(String parent, String name, String mime);
    public int file_manager_delete(String location, boolean recursive);
    public int file_manager_copy(String source, String destination, boolean overwrite);
    public int file_manager_move(String source, String destination, boolean overwrite);
    public int file_manager_copy_async(String source, String destination, boolean overwrite, GMFunction callback);
    public int file_manager_cancel(int request);
    public double file_manager_read(String location, java.nio.ByteBuffer buffer, double buffer_offset, double file_offset, double size);
    public double file_manager_write(String location, java.nio.ByteBuffer buffer, double buffer_offset, double size, boolean append);
    public String file_manager_read_text(String location);
    public int file_manager_write_text(String location, String text, boolean append);
    public int file_manager_persisted_count();
    public String file_manager_persisted_get(int index);
    public int file_manager_persisted_release(String location);
    public boolean file_dialog_is_supported(int kind);
    public boolean file_dialog_is_open();
    public int file_dialog_open_file(java.util.Optional<FileDialogOptions> options, GMFunction callback);
    public int file_dialog_save_file(java.util.Optional<FileDialogOptions> options, GMFunction callback);
    public int file_dialog_pick_folder(java.util.Optional<FileDialogOptions> options, GMFunction callback);
    public int file_dialog_save_buffer(java.nio.ByteBuffer buffer, double offset, double size, java.util.Optional<FileDialogOptions> options, GMFunction callback);
    public int file_dialog_export_file(String source, java.util.Optional<FileDialogOptions> options, GMFunction callback);
}