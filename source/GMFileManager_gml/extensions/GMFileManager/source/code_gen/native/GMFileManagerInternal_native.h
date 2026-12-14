// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class FileManagerError : std::int32_t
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
    };

    enum class FileManagerFolder : std::int32_t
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
    };

    enum class FileManagerType : std::int32_t
    {
        None = 0,
        File = 1,
        Directory = 2,
        Other = 3
    };

    enum class FileDialogKind : std::int32_t
    {
        Open = 0,
        OpenMultiple = 1,
        Save = 2,
        Folder = 3,
        SaveBuffer = 4,
        Export = 5
    };

}


namespace gm_structs
{
    struct FileManagerInfo;
    struct FileDialogOptions;
    struct FileDialogResult;
    struct FileManagerResult;
    struct FileManagerListResult;

    struct FileManagerInfo
    {
        std::int32_t error;
        bool exists;
        std::int32_t type;
        bool is_directory;
        std::string name;
        std::string location;
        double size;
        double modified;
        bool is_hidden;
        bool is_readonly;
        bool is_symlink;
        std::string mime;
    };

    struct FileDialogOptions
    {
        std::optional<std::string> title;
        std::optional<std::string> filters;
        std::optional<std::string> default_path;
        std::optional<std::string> default_name;
        std::optional<bool> multiple;
        std::optional<bool> persist;
    };

    struct FileDialogResult
    {
        std::int32_t request;
        bool success;
        bool cancelled;
        std::int32_t error;
        std::string message;
        std::int32_t kind;
        std::vector<std::string> locations;
        std::vector<std::string> names;
        std::string location;
    };

    struct FileManagerResult
    {
        std::int32_t request;
        bool success;
        std::int32_t error;
        std::string message;
        double bytes;
    };

    struct FileManagerListResult
    {
        std::int32_t request;
        bool success;
        std::int32_t error;
        std::string message;
        std::string location;
        std::vector<gm_structs::FileManagerInfo> entries;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::FileManagerInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::FileManagerInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.exists);
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.is_directory);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.location);
        gm::wire::codec::writeValue(_buf, obj.size);
        gm::wire::codec::writeValue(_buf, obj.modified);
        gm::wire::codec::writeValue(_buf, obj.is_hidden);
        gm::wire::codec::writeValue(_buf, obj.is_readonly);
        gm::wire::codec::writeValue(_buf, obj.is_symlink);
        gm::wire::codec::writeValue(_buf, obj.mime);
    }

    template<>
    inline gm_structs::FileManagerInfo readValue<gm_structs::FileManagerInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FileManagerInfo obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.exists = gm::wire::codec::readValue<bool>(_buf);
        obj.type = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.is_directory = gm::wire::codec::readValue<bool>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.location = gm::wire::codec::readValue<std::string>(_buf);
        obj.size = gm::wire::codec::readValue<double>(_buf);
        obj.modified = gm::wire::codec::readValue<double>(_buf);
        obj.is_hidden = gm::wire::codec::readValue<bool>(_buf);
        obj.is_readonly = gm::wire::codec::readValue<bool>(_buf);
        obj.is_symlink = gm::wire::codec::readValue<bool>(_buf);
        obj.mime = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FileDialogOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::FileDialogOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.title);
        gm::wire::codec::writeValue(_buf, obj.filters);
        gm::wire::codec::writeValue(_buf, obj.default_path);
        gm::wire::codec::writeValue(_buf, obj.default_name);
        gm::wire::codec::writeValue(_buf, obj.multiple);
        gm::wire::codec::writeValue(_buf, obj.persist);
    }

    template<>
    inline gm_structs::FileDialogOptions readValue<gm_structs::FileDialogOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FileDialogOptions obj;
        obj.title = gm::wire::codec::readOptional<std::string>(_buf);
        obj.filters = gm::wire::codec::readOptional<std::string>(_buf);
        obj.default_path = gm::wire::codec::readOptional<std::string>(_buf);
        obj.default_name = gm::wire::codec::readOptional<std::string>(_buf);
        obj.multiple = gm::wire::codec::readOptional<bool>(_buf);
        obj.persist = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FileDialogResult>(gm::byteio::IByteWriter& _buf, const gm_structs::FileDialogResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.request);
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.cancelled);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.locations);
        gm::wire::codec::writeValue(_buf, obj.names);
        gm::wire::codec::writeValue(_buf, obj.location);
    }

    template<>
    inline gm_structs::FileDialogResult readValue<gm_structs::FileDialogResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FileDialogResult obj;
        obj.request = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.cancelled = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.kind = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.locations = gm::wire::codec::readVector<std::string>(_buf);
        obj.names = gm::wire::codec::readVector<std::string>(_buf);
        obj.location = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FileManagerResult>(gm::byteio::IByteWriter& _buf, const gm_structs::FileManagerResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.request);
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.bytes);
    }

    template<>
    inline gm_structs::FileManagerResult readValue<gm_structs::FileManagerResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FileManagerResult obj;
        obj.request = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.bytes = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FileManagerListResult>(gm::byteio::IByteWriter& _buf, const gm_structs::FileManagerListResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.request);
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.location);
        gm::wire::codec::writeValue(_buf, obj.entries);
    }

    template<>
    inline gm_structs::FileManagerListResult readValue<gm_structs::FileManagerListResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FileManagerListResult obj;
        obj.request = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.location = gm::wire::codec::readValue<std::string>(_buf);
        obj.entries = gm::wire::codec::readVector<gm_structs::FileManagerInfo>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::FileManagerInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::FileDialogOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::FileDialogResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::FileManagerResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::FileManagerListResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

}

