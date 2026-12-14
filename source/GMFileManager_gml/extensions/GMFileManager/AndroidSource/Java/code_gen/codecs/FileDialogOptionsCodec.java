// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.records.*;

public final class FileDialogOptionsCodec {
    private FileDialogOptionsCodec()
    {
    }
    public static FileDialogOptions read(ByteBuffer b)
    {
        java.util.Optional<String> title = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_title = GMExtWire.readString(b);
            title = java.util.Optional.of(__opt_title);
        }

        java.util.Optional<String> filters = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_filters = GMExtWire.readString(b);
            filters = java.util.Optional.of(__opt_filters);
        }

        java.util.Optional<String> default_path = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_default_path = GMExtWire.readString(b);
            default_path = java.util.Optional.of(__opt_default_path);
        }

        java.util.Optional<String> default_name = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_default_name = GMExtWire.readString(b);
            default_name = java.util.Optional.of(__opt_default_name);
        }

        java.util.Optional<Boolean> multiple = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_multiple = GMExtWire.readBool(b);
            multiple = java.util.Optional.of(__opt_multiple);
        }

        java.util.Optional<Boolean> persist = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_persist = GMExtWire.readBool(b);
            persist = java.util.Optional.of(__opt_persist);
        }

        return new FileDialogOptions(title, filters, default_path, default_name, multiple, persist);
    }

    public static void write(GMExtWire.IByteWriter b, FileDialogOptions obj)
    {
        GMExtWire.writeBool(b, obj.title() != null && obj.title().isPresent());
        if (obj.title() != null && obj.title().isPresent())
        {
            GMExtWire.writeString(b, obj.title().get());
        }

        GMExtWire.writeBool(b, obj.filters() != null && obj.filters().isPresent());
        if (obj.filters() != null && obj.filters().isPresent())
        {
            GMExtWire.writeString(b, obj.filters().get());
        }

        GMExtWire.writeBool(b, obj.default_path() != null && obj.default_path().isPresent());
        if (obj.default_path() != null && obj.default_path().isPresent())
        {
            GMExtWire.writeString(b, obj.default_path().get());
        }

        GMExtWire.writeBool(b, obj.default_name() != null && obj.default_name().isPresent());
        if (obj.default_name() != null && obj.default_name().isPresent())
        {
            GMExtWire.writeString(b, obj.default_name().get());
        }

        GMExtWire.writeBool(b, obj.multiple() != null && obj.multiple().isPresent());
        if (obj.multiple() != null && obj.multiple().isPresent())
        {
            GMExtWire.writeBool(b, obj.multiple().get());
        }

        GMExtWire.writeBool(b, obj.persist() != null && obj.persist().isPresent());
        if (obj.persist() != null && obj.persist().isPresent())
        {
            GMExtWire.writeBool(b, obj.persist().get());
        }

    }
}