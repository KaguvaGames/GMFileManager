// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum FileManagerFolder
{
    Home((int)0),
    Documents((int)1),
    Downloads((int)2),
    Pictures((int)3),
    Music((int)4),
    Videos((int)5),
    Desktop((int)6),
    AppData((int)7),
    Cache((int)8),
    Temp((int)9),
    AppExternal((int)10);

    private final int value;
    private FileManagerFolder(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static FileManagerFolder from(int v)
    {
        switch (v)
        {
            case 0:
                return FileManagerFolder.Home;
            case 1:
                return FileManagerFolder.Documents;
            case 2:
                return FileManagerFolder.Downloads;
            case 3:
                return FileManagerFolder.Pictures;
            case 4:
                return FileManagerFolder.Music;
            case 5:
                return FileManagerFolder.Videos;
            case 6:
                return FileManagerFolder.Desktop;
            case 7:
                return FileManagerFolder.AppData;
            case 8:
                return FileManagerFolder.Cache;
            case 9:
                return FileManagerFolder.Temp;
            case 10:
                return FileManagerFolder.AppExternal;
            default:
                return null;
        }
    }
}