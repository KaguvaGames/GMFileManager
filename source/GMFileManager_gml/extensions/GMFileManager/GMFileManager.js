// GMFileManager for HTML5 (GX.games, browsers).
//
// A browser can't touch the disk, so this file gives the same GML API over a virtual file system kept in memory:
//   /appdata/  /cache/  /temp/   the game's own folders (FileManagerFolder.AppData, Cache, Temp)
//   /picked/<request>/<name>     files the player picked with file_dialog_open_file (read and write them freely)
// Everything in it is lost when the page closes. Other known folders answer Unsupported.
// Dialogs: open file(s) uses <input type=file>; save_buffer and export_file download the bytes; save_file and
// pick_folder answer Unsupported (a page can't choose a place on the disk).
//
// The wrapped functions (names starting with "__") speak extgen's wire protocol: their arguments come in a buffer
// (buffer_get_address gives its ArrayBuffer here) and struct returns are written at offset 0 of the return buffer.
// Callbacks can't use ExtensionCore's handle map in a browser: it keys each callable by int64(ptr(callable)), and the
// HTML5 runner gives every method the same value there. So this file notes the callable when ExtensionCore calls
// ptr() on it (right before the wrapped call), and __GMFileManager_invocation_handler (ExtensionCore calls it every
// frame) decodes each result with the generated decoder and calls the callable itself, in the game's frame.

