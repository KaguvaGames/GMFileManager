package ${YYAndroidPackageName};

import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import android.app.Activity;
import android.content.ContentResolver;
import android.content.Context;
import android.content.Intent;
import android.content.UriPermission;
import android.database.Cursor;
import android.net.Uri;
import android.os.Build;
import android.os.ParcelFileDescriptor;
import android.os.StatFs;
import android.provider.DocumentsContract;
import android.provider.OpenableColumns;
import android.system.Os;
import android.system.StructStatVfs;
import android.util.Log;
import android.webkit.MimeTypeMap;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * GMFileManager for Android.
 *
 * A location is either a path ("/storage/emulated/0/Android/data/<app>/files/save.txt") or a Storage Access Framework
 * URI ("content://..."), which is what the pickers return for places outside the app. Both work with every function.
 * Known folders are the app's own (no permission needed). Places outside the app come from the pickers:
 * file_dialog_pick_folder gives a folder URI the game can list, create in and delete from, and its permission is kept
 * across restarts (file_manager_persisted_*). Results reach GML through extgen callbacks, exactly once per request.
 */
public class GMFileManager extends GMFileManagerInternal {

    private static final String TAG = "GMFileManager";
    private static final String VERSION = "1.0.0";
    private static final int REQUEST_BASE = 0x4D46;      // "MF": onActivityResult reaches every extension
    private static final int CHUNK = 1024 * 1024;

    // ---- errors ------------------------------------------------------------------------------------------------------
    private final Object errorLock = new Object();
    private int lastCode = 0;
    private String lastMessage = "";

    private void clearError() { synchronized (errorLock) { lastCode = 0; lastMessage = ""; } }
    private int fail(int code, String message) { synchronized (errorLock) { lastCode = code; lastMessage = message == null ? "" : message; } return code; }
    private static final class FmException extends Exception {
        final int code;
        FmException(int code, String message) { super(message); this.code = code; }
    }

    private static final int OK = 0, NOT_FOUND = -1, ALREADY_EXISTS = -2, PERMISSION_DENIED = -3, NOT_A_DIRECTORY = -4,
            IS_A_DIRECTORY = -5, NOT_EMPTY = -6, INVALID_ARGUMENT = -7, IO_ERROR = -8, UNSUPPORTED = -9, CANCELLED = -10,
            BUSY = -11, NO_SPACE = -12, BUFFER_TOO_SMALL = -13, NO_ACTIVITY = -14, INVALID_REQUEST = -15;
    private static final int T_NONE = 0, T_FILE = 1, T_DIR = 2;
    private static final int K_OPEN = 0, K_OPEN_MULTIPLE = 1, K_SAVE = 2, K_FOLDER = 3, K_SAVE_BUFFER = 4, K_EXPORT = 5;

    // ---- context -----------------------------------------------------------------------------------------------------
    private static Activity activity() { return RunnerActivity.CurrentActivity; }
    private static Context context() {
        Activity a = activity();
        if (a != null) return a.getApplicationContext();
        return null;
    }
    private static ContentResolver resolver() { Context c = context(); return c == null ? null : c.getContentResolver(); }

    private static boolean isUri(String s) { return s != null && s.startsWith("content://"); }
    private static String normalize(String s) {
        if (s == null) return "";
        if (s.startsWith("file://")) s = Uri.parse(s).getPath();
        return s == null ? "" : s;
    }
    private static String withSlash(String s) { return s.isEmpty() || s.endsWith("/") ? s : s + "/"; }
    private static boolean validName(String n) { return n != null && !n.isEmpty() && !n.equals(".") && !n.equals("..") && n.indexOf('/') < 0 && n.indexOf('\\') < 0; }

    private static String mimeFor(String name) {
        int dot = name.lastIndexOf('.');
        if (dot < 0) return "application/octet-stream";
        String m = MimeTypeMap.getSingleton().getMimeTypeFromExtension(name.substring(dot + 1).toLowerCase(Locale.ROOT));
        return m != null ? m : "application/octet-stream";
    }

    // ---- requests ----------------------------------------------------------------------------------------------------
    private final AtomicInteger nextRequest = new AtomicInteger(1);
    private final ExecutorService workers = Executors.newCachedThreadPool(r -> { Thread t = new Thread(r, "GMFileManager"); t.setDaemon(true); return t; });
    private static final class Job { final AtomicBoolean cancel = new AtomicBoolean(false); volatile boolean done; }
    private final Map<Integer, Job> jobs = new ConcurrentHashMap<>();

    // =================================================================================================================
    // Library
    // =================================================================================================================

    @Override public String file_manager_get_version() { return "GMFileManager " + VERSION + " (android)"; }
    @Override public int file_manager_last_error_code() { synchronized (errorLock) { return lastCode; } }
    @Override public String file_manager_last_error() { synchronized (errorLock) { return lastMessage; } }

    @Override
    public void file_manager_shutdown() {
        PickerRequest d;
        synchronized (dialogLock) { d = dialog; }
        if (d != null) finishDialog(d, dialogOutcome(d, CANCELLED, "the extension shut down"));
        for (Job j : jobs.values()) j.cancel.set(true);
    }

    // =================================================================================================================
    // Information
    // =================================================================================================================

    @Override
    public String file_manager_get_known_folder(int folder) {
        clearError();
        if (folder < 0 || folder > 10) { fail(INVALID_ARGUMENT, "unknown FileManagerFolder " + folder); return ""; }
        Context c = context();
        if (c == null) { fail(NO_ACTIVITY, "no Android context yet"); return ""; }
        File f = null;
        switch (folder) {
            case 0: f = c.getFilesDir().getParentFile(); break;                                    // Home: the app's data folder
            case 1: f = c.getExternalFilesDir(android.os.Environment.DIRECTORY_DOCUMENTS); break;  // the app's own, no permission
            case 2: f = c.getExternalFilesDir(android.os.Environment.DIRECTORY_DOWNLOADS); break;
            case 3: f = c.getExternalFilesDir(android.os.Environment.DIRECTORY_PICTURES); break;
            case 4: f = c.getExternalFilesDir(android.os.Environment.DIRECTORY_MUSIC); break;
            case 5: f = c.getExternalFilesDir(android.os.Environment.DIRECTORY_MOVIES); break;
            case 6: fail(UNSUPPORTED, "no desktop on Android"); return "";
            case 7: f = c.getFilesDir(); break;
            case 8: f = c.getCacheDir(); break;
            case 9: f = new File(c.getCacheDir(), "tmp"); break;
            case 10: f = c.getExternalFilesDir(null); break;
        }
        if (f == null) { fail(UNSUPPORTED, "the folder is not available (no external storage?)"); return ""; }
        if (!f.exists()) f.mkdirs();
        return withSlash(f.getAbsolutePath());
    }

