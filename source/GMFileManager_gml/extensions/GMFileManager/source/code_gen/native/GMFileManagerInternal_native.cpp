// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMFileManagerInternal_native.h"
#include "GMFileManagerInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMFileManager_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMFileManager_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__file_manager_get_version()
{
    static std::string __result;
    __result = file_manager_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__file_manager_last_error_code()
{
    auto&& __result = file_manager_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__file_manager_last_error()
{
    static std::string __result;
    __result = file_manager_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__file_manager_shutdown()
{
    file_manager_shutdown();
    return 0;
}

GMEXPORT char* __EXT_NATIVE__file_manager_get_known_folder(double folder)
{
    static std::string __result;
    __result = file_manager_get_known_folder(static_cast<std::int32_t>(folder));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__file_manager_exists(char* location)
{
    auto&& __result = file_manager_exists(location);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_is_directory(char* location)
{
    auto&& __result = file_manager_is_directory(location);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_get_size(char* location)
{
    auto&& __result = file_manager_get_size(location);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_get_info(char* location, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = file_manager_get_info(location);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct FileManagerInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__file_manager_list(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: location, type: String
    std::string_view location = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = file_manager_list(location, callback);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__file_manager_child(char* location, char* name)
{
    static std::string __result;
    __result = file_manager_child(location, name);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__file_manager_parent(char* location)
{
    static std::string __result;
    __result = file_manager_parent(location);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__file_manager_get_free_space(char* location)
{
    auto&& __result = file_manager_get_free_space(location);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_create_directory(char* location, double recursive)
{
    auto&& __result = file_manager_create_directory(location, static_cast<bool>(recursive));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__file_manager_create_directory_in(char* parent, char* name)
{
    static std::string __result;
    __result = file_manager_create_directory_in(parent, name);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__file_manager_create_file_in(char* parent, char* name, char* mime)
{
    static std::string __result;
    __result = file_manager_create_file_in(parent, name, mime);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__file_manager_delete(char* location, double recursive)
{
    auto&& __result = file_manager_delete(location, static_cast<bool>(recursive));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_copy(char* source, char* destination, double overwrite)
{
    auto&& __result = file_manager_copy(source, destination, static_cast<bool>(overwrite));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_move(char* source, char* destination, double overwrite)
{
    auto&& __result = file_manager_move(source, destination, static_cast<bool>(overwrite));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_copy_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: String
    std::string_view source = gm::wire::codec::readValue<std::string_view>(__br);

    // field: destination, type: String
    std::string_view destination = gm::wire::codec::readValue<std::string_view>(__br);

    // field: overwrite, type: Bool
    bool overwrite = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = file_manager_copy_async(source, destination, overwrite, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_cancel(double request)
{
    auto&& __result = file_manager_cancel(static_cast<std::int32_t>(request));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: location, type: String
    std::string_view location = gm::wire::codec::readValue<std::string_view>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: buffer_offset, type: Float64
    double buffer_offset = gm::wire::codec::readValue<double>(__br);

    // field: file_offset, type: Float64
    double file_offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = file_manager_read(location, buffer, buffer_offset, file_offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: location, type: String
    std::string_view location = gm::wire::codec::readValue<std::string_view>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: buffer_offset, type: Float64
    double buffer_offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: append, type: Bool
    bool append = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = file_manager_write(location, buffer, buffer_offset, size, append);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__file_manager_read_text(char* location)
{
    static std::string __result;
    __result = file_manager_read_text(location);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__file_manager_write_text(char* location, char* text, double append)
{
    auto&& __result = file_manager_write_text(location, text, static_cast<bool>(append));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_manager_persisted_count()
{
    auto&& __result = file_manager_persisted_count();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__file_manager_persisted_get(double index)
{
    static std::string __result;
    __result = file_manager_persisted_get(static_cast<std::int32_t>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__file_manager_persisted_release(char* location)
{
    auto&& __result = file_manager_persisted_release(location);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_dialog_is_supported(double kind)
{
    auto&& __result = file_dialog_is_supported(static_cast<std::int32_t>(kind));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_dialog_is_open()
{
    auto&& __result = file_dialog_is_open();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_dialog_open_file(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: options, type: optional<struct FileDialogOptions>
    std::optional<gm_structs::FileDialogOptions> options = gm::wire::codec::readOptional<gm_structs::FileDialogOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = file_dialog_open_file(options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_dialog_save_file(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: options, type: optional<struct FileDialogOptions>
    std::optional<gm_structs::FileDialogOptions> options = gm::wire::codec::readOptional<gm_structs::FileDialogOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = file_dialog_save_file(options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_dialog_pick_folder(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: options, type: optional<struct FileDialogOptions>
    std::optional<gm_structs::FileDialogOptions> options = gm::wire::codec::readOptional<gm_structs::FileDialogOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = file_dialog_pick_folder(options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_dialog_save_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: options, type: optional<struct FileDialogOptions>
    std::optional<gm_structs::FileDialogOptions> options = gm::wire::codec::readOptional<gm_structs::FileDialogOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = file_dialog_save_buffer(buffer, offset, size, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__file_dialog_export_file(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: String
    std::string_view source = gm::wire::codec::readValue<std::string_view>(__br);

    // field: options, type: optional<struct FileDialogOptions>
    std::optional<gm_structs::FileDialogOptions> options = gm::wire::codec::readOptional<gm_structs::FileDialogOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = file_dialog_export_file(source, options, callback);
    return static_cast<double>(__result);
}