/* eslint-disable no-unused-vars */
var GMFM = (function () {
    "use strict";

    var VERSION = "1.0.0";
    var E = {
        Ok: 0, NotFound: -1, AlreadyExists: -2, PermissionDenied: -3, NotADirectory: -4, IsADirectory: -5, NotEmpty: -6,
        InvalidArgument: -7, IoError: -8, Unsupported: -9, Cancelled: -10, Busy: -11, NoSpace: -12, BufferTooSmall: -13,
        NoActivity: -14, InvalidRequest: -15
    };
    var ERR_NAME = {};
    Object.keys(E).forEach(function (k) { ERR_NAME[E[k]] = k; });
    var TYPE = { None: 0, File: 1, Directory: 2, Other: 3 };
    var KIND = { Open: 0, OpenMultiple: 1, Save: 2, Folder: 3, SaveBuffer: 4, Export: 5 };
    var CODEC = { Info: 0, Options: 1, DialogResult: 2, Result: 3, ListResult: 4 };
    var ROOTS = ["/appdata", "/cache", "/temp", "/picked"];
    var FOLDERS = { 7: "/appdata/", 8: "/cache/", 9: "/temp/" };   // AppData, Cache, Temp
    var FOLDER_COUNT = 11;

    var enc = new TextEncoder();
    var dec = new TextDecoder("utf-8");

    // ---- errors ---------------------------------------------------------------------------------------------------
    var lastCode = 0, lastMessage = "";
    function clearError() { lastCode = 0; lastMessage = ""; }
    function fail(code, msg) { lastCode = code; lastMessage = msg || ERR_NAME[code] || ""; return code; }

    // ---- virtual file system --------------------------------------------------------------------------------------
    // key: "/temp/a/b.txt" (no trailing slash). value: { dir: bool, data: Uint8Array, mtime: seconds, mime: string }
    var nodes = new Map();
    function now() { return Math.floor(Date.now() / 1000); }
    nodes.set("/", { dir: true, mtime: now() });
    ROOTS.forEach(function (r) { nodes.set(r, { dir: true, mtime: now() }); });

    function normalize(loc) {
        var s = String(loc == null ? "" : loc).replace(/\\/g, "/");
        if (s.indexOf("file://") === 0) s = s.substring(7);
        return s;
    }
    // key of a location, or null when it isn't an absolute virtual path (".." is refused)
    function keyOf(loc) {
        var s = normalize(loc);
        if (s === "" || s.charAt(0) !== "/") return null;
        var parts = s.split("/").filter(function (p) { return p !== "" && p !== "."; });
        for (var i = 0; i < parts.length; i++) if (parts[i] === "..") return null;
        return "/" + parts.join("/");
    }
    function parentKey(k) { if (k === "/") return null; var i = k.lastIndexOf("/"); return i <= 0 ? "/" : k.substring(0, i); }
    function baseName(k) { return k === "/" ? "" : k.substring(k.lastIndexOf("/") + 1); }
    function withSlash(s) { return s.length && s.charAt(s.length - 1) !== "/" ? s + "/" : s; }
    function childrenOf(k) {
        var pre = k === "/" ? "/" : k + "/", out = [];
        nodes.forEach(function (v, key) {
            if (key !== k && key.indexOf(pre) === 0 && key.substring(pre.length).indexOf("/") < 0) out.push(key);
        });
        return out;
    }
    function isInside(k, parent) { return k === parent || k.indexOf(parent === "/" ? "/" : parent + "/") === 0; }
    function isProtected(k) { return k === "/" || ROOTS.indexOf(k) >= 0; }
    function validName(n) { n = String(n); return n !== "" && n !== "." && n !== ".." && !/[\/\\]/.test(n); }

    var MIME = { txt: "text/plain", json: "application/json", csv: "text/csv", png: "image/png", jpg: "image/jpeg",
        jpeg: "image/jpeg", gif: "image/gif", webp: "image/webp", bmp: "image/bmp", svg: "image/svg+xml", wav: "audio/wav",
        ogg: "audio/ogg", mp3: "audio/mpeg", mp4: "video/mp4", zip: "application/zip", pdf: "application/pdf",
        html: "text/html", xml: "application/xml", ini: "text/plain", md: "text/markdown" };
    function mimeOf(name, node) {
        if (node && node.dir) return "";
        if (node && node.mime) return node.mime;
        var i = name.lastIndexOf(".");
        return i < 0 ? "application/octet-stream" : (MIME[name.substring(i + 1).toLowerCase()] || "application/octet-stream");
    }

    function info(location) {
        var loc = normalize(location);
        var r = { error: E.Ok, exists: false, type: TYPE.None, is_directory: false, name: "", location: loc, size: 0, modified: 0,
            is_hidden: false, is_readonly: false, is_symlink: false, mime: "" };
        var k = keyOf(loc);
        if (k === null) { r.error = loc === "" ? E.InvalidArgument : E.NotFound; return r; }
        var n = nodes.get(k);
        r.name = baseName(k);
        if (!n) { r.error = E.NotFound; return r; }
        r.exists = true;
        r.is_directory = !!n.dir;
        r.type = n.dir ? TYPE.Directory : TYPE.File;
        r.size = n.dir ? 0 : n.data.length;
        r.modified = n.mtime;
        r.is_hidden = r.name.charAt(0) === ".";
        r.mime = mimeOf(r.name, n);
        return r;
    }

    // a folder must exist for something to be made in it
    function needParent(k) {
        var pk = parentKey(k);
        var p = pk === null ? null : nodes.get(pk);
        if (!p) return fail(E.NotFound, "the folder of \"" + k + "\" does not exist");
        if (!p.dir) return fail(E.NotADirectory, "\"" + pk + "\" is not a folder");
        return E.Ok;
    }
    function touchParent(k) { var p = nodes.get(parentKey(k)); if (p) p.mtime = now(); }

    function writeBytes(location, bytes, append) {
        var k = keyOf(location);
        if (k === null) return fail(normalize(location) === "" ? E.InvalidArgument : E.NotFound, "not a path: \"" + location + "\"");
        var n = nodes.get(k);
        if (n && n.dir) return fail(E.IsADirectory, "\"" + k + "\" is a folder");
        if (!n) { var pe = needParent(k); if (pe !== E.Ok) return pe; }
        var data;
        if (append && n) { data = new Uint8Array(n.data.length + bytes.length); data.set(n.data, 0); data.set(bytes, n.data.length); }
        else data = new Uint8Array(bytes);   // copies
        nodes.set(k, { dir: false, data: data, mtime: now(), mime: n ? n.mime : undefined });
        touchParent(k);
        return bytes.length;
    }

    function makeDir(location, recursive) {
        var k = keyOf(location);
        if (k === null) return fail(normalize(location) === "" ? E.InvalidArgument : E.NotFound, "not a path: \"" + location + "\"");
        var n = nodes.get(k);
        if (n) return n.dir ? E.Ok : fail(E.AlreadyExists, "a file named \"" + k + "\" exists");
        if (recursive) {
            var pk = parentKey(k);
            if (pk !== null && !nodes.has(pk)) { var r = makeDir(pk, true); if (r !== E.Ok) return r; }
        }
        var pe = needParent(k);
        if (pe !== E.Ok) return pe;
        nodes.set(k, { dir: true, mtime: now() });
        touchParent(k);
        return E.Ok;
    }

    function removeNode(location, recursive) {
        var k = keyOf(location);
        if (k === null) return fail(normalize(location) === "" ? E.InvalidArgument : E.NotFound, "not a path: \"" + location + "\"");
        var n = nodes.get(k);
        if (!n) return fail(E.NotFound, "\"" + k + "\" does not exist");
        if (isProtected(k)) return fail(E.PermissionDenied, "\"" + k + "\" can't be deleted");
        if (n.dir) {
            var kids = childrenOf(k);
            if (kids.length && !recursive) return fail(E.NotEmpty, "\"" + k + "\" is not empty");
            var pre = k + "/";
            Array.from(nodes.keys()).forEach(function (key) { if (key.indexOf(pre) === 0) nodes.delete(key); });
        }
        nodes.delete(k);
        touchParent(k);
        return E.Ok;
    }

    // returns [error, bytes]
    function copyNode(src, dst, overwrite) {
        var sk = keyOf(src), dk = keyOf(dst);
        if (sk === null || dk === null) return [fail(E.InvalidArgument, "not a path"), 0];
        var s = nodes.get(sk);
        if (!s) return [fail(E.NotFound, "\"" + sk + "\" does not exist"), 0];
        if (isInside(dk, sk)) return [fail(E.InvalidArgument, "can't copy \"" + sk + "\" into itself"), 0];
        var d = nodes.get(dk);
        if (d && !overwrite) return [fail(E.AlreadyExists, "\"" + dk + "\" exists"), 0];
        if (d && d.dir !== s.dir) return [fail(d.dir ? E.IsADirectory : E.NotADirectory, "\"" + dk + "\" is a " + (d.dir ? "folder" : "file")), 0];
        if (!d) { var pe = needParent(dk); if (pe !== E.Ok) return [pe, 0]; }
        if (!s.dir) {
            nodes.set(dk, { dir: false, data: new Uint8Array(s.data), mtime: s.mtime, mime: s.mime });
            touchParent(dk);
            return [E.Ok, s.data.length];
        }
        if (!d) nodes.set(dk, { dir: true, mtime: s.mtime });
        var bytes = 0, pre = sk + "/";
        Array.from(nodes.keys()).sort().forEach(function (key) {
            if (key.indexOf(pre) !== 0) return;
            var v = nodes.get(key), to = dk + key.substring(sk.length);
            if (v.dir) { if (!nodes.has(to)) nodes.set(to, { dir: true, mtime: v.mtime }); }
            else { nodes.set(to, { dir: false, data: new Uint8Array(v.data), mtime: v.mtime, mime: v.mime }); bytes += v.data.length; }
        });
        touchParent(dk);
        return [E.Ok, bytes];
    }

    function moveNode(src, dst, overwrite) {
        var sk = keyOf(src), dk = keyOf(dst);
        if (sk === null || dk === null) return fail(E.InvalidArgument, "not a path");
        if (!nodes.has(sk)) return fail(E.NotFound, "\"" + sk + "\" does not exist");
        if (isProtected(sk)) return fail(E.PermissionDenied, "\"" + sk + "\" can't be moved");
        if (sk === dk) return E.Ok;
        if (isInside(dk, sk)) return fail(E.InvalidArgument, "can't move \"" + sk + "\" into itself");
        var d = nodes.get(dk);
        if (d && !overwrite) return fail(E.AlreadyExists, "\"" + dk + "\" exists");
        if (d) { var rr = removeNode(dk, true); if (rr !== E.Ok) return rr; }
        var pe = needParent(dk);
        if (pe !== E.Ok) return pe;
        var pre = sk + "/", moves = [];
        nodes.forEach(function (v, key) { if (key === sk || key.indexOf(pre) === 0) moves.push(key); });
        moves.forEach(function (key) { var v = nodes.get(key); nodes.delete(key); nodes.set(dk + key.substring(sk.length), v); });
        touchParent(sk); touchParent(dk);
        return E.Ok;
    }

    // ---- wire: reading arguments, writing returns and callbacks ---------------------------------------------------
    function asArrayBuffer(addr) {
        if (addr instanceof ArrayBuffer) return addr;
        if (addr && ArrayBuffer.isView(addr)) return addr.buffer;
        if (addr && addr.buffer instanceof ArrayBuffer) return addr.buffer;
        throw new Error("GMFileManager: buffer_get_address gave " + Object.prototype.toString.call(addr));
    }
    function Reader(addr) { this.ab = asArrayBuffer(addr); this.dv = new DataView(this.ab); this.p = 0; }
    Reader.prototype.u8 = function () { return this.dv.getUint8(this.p++); };
    Reader.prototype.bool = function () { return this.u8() !== 0; };
    Reader.prototype.f64 = function () { var v = this.dv.getFloat64(this.p, true); this.p += 8; return v; };
    Reader.prototype.u32 = function () { var v = this.dv.getUint32(this.p, true); this.p += 4; return v; };
    Reader.prototype.raw = function (n) { var v = new Uint8Array(this.ab.slice(this.p, this.p + n)); this.p += n; return v; };
    Reader.prototype.str = function () {
        var n = this.u32();
        var s = dec.decode(new Uint8Array(this.ab, this.p, n));
        this.p += n + 1;   // + NUL
        return s;
    };
    Reader.prototype.handle = function () { this.p += 8; return runner.takeCallable(); };
    Reader.prototype.optStr = function () { return this.bool() ? this.str() : undefined; };
    Reader.prototype.optBool = function () { return this.bool() ? this.bool() : undefined; };
    Reader.prototype.options = function () {
        if (!this.bool()) return {};
        return { title: this.optStr(), filters: this.optStr(), default_path: this.optStr(), default_name: this.optStr(),
            multiple: this.optBool(), persist: this.optBool() };
    };

    function Writer() { this.a = new Uint8Array(256); this.n = 0; }
    Writer.prototype.room = function (k) {
        if (this.n + k <= this.a.length) return;
        var b = new Uint8Array(Math.max(this.a.length * 2, this.n + k));
        b.set(this.a.subarray(0, this.n));
        this.a = b;
    };
    Writer.prototype.u8 = function (v) { this.room(1); this.a[this.n++] = v & 255; };
    Writer.prototype.bool = function (v) { this.u8(v ? 1 : 0); };
    Writer.prototype.u16 = function (v) { this.room(2); new DataView(this.a.buffer).setUint16(this.n, v, true); this.n += 2; };
    Writer.prototype.u32 = function (v) { this.room(4); new DataView(this.a.buffer).setUint32(this.n, v >>> 0, true); this.n += 4; };
    Writer.prototype.s32 = function (v) { this.room(4); new DataView(this.a.buffer).setInt32(this.n, v | 0, true); this.n += 4; };
    Writer.prototype.f64 = function (v) { this.room(8); new DataView(this.a.buffer).setFloat64(this.n, v, true); this.n += 8; };
    Writer.prototype.bytes = function (b) { this.room(b.length); this.a.set(b, this.n); this.n += b.length; };
    Writer.prototype.str = function (s) { var b = enc.encode(String(s)); this.u32(b.length); this.bytes(b); this.u8(0); };
    Writer.prototype.done = function () { return this.a.slice(0, this.n); };

    function writeInfo(w, i) {
        w.s32(i.error); w.bool(i.exists); w.s32(i.type); w.bool(i.is_directory); w.str(i.name); w.str(i.location);
        w.f64(i.size); w.f64(i.modified); w.bool(i.is_hidden); w.bool(i.is_readonly); w.bool(i.is_symlink); w.str(i.mime);
    }
    function writeDialogResult(w, r) {
        w.s32(r.request); w.bool(r.success); w.bool(r.cancelled); w.s32(r.error); w.str(r.message); w.s32(r.kind);
        w.u32(r.locations.length); r.locations.forEach(function (s) { w.str(s); });
        w.u32(r.names.length); r.names.forEach(function (s) { w.str(s); });
        w.str(r.location);
    }
    function writeResult(w, r) { w.s32(r.request); w.bool(r.success); w.s32(r.error); w.str(r.message); w.f64(r.bytes); }
    function writeListResult(w, r) {
        w.s32(r.request); w.bool(r.success); w.s32(r.error); w.str(r.message); w.str(r.location);
        w.u32(r.entries.length); r.entries.forEach(function (e) { writeInfo(w, e); });
    }

    // The HTML5 runner reads a buffer_string only up to the buffer's used size, and bytes written through the
    // ArrayBuffer don't change it, so struct returns and callbacks would decode empty strings. GameMaker's name table
    // (a global object such as {buffer_get_address: "_o5", ...}; plain names in a debug build) gives the runner's
    // buffer_get_address and buffer_set_used_size: the first is wrapped to learn which buffer owns each ArrayBuffer,
    // the second marks what this file wrote.
    var runner = (function () {
        var table = null;
        try {
            for (var k in window) {
                var v;
                try { v = window[k]; } catch (ex) { continue; }
                if (v && typeof v === "object" && typeof v.buffer_get_address === "string" && typeof v.buffer_set_used_size === "string") { table = v; break; }
            }
        } catch (ex) { /* no table: a debug build keeps the plain names */ }
        function fn(name) { var f = window[table ? table[name] : name]; return typeof f === "function" ? f : null; }
        // ExtensionCore keeps __GMFileManager_invocation_handler as a value (its dispatcher calls it every frame). The
        // HTML5 compiler doesn't know extension functions as values: it emits a variable read, self.<short name from
        // the table>, on whatever instance first calls the API. That short name is given here to every object (not
        // enumerable, so no loop or struct listing sees it); it calls the handler the GML way (self, other, args...).
        if (table && typeof table.__GMFileManager_invocation_handler === "string" && !(table.__GMFileManager_invocation_handler in Object.prototype)) {
            Object.defineProperty(Object.prototype, table.__GMFileManager_invocation_handler, {
                value: function (self, other, ret, retSize) { return __GMFileManager_invocation_handler(ret, retSize); },
                writable: true, configurable: true, enumerable: false
            });
        }
        function hook(name, wrap) {
            var key = table ? table[name] : name, orig = window[key];
            if (typeof orig !== "function") { console.warn("GMFileManager: the runner has no " + name); return null; }
            window[key] = wrap(orig);
            return orig;
        }
        // which GML buffer owns each ArrayBuffer (to set its used size)
        var owners = new WeakMap();
        var getAddress = hook("buffer_get_address", function (orig) {
            return function (id) {
                var r = orig.apply(this, arguments);
                if (r instanceof ArrayBuffer) owners.set(r, id);
                return r;
            };
        });
        // the callable ExtensionCore registers just before each wrapped call with a callback
        var noted = null;
        hook("ptr", function (orig) {
            return function (v) {
                if (typeof v === "function" || (typeof v === "number" && v >= 100000)) noted = v;
                return orig.apply(this, arguments);
            };
        });

        var scripts = null, decodeBuffer = -1, self = {};
        function scriptIndex(name) {
            if (!scripts) {
                for (var k in window) {
                    var o;
                    try { o = window[k]; } catch (ex) { continue; }
                    if (!o || typeof o !== "object") continue;
                    for (var f in o) {
                        var a = o[f];
                        if (Array.isArray(a) && a.length > 10 && typeof a[0] === "string" && a.indexOf("gml_Script___FileManagerResult_decode") >= 0) { scripts = a; break; }
                    }
                    if (scripts) break;
                }
                if (!scripts) throw new Error("GMFileManager: can't find the GML script list");
            }
            var i = scripts.indexOf("gml_Script_" + name);
            if (i < 0) throw new Error("GMFileManager: no GML script " + name);
            return 100000 + i;
        }
        var DECODERS = ["__FileManagerInfo_decode", "__FileDialogOptions_decode", "__FileDialogResult_decode", "__FileManagerResult_decode", "__FileManagerListResult_decode"];
        return {
            markUsed: function (ab, n) {
                var id = owners.get(ab), set = fn("buffer_set_used_size");
                if (id !== undefined && set) set(id, n);
            },
            takeCallable: function () { var c = noted; noted = null; return c; },
            // decodes a struct payload with the generated GML decoder, then calls the GML callable with it
            deliver: function (callable, codec, bytes) {
                var call = fn("method_call");
                if (decodeBuffer < 0) decodeBuffer = fn("buffer_create")(Math.max(1024, bytes.length), 1 /* buffer_grow */, 1);
                var ab = getAddress(decodeBuffer);
                if (ab.byteLength < bytes.length) { fn("buffer_resize")(decodeBuffer, bytes.length); ab = getAddress(decodeBuffer); }
                new Uint8Array(ab, 0, bytes.length).set(bytes);
                fn("buffer_set_used_size")(decodeBuffer, bytes.length);
                var value = call(self, self, scriptIndex(DECODERS[codec]), [decodeBuffer, 0]);
                call(self, self, callable, [value]);
            }
        };
    })();

    // copies a return payload to offset 0 of the GML return buffer
    function toRet(retAddr, retSize, bytes) {
        var ab = asArrayBuffer(retAddr);
        if (bytes.length > Math.min(retSize, ab.byteLength)) throw new Error("GMFileManager: the return value doesn't fit in the return buffer");
        new Uint8Array(ab, 0, bytes.length).set(bytes);
        runner.markUsed(ab, bytes.length);
    }

    // results waiting for the next frame: { callable, codec, payload }
    var pending = [];
    function callBack(callable, codec, writeFn, value) {
        if (callable == null) return;
        var w = new Writer();
        writeFn(w, value);
        pending.push({ callable: callable, codec: codec, bytes: w.done() });
    }

    // buffers queued by __GMFileManager_queue_buffer for the next wrapped call
    var bufferQueue = [];
    function nextBuffer() {
        var b = bufferQueue.shift();
        if (!b) return null;
        var ab = asArrayBuffer(b.addr);
        return new Uint8Array(ab, 0, Math.min(b.size, ab.byteLength));
    }

    // ---- requests -----------------------------------------------------------------------------------------------
    var nextRequest = 1;
    var jobs = new Map();       // request -> { cancel: bool }
    var dialog = null;          // the open dialog: { id, kind, handle, input }

    function dialogResult(id, kind, error, message) {
        return { request: id, success: error === E.Ok, cancelled: error === E.Cancelled, error: error, message: message || "",
            kind: kind, locations: [], names: [], location: "" };
    }
    function rejectDialog(handle, kind, error, message) {
        var id = nextRequest++;
        callBack(handle, CODEC.DialogResult, writeDialogResult, dialogResult(id, kind, error, message));
        return fail(error, message);
    }
    function finishDialog(d, r) {
        if (!d || d.finished) return;
        d.finished = true;
        if (dialog === d) dialog = null;
        if (d.input && d.input.parentNode) d.input.parentNode.removeChild(d.input);
        if (r.error !== E.Ok && r.error !== E.Cancelled) fail(r.error, r.message);
        callBack(d.handle, CODEC.DialogResult, writeDialogResult, r);
    }

    function supported(kind) {
        switch (kind) {
            case KIND.Open: case KIND.OpenMultiple: return typeof document !== "undefined";
            case KIND.SaveBuffer: case KIND.Export: return typeof document !== "undefined" && typeof Blob !== "undefined";
            default: return false;
        }
    }

    // "Images|*.png;*.jpg|All|*.*" -> ".png,.jpg"
    function acceptOf(filters) {
        if (!filters) return "";
        var parts = String(filters).split("|"), out = [];
        for (var i = 1; i < parts.length; i += 2) {
            parts[i].split(";").forEach(function (p) {
                p = p.trim();
                if (p === "" || p === "*" || p === "*.*") return;
                var dot = p.lastIndexOf(".");
                if (dot >= 0) out.push(p.substring(dot).toLowerCase());
            });
        }
        // "All|*.*" means every file: no accept filter then
        for (var j = 1; j < parts.length; j += 2) if (parts[j].split(";").some(function (p) { p = p.trim(); return p === "*" || p === "*.*"; })) return "";
        return out.join(",");
    }

    function download(bytes, name, mime) {
        var blob = new Blob([bytes], { type: mime || "application/octet-stream" });
        var url = URL.createObjectURL(blob);
        var a = document.createElement("a");
        a.href = url;
        a.download = name;
        a.style.display = "none";
        document.body.appendChild(a);
        a.click();
        setTimeout(function () { URL.revokeObjectURL(url); if (a.parentNode) a.parentNode.removeChild(a); }, 30000);
    }

    function startDialog(kind, opts, handle, bytes, sourceName, sourceMime) {
        clearError();
        if (!handle) return fail(E.InvalidArgument, "no callback");
        if (!supported(kind)) return rejectDialog(handle, kind, E.Unsupported, "this dialog is not available in a browser");
        if (dialog) return rejectDialog(handle, kind, E.Busy, "a dialog is already open");
        var d = { id: nextRequest++, kind: kind, handle: handle, finished: false };
        dialog = d;

        if (kind === KIND.SaveBuffer || kind === KIND.Export) {
            var name = opts.default_name || sourceName || "file.dat";
            // the browser saves it in its download folder (or asks, if the player turned that on): no answer comes back
            setTimeout(function () {
                var r = dialogResult(d.id, kind, E.Ok, "downloaded");
                try { download(bytes, name, sourceMime || mimeOf(name, null)); }
                catch (ex) { r = dialogResult(d.id, kind, E.IoError, String(ex && ex.message || ex)); }
                if (r.error === E.Ok) { r.names = [name]; r.locations = []; }
                finishDialog(d, r);
            }, 0);
            return d.id;
        }

        // open one or more files
        var input = document.createElement("input");
        input.type = "file";
        input.multiple = opts.multiple === true;
        var accept = acceptOf(opts.filters);
        if (accept) input.accept = accept;
        input.style.display = "none";
        d.input = input;
        document.body.appendChild(input);
        var picked = false;
        input.addEventListener("change", function () {
            picked = true;
            var files = Array.from(input.files || []);
            if (!files.length) { finishDialog(d, dialogResult(d.id, kind, E.Cancelled, "cancelled")); return; }
            var dir = "/picked/" + d.id;
            nodes.set(dir, { dir: true, mtime: now() });
            Promise.all(files.map(function (f) {
                return f.arrayBuffer().then(function (ab) {
                    var name = validName(f.name) ? f.name : "file";
                    var k = dir + "/" + name;
                    nodes.set(k, { dir: false, data: new Uint8Array(ab), mtime: Math.floor((f.lastModified || Date.now()) / 1000), mime: f.type || undefined });
                    return { k: k, name: name };
                });
            })).then(function (list) {
                var r = dialogResult(d.id, kind, E.Ok, "");
                r.locations = list.map(function (x) { return x.k; });
                r.names = list.map(function (x) { return x.name; });
                r.location = r.locations[0];
                finishDialog(d, r);
            }, function (err) {
                finishDialog(d, dialogResult(d.id, kind, E.IoError, "can't read the picked file: " + (err && err.message || err)));
            });
        });
        input.addEventListener("cancel", function () { if (!picked) finishDialog(d, dialogResult(d.id, kind, E.Cancelled, "cancelled")); });
        // browsers without the "cancel" event: the page gets the focus back and no file came
        var onFocus = function () {
            window.removeEventListener("focus", onFocus);
            setTimeout(function () { if (!picked && !d.finished && !(input.files && input.files.length)) finishDialog(d, dialogResult(d.id, kind, E.Cancelled, "cancelled")); }, 1500);
        };
        setTimeout(function () { window.addEventListener("focus", onFocus); }, 300);
        try { input.click(); }
        catch (ex) { finishDialog(d, dialogResult(d.id, kind, E.NoActivity, "the browser refused to open the file picker")); }
        return d.id;
    }

    // ---- the API --------------------------------------------------------------------------------------------------
    var api = {};
    api.get_version = function () { return "GMFileManager " + VERSION + " (html5)"; };
    api.last_error_code = function () { return lastCode; };
    api.last_error = function () { return lastMessage; };
    api.shutdown = function () {
        if (dialog) finishDialog(dialog, dialogResult(dialog.id, dialog.kind, E.Cancelled, "the extension shut down"));
        jobs.forEach(function (j) { j.cancel = true; });
        return 0;
    };
    api.get_known_folder = function (folder) {
        clearError();
        folder = Math.floor(Number(folder));
        if (!(folder >= 0 && folder < FOLDER_COUNT)) { fail(E.InvalidArgument, "unknown FileManagerFolder " + folder); return ""; }
        var p = FOLDERS[folder];
        if (!p) { fail(E.Unsupported, "no such folder in a browser"); return ""; }
        return p;
    };
    api.exists = function (loc) { clearError(); return info(loc).exists ? 1 : 0; };
    api.is_directory = function (loc) { clearError(); var i = info(loc); return i.exists && i.is_directory ? 1 : 0; };
    api.get_size = function (loc) {
        clearError();
        var i = info(loc);
        if (i.error !== E.Ok) return fail(i.error, ERR_NAME[i.error] + ": \"" + normalize(loc) + "\"");
        if (i.is_directory) return fail(E.IsADirectory, "\"" + normalize(loc) + "\" is a folder");
        return i.size;
    };
    api.get_info = function (argsLoc, retAddr, retSize) {
        clearError();
        var i = info(argsLoc);
        if (i.error !== E.Ok) fail(i.error, ERR_NAME[i.error] + ": \"" + normalize(argsLoc) + "\"");
        var w = new Writer();
        writeInfo(w, i);
        toRet(retAddr, retSize, w.done());
        return 0;
    };
    api.list = function (addr) {
        clearError();
        var rd = new Reader(addr);
        var loc = rd.str(), handle = rd.handle();
        var id = nextRequest++, job = { cancel: false, done: false };
        jobs.set(id, job);
        setTimeout(function () {
            var r = { request: id, success: false, error: E.Ok, message: "", location: normalize(loc), entries: [] };
            var k = keyOf(loc), n = k === null ? null : nodes.get(k);
            if (job.cancel) { r.error = E.Cancelled; r.message = "cancelled"; }
            else if (k === null && normalize(loc) === "") { r.error = E.InvalidArgument; r.message = "empty location"; }
            else if (!n) { r.error = E.NotFound; r.message = "\"" + normalize(loc) + "\" does not exist"; }
            else if (!n.dir) { r.error = E.NotADirectory; r.message = "\"" + normalize(loc) + "\" is not a folder"; }
            else {
                var base = withSlash(normalize(loc));
                r.entries = childrenOf(k).sort().map(function (key) { return info(base + baseName(key)); });
            }
            r.success = r.error === E.Ok;
            job.done = true;
            jobs.delete(id);
            callBack(handle, CODEC.ListResult, writeListResult, r);
        }, 0);
        return id;
    };
    api.child = function (loc, name) {
        clearError();
        if (!validName(name)) { fail(E.InvalidArgument, "bad name \"" + name + "\""); return ""; }
        var base = normalize(loc);
        return base === "" ? String(name) : withSlash(base) + name;
    };
    api.parent = function (loc) {
        clearError();
        var s = normalize(loc).replace(/\/+$/, "");
        var i = s.lastIndexOf("/");
        if (s === "" || i < 0) { fail(E.NotFound, "no parent for \"" + loc + "\""); return ""; }
        return s.substring(0, i + 1);
    };
    api.get_free_space = function (loc) {
        clearError();
        var i = info(loc);
        if (!i.exists) return fail(i.error === E.Ok ? E.NotFound : i.error, "\"" + normalize(loc) + "\" does not exist");
        return freeSpace;
    };
    api.create_directory = function (loc, recursive) { clearError(); return makeDir(loc, !!recursive); };
    function createIn(parent, name, isDir) {
        clearError();
        if (!validName(name)) { fail(E.InvalidArgument, "bad name \"" + name + "\""); return ""; }
        var pi = info(parent);
        if (!pi.exists || !pi.is_directory) { fail(pi.exists ? E.NotADirectory : E.NotFound, "no folder \"" + parent + "\""); return ""; }
        var path = withSlash(normalize(parent)) + name;
        if (isDir) { var r = makeDir(path, false); return r === E.Ok ? path : ""; }
        var i = info(path);
        if (i.exists) { if (i.is_directory) { fail(E.IsADirectory, "a folder named \"" + name + "\" exists"); return ""; } return path; }
        return writeBytes(path, new Uint8Array(0), false) < 0 ? "" : path;
    }
    api.create_directory_in = function (parent, name) { return createIn(parent, name, true); };
    api.create_file_in = function (parent, name, mime) {
        var p = createIn(parent, name, false);
        if (p && mime) { var n = nodes.get(keyOf(p)); if (n) n.mime = String(mime); }
        return p;
    };
    api.delete = function (loc, recursive) { clearError(); return removeNode(loc, !!recursive); };
    api.copy = function (src, dst, overwrite) { clearError(); return copyNode(src, dst, !!overwrite)[0]; };
    api.move = function (src, dst, overwrite) { clearError(); return moveNode(src, dst, !!overwrite); };
    api.copy_async = function (addr) {
        clearError();
        var rd = new Reader(addr);
        var src = rd.str(), dst = rd.str(), overwrite = rd.bool(), handle = rd.handle();
        var id = nextRequest++, job = { cancel: false, done: false };
        jobs.set(id, job);
        setTimeout(function () {
            var r = { request: id, success: false, error: E.Ok, message: "", bytes: 0 };
            if (job.cancel) { r.error = E.Cancelled; r.message = "cancelled"; }
            else {
                var keep = [lastCode, lastMessage];
                var res = copyNode(src, dst, overwrite);
                r.error = res[0]; r.bytes = res[1];
                if (r.error !== E.Ok) r.message = lastMessage;
                lastCode = keep[0]; lastMessage = keep[1];   // a background job doesn't change the last error
            }
            r.success = r.error === E.Ok;
            job.done = true;
            jobs.delete(id);
            callBack(handle, CODEC.Result, writeResult, r);
        }, 0);
        return id;
    };
    api.cancel = function (request) {
        clearError();
        var j = jobs.get(Math.floor(Number(request)));
        if (!j || j.done) return fail(E.InvalidRequest, "no running request " + request);
        j.cancel = true;
        return E.Ok;
    };
    api.read = function (addr) {
        clearError();
        var rd = new Reader(addr);
        var loc = rd.str();
        var buf = nextBuffer();
        var bufOff = rd.f64(), fileOff = rd.f64(), size = rd.f64();
        var len = buf ? buf.length : 0;
        if (!buf || bufOff < 0 || bufOff > len || fileOff < 0) return fail(E.InvalidArgument, "bad buffer_offset / file_offset");
        var k = keyOf(loc);
        if (k === null) return fail(normalize(loc) === "" ? E.InvalidArgument : E.NotFound, "not a path");
        var n = nodes.get(k);
        if (!n) return fail(E.NotFound, "\"" + k + "\" does not exist");
        if (n.dir) return fail(E.IsADirectory, "\"" + k + "\" is a folder");
        var total = n.data.length;
        if (fileOff > total) fileOff = total;
        fileOff = Math.floor(fileOff);
        var rest = total - fileOff;
        var want = size < 0 ? rest : Math.min(Math.floor(size), rest);
        var cap = len - Math.floor(bufOff);
        if (want > cap) return fail(E.BufferTooSmall, "the buffer has room for " + cap + " bytes, " + want + " to read");
        buf.set(n.data.subarray(fileOff, fileOff + want), Math.floor(bufOff));
        return want;   // like the native code, the used size is the game's to set (buffer_set_used_size)
    };
    api.write = function (addr) {
        clearError();
        var rd = new Reader(addr);
        var loc = rd.str();
        var buf = nextBuffer();
        var off = rd.f64(), size = rd.f64(), append = rd.bool();
        var len = buf ? buf.length : 0;
        if (size < 0) size = len - off;
        if (!buf || off < 0 || size < 0 || off + size > len) return fail(E.InvalidArgument, "the range is outside the buffer (" + len + " bytes)");
        return writeBytes(loc, buf.subarray(Math.floor(off), Math.floor(off + size)), !!append);
    };
    api.read_text = function (loc) {
        clearError();
        var k = keyOf(loc), n = k === null ? null : nodes.get(k);
        if (!n) { fail(normalize(loc) === "" ? E.InvalidArgument : E.NotFound, "\"" + normalize(loc) + "\" does not exist"); return ""; }
        if (n.dir) { fail(E.IsADirectory, "\"" + k + "\" is a folder"); return ""; }
        var d = n.data;
        if (d.length >= 3 && d[0] === 0xEF && d[1] === 0xBB && d[2] === 0xBF) d = d.subarray(3);
        var nul = d.indexOf(0);
        if (nul >= 0) d = d.subarray(0, nul);
        return dec.decode(d);
    };
    api.write_text = function (loc, text, append) {
        clearError();
        var r = writeBytes(loc, enc.encode(String(text)), !!append);
        return r < 0 ? r : E.Ok;
    };
    api.persisted_count = function () { clearError(); return 0; };
    api.persisted_get = function (index) { clearError(); fail(E.InvalidArgument, "index " + index + " is outside 0..-1"); return ""; };
    api.persisted_release = function (loc) { clearError(); return fail(E.NotFound, "\"" + loc + "\" was not kept"); };
    api.dialog_is_supported = function (kind) { clearError(); return supported(Math.floor(Number(kind))) ? 1 : 0; };
    api.dialog_is_open = function () { return dialog ? 1 : 0; };
    api.open_file = function (addr) { var rd = new Reader(addr); var o = rd.options(); return startDialog(KIND.Open, o, rd.handle()); };
    api.save_file = function (addr) { var rd = new Reader(addr); var o = rd.options(); return startDialog(KIND.Save, o, rd.handle()); };
    api.pick_folder = function (addr) { var rd = new Reader(addr); var o = rd.options(); return startDialog(KIND.Folder, o, rd.handle()); };
    api.save_buffer = function (addr) {
        clearError();
        var rd = new Reader(addr);
        var buf = nextBuffer();
        var off = rd.f64(), size = rd.f64(), o = rd.options(), handle = rd.handle();
        var len = buf ? buf.length : 0;
        if (size < 0) size = len - off;
        if (!buf || off < 0 || size < 0 || off + size > len)
            return rejectDialog(handle, KIND.SaveBuffer, E.InvalidArgument, "the range is outside the buffer (" + len + " bytes)");
        var bytes = new Uint8Array(buf.subarray(Math.floor(off), Math.floor(off + size)));   // copied now: GML may free it
        return startDialog(KIND.SaveBuffer, o, handle, bytes);
    };
    api.export_file = function (addr) {
        clearError();
        var rd = new Reader(addr);
        var src = rd.str(), o = rd.options(), handle = rd.handle();
        var k = keyOf(src), n = k === null ? null : nodes.get(k);
        if (!n || n.dir) return rejectDialog(handle, KIND.Export, n ? E.IsADirectory : E.NotFound, "\"" + normalize(src) + "\" is not a file");
        return startDialog(KIND.Export, o, handle, new Uint8Array(n.data), baseName(k), n.mime);
    };
    // ExtensionCore calls this every frame once a callback was registered (nothing is ever released here, so its
    // ticker keeps running): the results are delivered now, inside the game's frame
    api.invocation_handler = function (retAddr, retSize) {
        if (!pending.length) return 0;
        var now = pending;
        pending = [];
        for (var i = 0; i < now.length; i++) {
            try { runner.deliver(now[i].callable, now[i].codec, now[i].bytes); }
            catch (ex) { console.error("GMFileManager: a callback failed", ex); if (ex && ex.message === undefined) throw ex; }
        }
        return 0;
    };
    api.queue_buffer = function (addr, size) { bufferQueue.push({ addr: addr, size: Number(size) }); return 1; };

    // free space: the browser's storage estimate (memory is what this file system really uses)
    var freeSpace = 1024 * 1024 * 1024;
    try {
        if (navigator.storage && navigator.storage.estimate) navigator.storage.estimate().then(function (e) {
            if (e && e.quota) freeSpace = Math.max(0, e.quota - (e.usage || 0));
        });
    } catch (ex) { /* keep the guess */ }

    return api;
})();

