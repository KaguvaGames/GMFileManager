// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class FileManagerListResultCodec {
    private FileManagerListResultCodec()
    {
    }
    public static FileManagerListResult read(ByteBuffer b)
    {
        int request = GMExtWire.readI32(b);

        boolean success = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        String location = GMExtWire.readString(b);

        java.util.List<FileManagerInfo> entries = GMExtWire.readList(b, bb -> FileManagerInfoCodec.read(bb));

        return new FileManagerListResult(request, success, error, message, location, entries);
    }

    public static void write(GMExtWire.IByteWriter b, FileManagerListResult obj)
    {
        GMExtWire.writeI32(b, obj.request());

        GMExtWire.writeBool(b, obj.success());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeString(b, obj.location());

        GMExtWire.writeList(b, obj.entries(), (bb, x) -> FileManagerInfoCodec.write(bb, x));

    }
}