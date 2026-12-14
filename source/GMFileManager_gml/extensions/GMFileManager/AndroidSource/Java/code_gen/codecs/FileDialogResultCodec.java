// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class FileDialogResultCodec {
    private FileDialogResultCodec()
    {
    }
    public static FileDialogResult read(ByteBuffer b)
    {
        int request = GMExtWire.readI32(b);

        boolean success = GMExtWire.readBool(b);

        boolean cancelled = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        int kind = GMExtWire.readI32(b);

        java.util.List<String> locations = GMExtWire.readList(b, bb -> GMExtWire.readString(bb));

        java.util.List<String> names = GMExtWire.readList(b, bb -> GMExtWire.readString(bb));

        String location = GMExtWire.readString(b);

        return new FileDialogResult(request, success, cancelled, error, message, kind, locations, names, location);
    }

    public static void write(GMExtWire.IByteWriter b, FileDialogResult obj)
    {
        GMExtWire.writeI32(b, obj.request());

        GMExtWire.writeBool(b, obj.success());

        GMExtWire.writeBool(b, obj.cancelled());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeI32(b, obj.kind());

        GMExtWire.writeList(b, obj.locations(), (bb, x) -> GMExtWire.writeString(bb, x));

        GMExtWire.writeList(b, obj.names(), (bb, x) -> GMExtWire.writeString(bb, x));

        GMExtWire.writeString(b, obj.location());

    }
}