// ---- the functions GameMaker calls (names as in the extension's function list) ----------------------------------------
function file_manager_get_version() { return GMFM.get_version(); }
function file_manager_last_error_code() { return GMFM.last_error_code(); }
function file_manager_last_error() { return GMFM.last_error(); }
function file_manager_shutdown() { return GMFM.shutdown(); }
function file_manager_get_known_folder(folder) { return GMFM.get_known_folder(folder); }
function file_manager_exists(location) { return GMFM.exists(location); }
function file_manager_is_directory(location) { return GMFM.is_directory(location); }
function file_manager_get_size(location) { return GMFM.get_size(location); }
function __file_manager_get_info(location, ret, retSize) { return GMFM.get_info(location, ret, retSize); }
function __file_manager_list(args, argsSize) { return GMFM.list(args, argsSize); }
function file_manager_child(location, name) { return GMFM.child(location, name); }
function file_manager_parent(location) { return GMFM.parent(location); }
function file_manager_get_free_space(location) { return GMFM.get_free_space(location); }
function file_manager_create_directory(location, recursive) { return GMFM.create_directory(location, recursive); }
function file_manager_create_directory_in(parent, name) { return GMFM.create_directory_in(parent, name); }
function file_manager_create_file_in(parent, name, mime) { return GMFM.create_file_in(parent, name, mime); }
function file_manager_delete(location, recursive) { return GMFM.delete(location, recursive); }
function file_manager_copy(source, destination, overwrite) { return GMFM.copy(source, destination, overwrite); }
function file_manager_move(source, destination, overwrite) { return GMFM.move(source, destination, overwrite); }
function __file_manager_copy_async(args, argsSize) { return GMFM.copy_async(args, argsSize); }
function file_manager_cancel(request) { return GMFM.cancel(request); }
function __file_manager_read(args, argsSize) { return GMFM.read(args, argsSize); }
function __file_manager_write(args, argsSize) { return GMFM.write(args, argsSize); }
function file_manager_read_text(location) { return GMFM.read_text(location); }
function file_manager_write_text(location, text, append) { return GMFM.write_text(location, text, append); }
function file_manager_persisted_count() { return GMFM.persisted_count(); }
function file_manager_persisted_get(index) { return GMFM.persisted_get(index); }
function file_manager_persisted_release(location) { return GMFM.persisted_release(location); }
function file_dialog_is_supported(kind) { return GMFM.dialog_is_supported(kind); }
function file_dialog_is_open() { return GMFM.dialog_is_open(); }
function __file_dialog_open_file(args, argsSize) { return GMFM.open_file(args, argsSize); }
function __file_dialog_save_file(args, argsSize) { return GMFM.save_file(args, argsSize); }
function __file_dialog_pick_folder(args, argsSize) { return GMFM.pick_folder(args, argsSize); }
function __file_dialog_save_buffer(args, argsSize) { return GMFM.save_buffer(args, argsSize); }
function __file_dialog_export_file(args, argsSize) { return GMFM.export_file(args, argsSize); }
function __GMFileManager_invocation_handler(ret, retSize) { return GMFM.invocation_handler(ret, retSize); }
function __GMFileManager_queue_buffer(addr, size) { return GMFM.queue_buffer(addr, size); }