    /** Everything about one location; error NotFound when it doesn't exist. */
    private FileManagerInfo info(String location) {
        String loc = normalize(location);
        if (loc.isEmpty()) return new FileManagerInfo(INVALID_ARGUMENT, false, T_NONE, false, "", loc, 0, 0, false, false, false, "");
        if (isUri(loc)) return uriInfo(Uri.parse(loc), loc);
        File f = new File(loc);
        String name = f.getName();
        if (!f.exists()) return new FileManagerInfo(NOT_FOUND, false, T_NONE, false, name, loc, 0, 0, false, false, false, "");
        boolean dir = f.isDirectory();
        boolean link = false;
        try { link = !f.getCanonicalPath().equals(f.getAbsolutePath()) && java.nio.file.Files.isSymbolicLink(f.toPath()); } catch (Throwable ignored) { }
        return new FileManagerInfo(OK, true, dir ? T_DIR : T_FILE, dir, name, loc, dir ? 0 : f.length(), Math.floor(f.lastModified() / 1000.0),
                name.startsWith("."), !f.canWrite(), link, dir ? "" : mimeFor(name));
    }

    private static final String[] DOC_COLUMNS = { DocumentsContract.Document.COLUMN_DOCUMENT_ID, DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE, DocumentsContract.Document.COLUMN_SIZE, DocumentsContract.Document.COLUMN_LAST_MODIFIED,
            DocumentsContract.Document.COLUMN_FLAGS };

    private FileManagerInfo uriInfo(Uri uri, String loc) {
        ContentResolver cr = resolver();
        if (cr == null) return new FileManagerInfo(NO_ACTIVITY, false, T_NONE, false, "", loc, 0, 0, false, false, false, "");
        boolean doc = DocumentsContract.isDocumentUri(context(), uri);
        try (Cursor c = cr.query(uri, doc ? DOC_COLUMNS : null, null, null, null)) {
            if (c == null || !c.moveToFirst()) return new FileManagerInfo(NOT_FOUND, false, T_NONE, false, "", loc, 0, 0, false, false, false, "");
            return rowInfo(c, loc, doc);
        } catch (SecurityException e) {
            return new FileManagerInfo(PERMISSION_DENIED, false, T_NONE, false, "", loc, 0, 0, false, false, false, "");
        } catch (Exception e) {
            // a deleted document throws (FileNotFoundException inside IllegalArgumentException) on most providers
            return new FileManagerInfo(NOT_FOUND, false, T_NONE, false, "", loc, 0, 0, false, false, false, "");
        }
    }

    private static FileManagerInfo rowInfo(Cursor c, String loc, boolean doc) {
        int iName = c.getColumnIndex(doc ? DocumentsContract.Document.COLUMN_DISPLAY_NAME : OpenableColumns.DISPLAY_NAME);
        int iSize = c.getColumnIndex(doc ? DocumentsContract.Document.COLUMN_SIZE : OpenableColumns.SIZE);
        int iMime = c.getColumnIndex(DocumentsContract.Document.COLUMN_MIME_TYPE);
        int iMod = c.getColumnIndex(DocumentsContract.Document.COLUMN_LAST_MODIFIED);
        int iFlags = c.getColumnIndex(DocumentsContract.Document.COLUMN_FLAGS);
        String name = iName >= 0 && !c.isNull(iName) ? c.getString(iName) : "";
        String mime = iMime >= 0 && !c.isNull(iMime) ? c.getString(iMime) : mimeFor(name);
        boolean dir = DocumentsContract.Document.MIME_TYPE_DIR.equals(mime);
        double size = iSize >= 0 && !c.isNull(iSize) ? c.getLong(iSize) : 0;
        double mod = iMod >= 0 && !c.isNull(iMod) ? Math.floor(c.getLong(iMod) / 1000.0) : 0;
        int flags = iFlags >= 0 && !c.isNull(iFlags) ? c.getInt(iFlags) : 0;
        boolean readonly = dir ? (flags & DocumentsContract.Document.FLAG_DIR_SUPPORTS_CREATE) == 0 : (flags & DocumentsContract.Document.FLAG_SUPPORTS_WRITE) == 0;
        if (!doc) readonly = false;
        return new FileManagerInfo(OK, true, dir ? T_DIR : T_FILE, dir, name, loc, dir ? 0 : size, mod, name.startsWith("."), readonly, false, dir ? "" : mime);
    }

    @Override
    public boolean file_manager_exists(String location) {
        clearError();
        FileManagerInfo i = info(location);
        if (i.error() != OK && i.error() != NOT_FOUND) fail(i.error(), "can't check \"" + location + "\"");
        return i.exists();
    }

    @Override
    public boolean file_manager_is_directory(String location) {
        clearError();
        FileManagerInfo i = info(location);
        if (i.error() != OK && i.error() != NOT_FOUND) fail(i.error(), "can't check \"" + location + "\"");
        return i.exists() && i.is_directory();
    }

    @Override
    public double file_manager_get_size(String location) {
        clearError();
        FileManagerInfo i = info(location);
        if (i.error() != OK) return fail(i.error(), errName(i.error()) + ": \"" + location + "\"");
        if (i.is_directory()) return fail(IS_A_DIRECTORY, "\"" + location + "\" is a folder");
        return i.size();
    }

    @Override
    public FileManagerInfo file_manager_get_info(String location) {
        clearError();
        FileManagerInfo i = info(location);
        if (i.error() != OK) fail(i.error(), errName(i.error()) + ": \"" + location + "\"");
        return i;
    }

    private static String errName(int e) {
        switch (e) {
            case NOT_FOUND: return "NotFound"; case PERMISSION_DENIED: return "PermissionDenied"; case INVALID_ARGUMENT: return "InvalidArgument";
            case NO_ACTIVITY: return "NoActivity"; default: return "Error " + e;
        }
    }

