// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum FileDialogKind
{
    Open((int)0),
    OpenMultiple((int)1),
    Save((int)2),
    Folder((int)3),
    SaveBuffer((int)4),
    Export((int)5);

    private final int value;
    private FileDialogKind(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static FileDialogKind from(int v)
    {
        switch (v)
        {
            case 0:
                return FileDialogKind.Open;
            case 1:
                return FileDialogKind.OpenMultiple;
            case 2:
                return FileDialogKind.Save;
            case 3:
                return FileDialogKind.Folder;
            case 4:
                return FileDialogKind.SaveBuffer;
            case 5:
                return FileDialogKind.Export;
            default:
                return null;
        }
    }
}