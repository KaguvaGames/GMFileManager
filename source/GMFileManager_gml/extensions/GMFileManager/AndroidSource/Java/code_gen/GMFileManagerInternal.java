// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};

import java.nio.ByteBuffer;
import java.util.*;
import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;
import ${YYAndroidPackageName}.codecs.*;
import ${YYAndroidPackageName}.enums.*;

public abstract class GMFileManagerInternal extends RunnerSocial implements GMFileManagerInterface {

    private final GMExtWire.DispatchQueue __dispatch_queue = new GMExtWire.DispatchQueue();
    public double __EXT_NATIVE__GMFileManager_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __dispatch_queue.fetch(__ret_buffer);
    }

    private final Deque<ByteBuffer> __buffer_queue = new ArrayDeque<>();
    public double __EXT_NATIVE__GMFileManager_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        __buffer_queue.offer(__arg_buffer);
        return 0;
    }

    public String __EXT_NATIVE__file_manager_get_version()
    {
        String __result = file_manager_get_version();
        return __result;
    }

    public double __EXT_NATIVE__file_manager_last_error_code()
    {
        int __result = file_manager_last_error_code();
        return (double)__result;
    }

    public String __EXT_NATIVE__file_manager_last_error()
    {
        String __result = file_manager_last_error();
        return __result;
    }

    public double __EXT_NATIVE__file_manager_shutdown()
    {
        file_manager_shutdown();
        return 0;
    }

    public String __EXT_NATIVE__file_manager_get_known_folder(double folder)
    {
        String __result = file_manager_get_known_folder((int)folder);
        return __result;
    }

    public double __EXT_NATIVE__file_manager_exists(String location)
    {
        boolean __result = file_manager_exists(location);
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__file_manager_is_directory(String location)
    {
        boolean __result = file_manager_is_directory(location);
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__file_manager_get_size(String location)
    {
        double __result = file_manager_get_size(location);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_manager_get_info(String location, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        FileManagerInfo __result = file_manager_get_info(location);

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct FileManagerInfo
        FileManagerInfoCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__file_manager_list(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: location, type: String
        String location = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = file_manager_list(location, callback);
        return (double)__result;
    }

    public String __EXT_NATIVE__file_manager_child(String location, String name)
    {
        String __result = file_manager_child(location, name);
        return __result;
    }

    public String __EXT_NATIVE__file_manager_parent(String location)
    {
        String __result = file_manager_parent(location);
        return __result;
    }

    public double __EXT_NATIVE__file_manager_get_free_space(String location)
    {
        double __result = file_manager_get_free_space(location);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_manager_create_directory(String location, double recursive)
    {
        int __result = file_manager_create_directory(location, recursive != 0);
        return (double)__result;
    }

    public String __EXT_NATIVE__file_manager_create_directory_in(String parent, String name)
    {
        String __result = file_manager_create_directory_in(parent, name);
        return __result;
    }

    public String __EXT_NATIVE__file_manager_create_file_in(String parent, String name, String mime)
    {
        String __result = file_manager_create_file_in(parent, name, mime);
        return __result;
    }

    public double __EXT_NATIVE__file_manager_delete(String location, double recursive)
    {
        int __result = file_manager_delete(location, recursive != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_manager_copy(String source, String destination, double overwrite)
    {
        int __result = file_manager_copy(source, destination, overwrite != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_manager_move(String source, String destination, double overwrite)
    {
        int __result = file_manager_move(source, destination, overwrite != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_manager_copy_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: source, type: String
        String source = GMExtWire.readString(__arg_buffer);

        // field: destination, type: String
        String destination = GMExtWire.readString(__arg_buffer);

        // field: overwrite, type: Bool
        boolean overwrite = GMExtWire.readBool(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = file_manager_copy_async(source, destination, overwrite, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_manager_cancel(double request)
    {
        int __result = file_manager_cancel((int)request);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_manager_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: location, type: String
        String location = GMExtWire.readString(__arg_buffer);

        // field: buffer, type: Buffer
        java.nio.ByteBuffer buffer = __buffer_queue.poll();

        // field: buffer_offset, type: Float64
        double buffer_offset = GMExtWire.readF64(__arg_buffer);

        // field: file_offset, type: Float64
        double file_offset = GMExtWire.readF64(__arg_buffer);

        // field: size, type: Float64
        double size = GMExtWire.readF64(__arg_buffer);

        double __result = file_manager_read(location, buffer, buffer_offset, file_offset, size);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_manager_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: location, type: String
        String location = GMExtWire.readString(__arg_buffer);

        // field: buffer, type: Buffer
        java.nio.ByteBuffer buffer = __buffer_queue.poll();

        // field: buffer_offset, type: Float64
        double buffer_offset = GMExtWire.readF64(__arg_buffer);

        // field: size, type: Float64
        double size = GMExtWire.readF64(__arg_buffer);

        // field: append, type: Bool
        boolean append = GMExtWire.readBool(__arg_buffer);

        double __result = file_manager_write(location, buffer, buffer_offset, size, append);
        return (double)__result;
    }

    public String __EXT_NATIVE__file_manager_read_text(String location)
    {
        String __result = file_manager_read_text(location);
        return __result;
    }

    public double __EXT_NATIVE__file_manager_write_text(String location, String text, double append)
    {
        int __result = file_manager_write_text(location, text, append != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_manager_persisted_count()
    {
        int __result = file_manager_persisted_count();
        return (double)__result;
    }

    public String __EXT_NATIVE__file_manager_persisted_get(double index)
    {
        String __result = file_manager_persisted_get((int)index);
        return __result;
    }

    public double __EXT_NATIVE__file_manager_persisted_release(String location)
    {
        int __result = file_manager_persisted_release(location);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_dialog_is_supported(double kind)
    {
        boolean __result = file_dialog_is_supported((int)kind);
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__file_dialog_is_open()
    {
        boolean __result = file_dialog_is_open();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__file_dialog_open_file(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: options, type: optional<struct FileDialogOptions>
        java.util.Optional<FileDialogOptions> options = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            FileDialogOptions __opt_options = FileDialogOptionsCodec.read(__arg_buffer);
            options = java.util.Optional.of(__opt_options);
        }

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = file_dialog_open_file(options, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_dialog_save_file(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: options, type: optional<struct FileDialogOptions>
        java.util.Optional<FileDialogOptions> options = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            FileDialogOptions __opt_options = FileDialogOptionsCodec.read(__arg_buffer);
            options = java.util.Optional.of(__opt_options);
        }

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = file_dialog_save_file(options, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_dialog_pick_folder(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: options, type: optional<struct FileDialogOptions>
        java.util.Optional<FileDialogOptions> options = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            FileDialogOptions __opt_options = FileDialogOptionsCodec.read(__arg_buffer);
            options = java.util.Optional.of(__opt_options);
        }

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = file_dialog_pick_folder(options, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_dialog_save_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: buffer, type: Buffer
        java.nio.ByteBuffer buffer = __buffer_queue.poll();

        // field: offset, type: Float64
        double offset = GMExtWire.readF64(__arg_buffer);

        // field: size, type: Float64
        double size = GMExtWire.readF64(__arg_buffer);

        // field: options, type: optional<struct FileDialogOptions>
        java.util.Optional<FileDialogOptions> options = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            FileDialogOptions __opt_options = FileDialogOptionsCodec.read(__arg_buffer);
            options = java.util.Optional.of(__opt_options);
        }

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = file_dialog_save_buffer(buffer, offset, size, options, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__file_dialog_export_file(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: source, type: String
        String source = GMExtWire.readString(__arg_buffer);

        // field: options, type: optional<struct FileDialogOptions>
        java.util.Optional<FileDialogOptions> options = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            FileDialogOptions __opt_options = FileDialogOptionsCodec.read(__arg_buffer);
            options = java.util.Optional.of(__opt_options);
        }

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = file_dialog_export_file(source, options, callback);
        return (double)__result;
    }

}