    /** The children of a folder (path or folder URI). */
    private List<FileManagerInfo> listEntries(String location, AtomicBoolean cancel) throws FmException {
        String loc = normalize(location);
        if (loc.isEmpty()) throw new FmException(INVALID_ARGUMENT, "empty location");
        List<FileManagerInfo> out = new ArrayList<>();
        if (!isUri(loc)) {
            File f = new File(loc);
            if (!f.exists()) throw new FmException(NOT_FOUND, "\"" + loc + "\" does not exist");
            if (!f.isDirectory()) throw new FmException(NOT_A_DIRECTORY, "\"" + loc + "\" is not a folder");
            File[] kids = f.listFiles();
            if (kids == null) throw new FmException(PERMISSION_DENIED, "can't list \"" + loc + "\"");
            String base = withSlash(loc);
            for (File k : kids) {
                if (cancel != null && cancel.get()) throw new FmException(CANCELLED, "cancelled");
                out.add(info(base + k.getName()));
            }
            return out;
        }
        Uri uri = Uri.parse(loc);
        FileManagerInfo self = uriInfo(uri, loc);
        if (!self.exists()) throw new FmException(self.error() == OK ? NOT_FOUND : self.error(), "\"" + loc + "\" can't be opened");
        if (!self.is_directory()) throw new FmException(NOT_A_DIRECTORY, "\"" + loc + "\" is not a folder");
        Uri tree = treeOf(uri);
        if (tree == null) throw new FmException(UNSUPPORTED, "only folders picked with file_dialog_pick_folder can be listed");
        Uri kidsUri = DocumentsContract.buildChildDocumentsUriUsingTree(tree, DocumentsContract.getDocumentId(uri));
        try (Cursor c = resolver().query(kidsUri, DOC_COLUMNS, null, null, null)) {
            if (c == null) throw new FmException(IO_ERROR, "the provider gave no list");
            int iId = c.getColumnIndex(DocumentsContract.Document.COLUMN_DOCUMENT_ID);
            while (c.moveToNext()) {
                if (cancel != null && cancel.get()) throw new FmException(CANCELLED, "cancelled");
                Uri kid = DocumentsContract.buildDocumentUriUsingTree(tree, c.getString(iId));
                out.add(rowInfo(c, kid.toString(), true));
            }
        } catch (SecurityException e) {
            throw new FmException(PERMISSION_DENIED, "no permission for \"" + loc + "\" (pick it again)");
        }
        return out;
    }

    /** The tree a document URI belongs to (null when it isn't inside a picked folder). */
    private static Uri treeOf(Uri uri) {
        try {
            String treeId = DocumentsContract.getTreeDocumentId(uri);
            return DocumentsContract.buildTreeDocumentUri(uri.getAuthority(), treeId);
        } catch (Exception e) {
            return null;
        }
    }

    @Override
    public int file_manager_list(String location, GMFunction callback) {
        clearError();
        if (callback == null) return fail(INVALID_ARGUMENT, "no callback");
        final int id = nextRequest.getAndIncrement();
        final Job job = new Job();
        jobs.put(id, job);
        workers.execute(() -> {
            int error = OK;
            String message = "";
            List<FileManagerInfo> entries = Collections.emptyList();
            try { entries = listEntries(location, job.cancel); }
            catch (FmException e) { error = e.code; message = e.getMessage(); }
            catch (Exception e) { error = IO_ERROR; message = String.valueOf(e.getMessage()); }
            job.done = true;
            jobs.remove(id);
            callback.call(new FileManagerListResult(id, error == OK, error, message, normalize(location), error == OK ? entries : Collections.emptyList()));
        });
        return id;
    }

    /** A named child of a folder: a path, or for a folder URI the child's URI when it exists. */
    private String childOf(String location, String name) {
        String loc = normalize(location);
        if (!isUri(loc)) return loc.isEmpty() ? name : withSlash(loc) + name;
        Uri uri = Uri.parse(loc);
        Uri tree = treeOf(uri);
        if (tree == null) return null;
        Uri kidsUri = DocumentsContract.buildChildDocumentsUriUsingTree(tree, DocumentsContract.getDocumentId(uri));
        try (Cursor c = resolver().query(kidsUri, new String[] { DocumentsContract.Document.COLUMN_DOCUMENT_ID, DocumentsContract.Document.COLUMN_DISPLAY_NAME }, null, null, null)) {
            while (c != null && c.moveToNext()) {
                if (name.equals(c.getString(1))) return DocumentsContract.buildDocumentUriUsingTree(tree, c.getString(0)).toString();
            }
        } catch (Exception ignored) { }
        return null;
    }

    @Override
    public String file_manager_child(String location, String name) {
        clearError();
        if (!validName(name)) { fail(INVALID_ARGUMENT, "bad name \"" + name + "\""); return ""; }
        String c = childOf(location, name);
        if (c == null) { fail(NOT_FOUND, "\"" + name + "\" is not in \"" + location + "\""); return ""; }
        return c;
    }

    @Override
    public String file_manager_parent(String location) {
        clearError();
        String loc = normalize(location);
        if (isUri(loc)) {
            Uri uri = Uri.parse(loc);
            Uri tree = treeOf(uri);
            try {
                if (tree != null && Build.VERSION.SDK_INT >= 26) {
                    DocumentsContract.Path p = DocumentsContract.findDocumentPath(resolver(), uri);
                    List<String> ids = p == null ? null : p.getPath();
                    if (ids != null && ids.size() >= 2 && !DocumentsContract.getDocumentId(uri).equals(DocumentsContract.getTreeDocumentId(uri)))
                        return DocumentsContract.buildDocumentUriUsingTree(tree, ids.get(ids.size() - 2)).toString();
                }
            } catch (Exception ignored) { }
            fail(NOT_FOUND, "no parent for \"" + location + "\" (the top of a picked folder has none)");
            return "";
        }
        while (loc.length() > 1 && loc.endsWith("/")) loc = loc.substring(0, loc.length() - 1);
        int i = loc.lastIndexOf('/');
        if (loc.isEmpty() || i < 0 || loc.equals("/")) { fail(NOT_FOUND, "no parent for \"" + location + "\""); return ""; }
        return loc.substring(0, i + 1);
    }

