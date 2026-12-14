// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum FileManagerType
{
    None((int)0),
    File((int)1),
    Directory((int)2),
    Other((int)3);

    private final int value;
    private FileManagerType(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static FileManagerType from(int v)
    {
        switch (v)
        {
            case 0:
                return FileManagerType.None;
            case 1:
                return FileManagerType.File;
            case 2:
                return FileManagerType.Directory;
            case 3:
                return FileManagerType.Other;
            default:
                return null;
        }
    }
}