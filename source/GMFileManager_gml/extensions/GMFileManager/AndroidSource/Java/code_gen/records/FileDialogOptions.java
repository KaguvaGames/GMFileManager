// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;

public record FileDialogOptions(java.util.Optional<String> title, java.util.Optional<String> filters, java.util.Optional<String> default_path, java.util.Optional<String> default_name, java.util.Optional<Boolean> multiple, java.util.Optional<Boolean> persist) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 1;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        FileDialogOptionsCodec.write(b, this);
    }
}
