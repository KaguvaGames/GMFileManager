// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class FileManagerInfoCodec {
    private FileManagerInfoCodec()
    {
    }
    public static FileManagerInfo read(ByteBuffer b)
    {
        int error = GMExtWire.readI32(b);

        boolean exists = GMExtWire.readBool(b);

        int type = GMExtWire.readI32(b);

        boolean is_directory = GMExtWire.readBool(b);

        String name = GMExtWire.readString(b);

        String location = GMExtWire.readString(b);

        double size = GMExtWire.readF64(b);

        double modified = GMExtWire.readF64(b);

        boolean is_hidden = GMExtWire.readBool(b);

        boolean is_readonly = GMExtWire.readBool(b);

        boolean is_symlink = GMExtWire.readBool(b);

        String mime = GMExtWire.readString(b);

        return new FileManagerInfo(error, exists, type, is_directory, name, location, size, modified, is_hidden, is_readonly, is_symlink, mime);
    }

    public static void write(GMExtWire.IByteWriter b, FileManagerInfo obj)
    {
        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeBool(b, obj.exists());

        GMExtWire.writeI32(b, obj.type());

        GMExtWire.writeBool(b, obj.is_directory());

        GMExtWire.writeString(b, obj.name());

        GMExtWire.writeString(b, obj.location());

        GMExtWire.writeF64(b, obj.size());

        GMExtWire.writeF64(b, obj.modified());

        GMExtWire.writeBool(b, obj.is_hidden());

        GMExtWire.writeBool(b, obj.is_readonly());

        GMExtWire.writeBool(b, obj.is_symlink());

        GMExtWire.writeString(b, obj.mime());

    }
}