    @Override
    public double file_manager_get_free_space(String location) {
        clearError();
        String loc = normalize(location);
        try {
            if (isUri(loc)) {
                try (ParcelFileDescriptor pfd = resolver().openFileDescriptor(Uri.parse(loc), "r")) {
                    StructStatVfs st = Os.fstatvfs(pfd.getFileDescriptor());
                    return (double) st.f_bavail * st.f_bsize;
                } catch (Exception e) {
                    return fail(UNSUPPORTED, "the provider doesn't tell the free space of \"" + loc + "\"");
                }
            }
            File f = new File(loc);
            if (!f.exists()) return fail(NOT_FOUND, "\"" + loc + "\" does not exist");
            return (double) new StatFs(f.getAbsolutePath()).getAvailableBytes();
        } catch (Exception e) {
            return fail(IO_ERROR, String.valueOf(e.getMessage()));
        }
    }

    // =================================================================================================================
    // Changing files and folders
    // =================================================================================================================

    @Override
    public int file_manager_create_directory(String location, boolean recursive) {
        clearError();
        String loc = normalize(location);
        if (loc.isEmpty()) return fail(INVALID_ARGUMENT, "empty location");
        if (isUri(loc)) return fail(INVALID_ARGUMENT, "not a path: \"" + loc + "\" (use file_manager_create_directory_in)");
        File f = new File(loc);
        if (f.exists()) return f.isDirectory() ? OK : fail(ALREADY_EXISTS, "a file named \"" + loc + "\" exists");
        File p = f.getParentFile();
        if (!recursive && (p == null || !p.exists())) return fail(NOT_FOUND, "the folder of \"" + loc + "\" does not exist");
        if (!recursive && !p.isDirectory()) return fail(NOT_A_DIRECTORY, "\"" + p + "\" is not a folder");
        boolean made = recursive ? f.mkdirs() : f.mkdir();
        if (!made && !f.isDirectory()) return fail(PERMISSION_DENIED, "can't create folder \"" + loc + "\"");
        return OK;
    }

    private String createIn(String parent, String name, String mime, boolean dir) {
        clearError();
        if (!validName(name)) { fail(INVALID_ARGUMENT, "bad name \"" + name + "\""); return ""; }
        FileManagerInfo p = info(parent);
        if (!p.exists() || !p.is_directory()) { fail(p.exists() ? NOT_A_DIRECTORY : (p.error() == OK ? NOT_FOUND : p.error()), "no folder \"" + parent + "\""); return ""; }
        String existing = childOf(parent, name);
        if (existing != null) {
            FileManagerInfo e = info(existing);
            if (e.exists()) {
                if (e.is_directory() != dir) { fail(e.is_directory() ? IS_A_DIRECTORY : ALREADY_EXISTS, "\"" + name + "\" exists as a " + (e.is_directory() ? "folder" : "file")); return ""; }
                return existing;
            }
        }
        String loc = normalize(parent);
        if (!isUri(loc)) {
            File f = new File(withSlash(loc) + name);
            try {
                boolean ok = dir ? f.mkdir() : f.createNewFile();
                if (!ok && !f.exists()) { fail(PERMISSION_DENIED, "can't create \"" + f + "\""); return ""; }
            } catch (IOException e) { fail(IO_ERROR, String.valueOf(e.getMessage())); return ""; }
            return f.getAbsolutePath();
        }
        try {
            String type = dir ? DocumentsContract.Document.MIME_TYPE_DIR : (mime != null && !mime.isEmpty() ? mime : mimeFor(name));
            Uri made = DocumentsContract.createDocument(resolver(), Uri.parse(loc), type, name);
            if (made == null) { fail(PERMISSION_DENIED, "the provider refused to create \"" + name + "\""); return ""; }
            return made.toString();
        } catch (SecurityException e) { fail(PERMISSION_DENIED, "no permission for \"" + parent + "\""); return ""; }
        catch (Exception e) { fail(IO_ERROR, String.valueOf(e.getMessage())); return ""; }
    }

    @Override public String file_manager_create_directory_in(String parent, String name) { return createIn(parent, name, null, true); }
    @Override public String file_manager_create_file_in(String parent, String name, String mime) { return createIn(parent, name, mime, false); }

    private static void deleteTree(File f) throws FmException {
        File[] kids = f.isDirectory() ? f.listFiles() : null;
        if (kids != null) for (File k : kids) deleteTree(k);
        if (!f.delete() && f.exists()) throw new FmException(PERMISSION_DENIED, "can't delete \"" + f + "\"");
    }

    @Override
    public int file_manager_delete(String location, boolean recursive) {
        clearError();
        String loc = normalize(location);
        if (loc.isEmpty()) return fail(INVALID_ARGUMENT, "empty location");
        try {
            if (isUri(loc)) {
                Uri uri = Uri.parse(loc);
                FileManagerInfo i = uriInfo(uri, loc);
                if (!i.exists()) return fail(i.error() == OK ? NOT_FOUND : i.error(), "\"" + loc + "\" does not exist");
                if (i.is_directory() && !recursive && !listEntries(loc, null).isEmpty()) return fail(NOT_EMPTY, "\"" + loc + "\" is not empty");
                if (!DocumentsContract.deleteDocument(resolver(), uri)) return fail(PERMISSION_DENIED, "the provider refused to delete \"" + loc + "\"");
                return OK;
            }
            File f = new File(loc);
            if (!f.exists()) return fail(NOT_FOUND, "\"" + loc + "\" does not exist");
            if (f.getParentFile() == null) return fail(PERMISSION_DENIED, "won't delete a root");
            if (f.isDirectory()) {
                File[] kids = f.listFiles();
                if (kids != null && kids.length > 0 && !recursive) return fail(NOT_EMPTY, "\"" + loc + "\" is not empty");
            }
            deleteTree(f);
            return OK;
        } catch (FmException e) { return fail(e.code, e.getMessage()); }
        catch (SecurityException e) { return fail(PERMISSION_DENIED, "no permission for \"" + loc + "\""); }
        catch (Exception e) { return fail(IO_ERROR, String.valueOf(e.getMessage())); }
    }

    private InputStream openIn(String loc) throws FmException {
        try {
            if (isUri(loc)) {
                InputStream in = resolver().openInputStream(Uri.parse(loc));
                if (in == null) throw new FmException(IO_ERROR, "can't open \"" + loc + "\"");
                return in;
            }
            return new FileInputStream(loc);
        } catch (FileNotFoundException e) { throw new FmException(NOT_FOUND, "\"" + loc + "\" can't be opened"); }
        catch (SecurityException e) { throw new FmException(PERMISSION_DENIED, "no permission for \"" + loc + "\""); }
    }

