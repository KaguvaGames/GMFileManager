// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class FileManagerResultCodec {
    private FileManagerResultCodec()
    {
    }
    public static FileManagerResult read(ByteBuffer b)
    {
        int request = GMExtWire.readI32(b);

        boolean success = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        double bytes = GMExtWire.readF64(b);

        return new FileManagerResult(request, success, error, message, bytes);
    }

    public static void write(GMExtWire.IByteWriter b, FileManagerResult obj)
    {
        GMExtWire.writeI32(b, obj.request());

        GMExtWire.writeBool(b, obj.success());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeF64(b, obj.bytes());

    }
}