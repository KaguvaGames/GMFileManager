// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum FileManagerError
{
    Ok((int)0),
    NotFound((int)-1),
    AlreadyExists((int)-2),
    PermissionDenied((int)-3),
    NotADirectory((int)-4),
    IsADirectory((int)-5),
    NotEmpty((int)-6),
    InvalidArgument((int)-7),
    IoError((int)-8),
    Unsupported((int)-9),
    Cancelled((int)-10),
    Busy((int)-11),
    NoSpace((int)-12),
    BufferTooSmall((int)-13),
    NoActivity((int)-14),
    InvalidRequest((int)-15);

    private final int value;
    private FileManagerError(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static FileManagerError from(int v)
    {
        switch (v)
        {
            case 0:
                return FileManagerError.Ok;
            case -1:
                return FileManagerError.NotFound;
            case -2:
                return FileManagerError.AlreadyExists;
            case -3:
                return FileManagerError.PermissionDenied;
            case -4:
                return FileManagerError.NotADirectory;
            case -5:
                return FileManagerError.IsADirectory;
            case -6:
                return FileManagerError.NotEmpty;
            case -7:
                return FileManagerError.InvalidArgument;
            case -8:
                return FileManagerError.IoError;
            case -9:
                return FileManagerError.Unsupported;
            case -10:
                return FileManagerError.Cancelled;
            case -11:
                return FileManagerError.Busy;
            case -12:
                return FileManagerError.NoSpace;
            case -13:
                return FileManagerError.BufferTooSmall;
            case -14:
                return FileManagerError.NoActivity;
            case -15:
                return FileManagerError.InvalidRequest;
            default:
                return null;
        }
    }
}