    private OutputStream openOut(String loc, boolean append) throws FmException {
        try {
            if (isUri(loc)) {
                OutputStream out = resolver().openOutputStream(Uri.parse(loc), append ? "wa" : "wt");
                if (out == null) throw new FmException(IO_ERROR, "can't open \"" + loc + "\" for writing");
                return out;
            }
            return new FileOutputStream(loc, append);
        } catch (FileNotFoundException e) { throw new FmException(NOT_FOUND, "\"" + loc + "\" can't be opened for writing"); }
        catch (SecurityException e) { throw new FmException(PERMISSION_DENIED, "no permission to write \"" + loc + "\""); }
    }

    /** Copies one file (stream to stream); returns the bytes copied. */
    private long copyFile(String src, String dst, AtomicBoolean cancel) throws FmException {
        long done = 0;
        try (InputStream in = openIn(src); OutputStream out = openOut(dst, false)) {
            byte[] buf = new byte[CHUNK];
            int n;
            while ((n = in.read(buf)) > 0) {
                if (cancel != null && cancel.get()) throw new FmException(CANCELLED, "cancelled");
                out.write(buf, 0, n);
                done += n;
            }
        } catch (IOException e) {
            throw new FmException(e.getMessage() != null && e.getMessage().contains("ENOSPC") ? NO_SPACE : IO_ERROR, String.valueOf(e.getMessage()));
        }
        return done;
    }

    private static boolean inside(File a, File b) throws IOException {
        String ca = a.getCanonicalPath(), cb = b.getCanonicalPath();
        return ca.equals(cb) || ca.startsWith(cb.endsWith("/") ? cb : cb + "/");
    }

    private long copyTree(File src, File dst, boolean overwrite, AtomicBoolean cancel, int depth) throws FmException {
        if (depth > 256) throw new FmException(IO_ERROR, "folders nested too deep");
        if (cancel != null && cancel.get()) throw new FmException(CANCELLED, "cancelled");
        if (src.isDirectory()) {
            if (!dst.exists() && !dst.mkdir()) throw new FmException(PERMISSION_DENIED, "can't create \"" + dst + "\"");
            long total = 0;
            File[] kids = src.listFiles();
            if (kids != null) for (File k : kids) total += copyTree(k, new File(dst, k.getName()), overwrite, cancel, depth + 1);
            return total;
        }
        if (dst.exists() && !overwrite) throw new FmException(ALREADY_EXISTS, "\"" + dst + "\" exists");
        long n = copyFile(src.getAbsolutePath(), dst.getAbsolutePath(), cancel);
        dst.setLastModified(src.lastModified());
        return n;
    }

    /** copy for both kinds of location; returns bytes, throws FmException. A cancelled copy leaves no file. */
    private long copyAny(String source, String destination, boolean overwrite, AtomicBoolean cancel) throws FmException {
        String src = normalize(source), dst = normalize(destination);
        if (src.isEmpty() || dst.isEmpty()) throw new FmException(INVALID_ARGUMENT, "empty location");
        FileManagerInfo s = info(src);
        if (!s.exists()) throw new FmException(s.error() == OK ? NOT_FOUND : s.error(), "\"" + src + "\" does not exist");
        FileManagerInfo d = info(dst);
        if (d.exists() && !overwrite) throw new FmException(ALREADY_EXISTS, "\"" + dst + "\" exists");
        if (d.exists() && d.is_directory() != s.is_directory()) throw new FmException(d.is_directory() ? IS_A_DIRECTORY : NOT_A_DIRECTORY, "\"" + dst + "\" is a " + (d.is_directory() ? "folder" : "file"));
        if (s.is_directory()) {
            if (isUri(src) || isUri(dst)) throw new FmException(UNSUPPORTED, "folders can only be copied between paths; copy the files one by one");
            try { if (inside(new File(dst), new File(src))) throw new FmException(INVALID_ARGUMENT, "can't copy \"" + src + "\" into itself"); }
            catch (IOException e) { throw new FmException(IO_ERROR, String.valueOf(e.getMessage())); }
            File pd = new File(dst).getParentFile();
            if (pd == null || !pd.isDirectory()) throw new FmException(NOT_FOUND, "the folder of \"" + dst + "\" does not exist");
            return copyTree(new File(src), new File(dst), overwrite, cancel, 0);
        }
        if (isUri(dst) && !d.exists()) throw new FmException(NOT_FOUND, "\"" + dst + "\" does not exist (make it with file_manager_create_file_in)");
        if (!isUri(dst)) {
            File pd = new File(dst).getParentFile();
            if (pd == null || !pd.exists()) throw new FmException(NOT_FOUND, "the folder of \"" + dst + "\" does not exist");
        }
        try {
            long n = copyFile(src, dst, cancel);
            if (!isUri(src) && !isUri(dst)) new File(dst).setLastModified(new File(src).lastModified());
            return n;
        } catch (FmException e) {
            if (e.code == CANCELLED && !d.exists()) {
                if (isUri(dst)) { try { DocumentsContract.deleteDocument(resolver(), Uri.parse(dst)); } catch (Exception ignored) { } }
                else new File(dst).delete();
            }
            throw e;
        }
    }

    @Override
    public int file_manager_copy(String source, String destination, boolean overwrite) {
        clearError();
        try { copyAny(source, destination, overwrite, null); return OK; }
        catch (FmException e) { return fail(e.code, e.getMessage()); }
    }

    @Override
    public int file_manager_move(String source, String destination, boolean overwrite) {
        clearError();
        String src = normalize(source), dst = normalize(destination);
        if (src.isEmpty() || dst.isEmpty()) return fail(INVALID_ARGUMENT, "empty location");
        if (!isUri(src) && !isUri(dst)) {
            File s = new File(src), d = new File(dst);
            if (!s.exists()) return fail(NOT_FOUND, "\"" + src + "\" does not exist");
            try { if (inside(d, s) && !s.getCanonicalPath().equals(d.getCanonicalPath())) return fail(INVALID_ARGUMENT, "can't move \"" + src + "\" into itself"); }
            catch (IOException e) { return fail(IO_ERROR, String.valueOf(e.getMessage())); }
            if (d.exists()) {
                if (!overwrite) return fail(ALREADY_EXISTS, "\"" + dst + "\" exists");
                if (d.isDirectory() != s.isDirectory()) return fail(d.isDirectory() ? IS_A_DIRECTORY : NOT_A_DIRECTORY, "\"" + dst + "\" is of the other kind");
                try { deleteTree(d); } catch (FmException e) { return fail(e.code, e.getMessage()); }
            }
            File pd = d.getParentFile();
            if (pd == null || !pd.exists()) return fail(NOT_FOUND, "the folder of \"" + dst + "\" does not exist");
            if (s.renameTo(d)) return OK;
        }
        // another device or a URI: copy, then delete the source
        try {
            copyAny(src, dst, overwrite, null);
        } catch (FmException e) { return fail(e.code, e.getMessage()); }
        int r = file_manager_delete(src, true);
        return r == OK ? OK : r;
    }