std::string file_manager_get_version();
std::int32_t file_manager_last_error_code();
std::string file_manager_last_error();
void file_manager_shutdown();
std::string file_manager_get_known_folder(std::int32_t folder);
bool file_manager_exists(std::string_view location);
bool file_manager_is_directory(std::string_view location);
double file_manager_get_size(std::string_view location);
gm_structs::FileManagerInfo file_manager_get_info(std::string_view location);
std::int32_t file_manager_list(std::string_view location, const gm::wire::GMFunction& callback);
std::string file_manager_child(std::string_view location, std::string_view name);
std::string file_manager_parent(std::string_view location);
double file_manager_get_free_space(std::string_view location);
std::int32_t file_manager_create_directory(std::string_view location, bool recursive);
std::string file_manager_create_directory_in(std::string_view parent, std::string_view name);
std::string file_manager_create_file_in(std::string_view parent, std::string_view name, std::string_view mime);
std::int32_t file_manager_delete(std::string_view location, bool recursive);
std::int32_t file_manager_copy(std::string_view source, std::string_view destination, bool overwrite);
std::int32_t file_manager_move(std::string_view source, std::string_view destination, bool overwrite);
std::int32_t file_manager_copy_async(std::string_view source, std::string_view destination, bool overwrite, const gm::wire::GMFunction& callback);
std::int32_t file_manager_cancel(std::int32_t request);
double file_manager_read(std::string_view location, gm::wire::GMBuffer buffer, double buffer_offset, double file_offset, double size);
double file_manager_write(std::string_view location, gm::wire::GMBuffer buffer, double buffer_offset, double size, bool append);
std::string file_manager_read_text(std::string_view location);
std::int32_t file_manager_write_text(std::string_view location, std::string_view text, bool append);
std::int32_t file_manager_persisted_count();
std::string file_manager_persisted_get(std::int32_t index);
std::int32_t file_manager_persisted_release(std::string_view location);
bool file_dialog_is_supported(std::int32_t kind);
bool file_dialog_is_open();
std::int32_t file_dialog_open_file(const std::optional<gm_structs::FileDialogOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t file_dialog_save_file(const std::optional<gm_structs::FileDialogOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t file_dialog_pick_folder(const std::optional<gm_structs::FileDialogOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t file_dialog_save_buffer(gm::wire::GMBuffer buffer, double offset, double size, const std::optional<gm_structs::FileDialogOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t file_dialog_export_file(std::string_view source, const std::optional<gm_structs::FileDialogOptions>& options, const gm::wire::GMFunction& callback);
