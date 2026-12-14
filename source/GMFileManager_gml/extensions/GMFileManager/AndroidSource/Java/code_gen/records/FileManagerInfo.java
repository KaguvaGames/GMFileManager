// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;

public record FileManagerInfo(int error, boolean exists, int type, boolean is_directory, String name, String location, double size, double modified, boolean is_hidden, boolean is_readonly, boolean is_symlink, String mime) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 0;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        FileManagerInfoCodec.write(b, this);
    }
}