    @Override
    public int file_manager_copy_async(String source, String destination, boolean overwrite, GMFunction callback) {
        clearError();
        if (callback == null) return fail(INVALID_ARGUMENT, "no callback");
        final int id = nextRequest.getAndIncrement();
        final Job job = new Job();
        jobs.put(id, job);
        workers.execute(() -> {
            int error = OK;
            String message = "";
            long bytes = 0;
            try { bytes = copyAny(source, destination, overwrite, job.cancel); }
            catch (FmException e) { error = e.code; message = e.getMessage(); }
            catch (Exception e) { error = IO_ERROR; message = String.valueOf(e.getMessage()); }
            job.done = true;
            jobs.remove(id);
            callback.call(new FileManagerResult(id, error == OK, error, message, error == OK ? bytes : 0));
        });
        return id;
    }

    @Override
    public int file_manager_cancel(int request) {
        clearError();
        Job j = jobs.get(request);
        if (j == null || j.done) return fail(INVALID_REQUEST, "no running request " + request);
        j.cancel.set(true);
        return OK;
    }

    // =================================================================================================================
    // Reading and writing
    // =================================================================================================================

    @Override
    public double file_manager_read(String location, ByteBuffer buffer, double buffer_offset, double file_offset, double size) {
        clearError();
        double len = buffer == null ? 0 : buffer.capacity();
        if (buffer == null || buffer_offset < 0 || buffer_offset > len || file_offset < 0) return fail(INVALID_ARGUMENT, "bad buffer_offset / file_offset");
        String loc = normalize(location);
        FileManagerInfo i = info(loc);
        if (!i.exists()) return fail(i.error() == OK ? NOT_FOUND : i.error(), "\"" + loc + "\" does not exist");
        if (i.is_directory()) return fail(IS_A_DIRECTORY, "\"" + loc + "\" is a folder");
        double total = i.size();
        if (file_offset > total) file_offset = total;
        double rest = total - file_offset;
        double want = size < 0 ? rest : Math.min(size, rest);
        double cap = len - buffer_offset;
        if (want > cap) return fail(BUFFER_TOO_SMALL, "the buffer has room for " + (long) cap + " bytes, " + (long) want + " to read");
        try (InputStream in = openIn(loc)) {
            long skip = (long) file_offset;
            while (skip > 0) { long s = in.skip(skip); if (s <= 0) break; skip -= s; }
            byte[] tmp = new byte[(int) Math.min(CHUNK, Math.max(1, want))];
            int pos = (int) buffer_offset;
            long done = 0;
            while (done < want) {
                int n = in.read(tmp, 0, (int) Math.min(tmp.length, want - done));
                if (n <= 0) break;
                for (int k = 0; k < n; k++) buffer.put(pos + (int) done + k, tmp[k]);
                done += n;
            }
            return done;
        } catch (FmException e) { return fail(e.code, e.getMessage()); }
        catch (IOException e) { return fail(IO_ERROR, String.valueOf(e.getMessage())); }
    }

    private double writeBytes(String location, byte[] data, int off, int count, boolean append) {
        String loc = normalize(location);
        if (loc.isEmpty()) return fail(INVALID_ARGUMENT, "empty location");
        FileManagerInfo i = info(loc);
        if (i.exists() && i.is_directory()) return fail(IS_A_DIRECTORY, "\"" + loc + "\" is a folder");
        if (isUri(loc) && !i.exists()) return fail(NOT_FOUND, "\"" + loc + "\" does not exist (make it with file_manager_create_file_in)");
        if (!isUri(loc)) {
            File p = new File(loc).getParentFile();
            if (p == null || !p.exists()) return fail(NOT_FOUND, "the folder of \"" + loc + "\" does not exist");
            if (!p.isDirectory()) return fail(NOT_A_DIRECTORY, "\"" + p + "\" is not a folder");
        }
        try (OutputStream out = openOut(loc, append)) {
            out.write(data, off, count);
            return count;
        } catch (FmException e) { return fail(e.code, e.getMessage()); }
        catch (IOException e) { return fail(e.getMessage() != null && e.getMessage().contains("ENOSPC") ? NO_SPACE : IO_ERROR, String.valueOf(e.getMessage())); }
    }

    private static byte[] copyOut(ByteBuffer b, int off, int count) {
        byte[] data = new byte[count];
        for (int k = 0; k < count; k++) data[k] = b.get(off + k);
        return data;
    }

    @Override
    public double file_manager_write(String location, ByteBuffer buffer, double buffer_offset, double size, boolean append) {
        clearError();
        double len = buffer == null ? 0 : buffer.capacity();
        if (size < 0) size = len - buffer_offset;
        if (buffer == null || buffer_offset < 0 || size < 0 || buffer_offset + size > len)
            return fail(INVALID_ARGUMENT, "the range is outside the buffer (" + (long) len + " bytes)");
        return writeBytes(location, copyOut(buffer, (int) buffer_offset, (int) size), 0, (int) size, append);
    }

    @Override
    public String file_manager_read_text(String location) {
        clearError();
        String loc = normalize(location);
        FileManagerInfo i = info(loc);
        if (!i.exists()) { fail(i.error() == OK ? NOT_FOUND : i.error(), "\"" + loc + "\" does not exist"); return ""; }
        if (i.is_directory()) { fail(IS_A_DIRECTORY, "\"" + loc + "\" is a folder"); return ""; }
        try (InputStream in = openIn(loc)) {
            java.io.ByteArrayOutputStream all = new java.io.ByteArrayOutputStream();
            byte[] tmp = new byte[64 * 1024];
            int n;
            while ((n = in.read(tmp)) > 0) all.write(tmp, 0, n);
            byte[] b = all.toByteArray();
            int start = b.length >= 3 && (b[0] & 0xFF) == 0xEF && (b[1] & 0xFF) == 0xBB && (b[2] & 0xFF) == 0xBF ? 3 : 0;
            int end = start;
            while (end < b.length && b[end] != 0) end++;   // GameMaker strings end at the first NUL
            return new String(b, start, end - start, StandardCharsets.UTF_8);
        } catch (FmException e) { fail(e.code, e.getMessage()); return ""; }
        catch (IOException e) { fail(IO_ERROR, String.valueOf(e.getMessage())); return ""; }
    }

    @Override
    public int file_manager_write_text(String location, String text, boolean append) {
        clearError();
        byte[] b = (text == null ? "" : text).getBytes(StandardCharsets.UTF_8);
        double r = writeBytes(location, b, 0, b.length, append);
        return r < 0 ? (int) r : OK;
    }

    // =================================================================================================================
    // Kept access (persisted URI permissions)
    // =================================================================================================================

    /** The location a kept permission stands for: a folder's top document, or the file itself. */
    private static String persistedLocation(Uri u) {
        try {
            if (Build.VERSION.SDK_INT >= 24 && DocumentsContract.isTreeUri(u)) return DocumentsContract.buildDocumentUriUsingTree(u, DocumentsContract.getTreeDocumentId(u)).toString();
        } catch (Exception ignored) { }
        return u.toString();
    }

    private List<String> persistedList() {
        List<String> out = new ArrayList<>();
        ContentResolver cr = resolver();
        if (cr == null) return out;
        for (UriPermission p : cr.getPersistedUriPermissions()) out.add(persistedLocation(p.getUri()));
        Collections.sort(out);
        return out;
    }

    @Override public int file_manager_persisted_count() { clearError(); return persistedList().size(); }

    @Override
    public String file_manager_persisted_get(int index) {
        clearError();
        List<String> all = persistedList();
        if (index < 0 || index >= all.size()) { fail(INVALID_ARGUMENT, "index " + index + " is outside 0.." + (all.size() - 1)); return ""; }
        return all.get(index);
    }

    @Override
    public int file_manager_persisted_release(String location) {
        clearError();
        ContentResolver cr = resolver();
        if (cr == null) return fail(NO_ACTIVITY, "no Android context yet");
        String loc = normalize(location);
        for (UriPermission p : cr.getPersistedUriPermissions()) {
            if (!persistedLocation(p.getUri()).equals(loc) && !p.getUri().toString().equals(loc)) continue;
            int flags = (p.isReadPermission() ? Intent.FLAG_GRANT_READ_URI_PERMISSION : 0) | (p.isWritePermission() ? Intent.FLAG_GRANT_WRITE_URI_PERMISSION : 0);
            try { cr.releasePersistableUriPermission(p.getUri(), flags); }
            catch (SecurityException e) { return fail(PERMISSION_DENIED, String.valueOf(e.getMessage())); }
            return OK;
        }
        return fail(NOT_FOUND, "\"" + location + "\" was not kept");
    }

    // =================================================================================================================
    // Dialogs (Storage Access Framework pickers)
    // =================================================================================================================

    private static final class PickerRequest {
        int id, kind;
        GMFunction callback;
        FileDialogOptions options;
        byte[] bytes;          // SaveBuffer: what to write
        String source;         // Export: what to copy
        boolean persist;
        final AtomicBoolean fired = new AtomicBoolean(false);
    }
    private final Object dialogLock = new Object();
    private PickerRequest dialog = null;

    private FileDialogResult dialogOutcome(PickerRequest d, int error, String message) {
        return new FileDialogResult(d.id, error == OK, error == CANCELLED, error, message == null ? "" : message, d.kind,
                Collections.emptyList(), Collections.emptyList(), "");
    }

    private void finishDialog(PickerRequest d, FileDialogResult r) {
        if (!d.fired.compareAndSet(false, true)) return;
        synchronized (dialogLock) { if (dialog == d) dialog = null; }
        d.callback.call(r);
    }

    private int reject(GMFunction callback, int kind, int error, String message) {
        int id = nextRequest.getAndIncrement();
        if (callback != null) callback.call(new FileDialogResult(id, false, false, error, message, kind, Collections.emptyList(), Collections.emptyList(), ""));
        return fail(error, message);
    }

    @Override
    public boolean file_dialog_is_supported(int kind) {
        clearError();
        return kind >= K_OPEN && kind <= K_EXPORT;   // every kind has a SAF picker
    }

    @Override public boolean file_dialog_is_open() { synchronized (dialogLock) { return dialog != null; } }

    private static String[] mimesFor(String filters) {
        if (filters == null || filters.isEmpty()) return null;
        String[] parts = filters.split("\\|", -1);
        List<String> out = new ArrayList<>();
        for (int i = 1; i < parts.length; i += 2) {
            for (String p : parts[i].split(";")) {
                p = p.trim();
                if (p.isEmpty() || p.equals("*") || p.equals("*.*")) return null;   // "all files" in the list: no filter
                int dot = p.lastIndexOf('.');
                if (dot < 0) continue;
                String m = MimeTypeMap.getSingleton().getMimeTypeFromExtension(p.substring(dot + 1).toLowerCase(Locale.ROOT));
                if (m == null) return null;   // an extension Android doesn't know: filtering would hide it
                if (!out.contains(m)) out.add(m);
            }
        }
        return out.isEmpty() ? null : out.toArray(new String[0]);
    }

    private int startDialog(int kind, Optional<FileDialogOptions> options, GMFunction callback, byte[] bytes, String source) {
        clearError();
        if (callback == null) return fail(INVALID_ARGUMENT, "no callback");
        final Activity a = activity();
        if (a == null) return reject(callback, kind, NO_ACTIVITY, "no Activity to show the picker from");
        final PickerRequest d = new PickerRequest();
        synchronized (dialogLock) {
            if (dialog != null) return reject(callback, kind, BUSY, "a dialog is already open");
            d.id = nextRequest.getAndIncrement();
            dialog = d;
        }
        d.kind = kind;
        d.callback = callback;
        d.options = options.orElse(new FileDialogOptions(Optional.empty(), Optional.empty(), Optional.empty(), Optional.empty(), Optional.empty(), Optional.empty()));
        d.bytes = bytes;
        d.source = source;
        d.persist = d.options.persist().orElse(true);

        String defName = d.options.default_name().orElse("");
        if (defName.isEmpty() && source != null) defName = source.substring(source.lastIndexOf('/') + 1);
        if (defName.isEmpty() && (kind == K_SAVE || kind == K_SAVE_BUFFER || kind == K_EXPORT)) defName = "file.dat";

        final Intent intent;
        switch (kind) {
            case K_FOLDER:
                intent = new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE);
                intent.addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION | Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_WRITE_URI_PERMISSION);
                break;
            case K_SAVE: case K_SAVE_BUFFER: case K_EXPORT:
                intent = new Intent(Intent.ACTION_CREATE_DOCUMENT);
                intent.addCategory(Intent.CATEGORY_OPENABLE);
                intent.setType(mimeFor(defName));
                intent.putExtra(Intent.EXTRA_TITLE, defName);
                break;
            default: {
                intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
                intent.addCategory(Intent.CATEGORY_OPENABLE);
                intent.setType("*/*");
                String[] mimes = mimesFor(d.options.filters().orElse(""));
                if (mimes != null) intent.putExtra(Intent.EXTRA_MIME_TYPES, mimes);
                if (kind == K_OPEN_MULTIPLE || d.options.multiple().orElse(false)) intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true);
                intent.addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION | Intent.FLAG_GRANT_READ_URI_PERMISSION);
                break;
            }
        }
        String start = d.options.default_path().orElse("");
        if (isUri(start) && Build.VERSION.SDK_INT >= 26) intent.putExtra(DocumentsContract.EXTRA_INITIAL_URI, Uri.parse(start));

        a.runOnUiThread(() -> {
            try {
                a.startActivityForResult(intent, REQUEST_BASE);
            } catch (Exception e) {
                Log.w(TAG, "can't start the picker", e);
                finishDialog(d, dialogOutcome(d, UNSUPPORTED, "no app on this device handles " + intent.getAction()));
            }
        });
        return d.id;
    }

    private String displayName(Uri u) {
        try (Cursor c = resolver().query(u, new String[] { OpenableColumns.DISPLAY_NAME }, null, null, null)) {
            if (c != null && c.moveToFirst() && !c.isNull(0)) return c.getString(0);
        } catch (Exception ignored) { }
        String s = u.getLastPathSegment();
        return s == null ? "" : s.substring(s.lastIndexOf('/') + 1);
    }

    @Override
    public void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode != REQUEST_BASE) return;
        final PickerRequest d;
        synchronized (dialogLock) { d = dialog; }
        if (d == null) return;
        if (resultCode != Activity.RESULT_OK || data == null) { finishDialog(d, dialogOutcome(d, CANCELLED, "cancelled")); return; }

        List<Uri> uris = new ArrayList<>();
        if (data.getClipData() != null) for (int i = 0; i < data.getClipData().getItemCount(); i++) uris.add(data.getClipData().getItemAt(i).getUri());
        else if (data.getData() != null) uris.add(data.getData());
        if (uris.isEmpty()) { finishDialog(d, dialogOutcome(d, CANCELLED, "nothing was picked")); return; }

        final ContentResolver cr = resolver();
        final int grant = data.getFlags() & (Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_WRITE_URI_PERMISSION);
        List<String> locations = new ArrayList<>(), names = new ArrayList<>();
        for (Uri u : uris) {
            if (d.persist && (d.kind == K_FOLDER || d.kind == K_OPEN || d.kind == K_OPEN_MULTIPLE || d.kind == K_SAVE)) {
                try { cr.takePersistableUriPermission(u, grant != 0 ? grant : Intent.FLAG_GRANT_READ_URI_PERMISSION); }
                catch (SecurityException e) { Log.w(TAG, "the permission can't be kept for " + u, e); }
            }
            String loc = d.kind == K_FOLDER ? persistedLocation(u) : u.toString();
            locations.add(loc);
            names.add(displayName(d.kind == K_FOLDER ? Uri.parse(loc) : u));
        }
        final String first = locations.get(0);

        if (d.kind == K_SAVE_BUFFER || d.kind == K_EXPORT) {
            // write the bytes / copy the file into the new document, away from the UI thread
            workers.execute(() -> {
                int error = OK;
                String message = "";
                try {
                    if (d.kind == K_SAVE_BUFFER) {
                        try (OutputStream out = openOut(first, false)) { out.write(d.bytes); }
                    } else {
                        copyFile(d.source, first, null);
                    }
                } catch (FmException e) { error = e.code; message = e.getMessage(); }
                catch (IOException e) { error = IO_ERROR; message = String.valueOf(e.getMessage()); }
                if (error != OK) { try { DocumentsContract.deleteDocument(cr, Uri.parse(first)); } catch (Exception ignored) { } }
                finishDialog(d, error == OK
                        ? new FileDialogResult(d.id, true, false, OK, "", d.kind, locations, names, first)
                        : dialogOutcome(d, error, message));
            });
            return;
        }
        finishDialog(d, new FileDialogResult(d.id, true, false, OK, "", d.kind, locations, names, first));
    }

    @Override
    public int file_dialog_open_file(Optional<FileDialogOptions> options, GMFunction callback) {
        return startDialog(K_OPEN, options, callback, null, null);
    }

    @Override
    public int file_dialog_save_file(Optional<FileDialogOptions> options, GMFunction callback) {
        return startDialog(K_SAVE, options, callback, null, null);
    }

    @Override
    public int file_dialog_pick_folder(Optional<FileDialogOptions> options, GMFunction callback) {
        return startDialog(K_FOLDER, options, callback, null, null);
    }

    @Override
    public int file_dialog_save_buffer(ByteBuffer buffer, double offset, double size, Optional<FileDialogOptions> options, GMFunction callback) {
        clearError();
        double len = buffer == null ? 0 : buffer.capacity();
        if (size < 0) size = len - offset;
        if (buffer == null || offset < 0 || size < 0 || offset + size > len)
            return reject(callback, K_SAVE_BUFFER, INVALID_ARGUMENT, "the range is outside the buffer (" + (long) len + " bytes)");
        // copied now: the game may free the buffer as soon as this returns
        return startDialog(K_SAVE_BUFFER, options, callback, copyOut(buffer, (int) offset, (int) size), null);
    }

    @Override
    public int file_dialog_export_file(String source, Optional<FileDialogOptions> options, GMFunction callback) {
        clearError();
        FileManagerInfo i = info(source);
        if (!i.exists() || i.is_directory())
            return reject(callback, K_EXPORT, i.exists() ? IS_A_DIRECTORY : NOT_FOUND, "\"" + source + "\" is not a file");
        return startDialog(K_EXPORT, options, callback, null, normalize(source));
    }
}
