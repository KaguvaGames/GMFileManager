#!/usr/bin/env python3
"""Presses the keys in GMFileManager's dialog checks on Linux (X11 session). Needs only libX11 and libXtst.

Finds windows titled "GMFM test*" (the desktop portal's file choosers), reads <Temp>/gmfm_dialog_cmd.txt, which the
autotest writes before each dialog, and presses Enter, Esc, or Ctrl+L + a file name + Enter.
Usage: python3 fm_dialog_helper.py [seconds]   (run next to the game started with GMFM_AUTOTEST=1 GMFM_DIALOG_TEST=1)
"""
import ctypes as C
import os
import sys
import time

X = C.CDLL("libX11.so.6")
T = C.CDLL("libXtst.so.6")
W, P = C.c_ulong, C.c_void_p
X.XOpenDisplay.restype = P
X.XOpenDisplay.argtypes = [C.c_char_p]
X.XDefaultRootWindow.restype = W
X.XDefaultRootWindow.argtypes = [P]
X.XInternAtom.restype = W
X.XInternAtom.argtypes = [P, C.c_char_p, C.c_int]
X.XGetWindowProperty.argtypes = [P, W, W, C.c_long, C.c_long, C.c_int, W, C.POINTER(W), C.POINTER(C.c_int),
                                 C.POINTER(W), C.POINTER(W), C.POINTER(P)]
X.XFree.argtypes = [P]
X.XFlush.argtypes = [P]
X.XSendEvent.argtypes = [P, W, C.c_int, C.c_long, P]
X.XStringToKeysym.restype = W
X.XStringToKeysym.argtypes = [C.c_char_p]
X.XKeysymToKeycode.restype = C.c_ubyte
X.XKeysymToKeycode.argtypes = [P, W]
X.XkbKeycodeToKeysym.restype = W
X.XkbKeycodeToKeysym.argtypes = [P, C.c_ubyte, C.c_uint, C.c_uint]
T.XTestFakeKeyEvent.argtypes = [P, C.c_uint, C.c_int, W]
IGNORE = C.CFUNCTYPE(C.c_int, P, P)(lambda d, e: 0)  # a window may close while it is being read
X.XSetErrorHandler(IGNORE)


class ClientMessage(C.Structure):
    _fields_ = [("type", C.c_int), ("serial", W), ("send_event", C.c_int), ("display", P), ("window", W),
                ("message_type", W), ("format", C.c_int), ("data", C.c_long * 5), ("pad", C.c_long * 12)]


d = X.XOpenDisplay(None)
if not d:
    sys.exit("no X display")
root = X.XDefaultRootWindow(d)


def atom(name):
    return X.XInternAtom(d, name.encode(), 0)


def prop(win, name):
    t, f, n, left, data = W(), C.c_int(), W(), W(), P()
    if X.XGetWindowProperty(d, win, atom(name), 0, 4096, 0, 0, C.byref(t), C.byref(f), C.byref(n), C.byref(left),
                            C.byref(data)) != 0 or not data:
        return None
    r = list(C.cast(data, C.POINTER(W))[:n.value]) if f.value == 32 else C.string_at(data, n.value).decode("utf-8", "replace")
    X.XFree(data)
    return r


def dialogs():
    return [(w, t) for w in prop(root, "_NET_CLIENT_LIST") or [] for t in [prop(w, "_NET_WM_NAME")]
            if isinstance(t, str) and t.startswith("GMFM test")]


def activate(win):
    e = ClientMessage(type=33, send_event=1, display=d, window=win, message_type=atom("_NET_ACTIVE_WINDOW"), format=32)
    e.data[0] = 2
    X.XSendEvent(d, root, 0, (1 << 19) | (1 << 20), C.byref(e))
    X.XFlush(d)
    time.sleep(0.6)


def key(name, *mods):
    sym = X.XStringToKeysym(name.encode())
    code = X.XKeysymToKeycode(d, sym)
    if X.XkbKeycodeToKeysym(d, code, 0, 0) != sym:
        mods = mods + ("Shift_L",)
    codes = [X.XKeysymToKeycode(d, X.XStringToKeysym(m.encode())) for m in mods]
    for c in codes:
        T.XTestFakeKeyEvent(d, c, 1, 0)
    T.XTestFakeKeyEvent(d, code, 1, 0)
    T.XTestFakeKeyEvent(d, code, 0, 0)
    for c in codes:
        T.XTestFakeKeyEvent(d, c, 0, 0)
    X.XFlush(d)
    time.sleep(0.04)


NAMES = {"_": "underscore", ".": "period", "-": "minus", "/": "slash", " ": "space"}
cmd_file = os.path.join(os.environ.get("TMPDIR", "/tmp"), "gmfm_dialog_cmd.txt")
end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 180)
tries, due = {}, {}
while time.time() < end:
    time.sleep(0.5)
    for win, title in dialogs():
        # A slow dialog gets GNOME's "not responding" box, whose default button kills it: give it time to load, and
        # press only while the dialog itself has the focus.
        if win not in due:
            due[win] = time.time() + 6
            activate(win)
        if time.time() < due[win] or tries.get(win, 0) >= 8:
            continue
        if (prop(root, "_NET_ACTIVE_WINDOW") or [0])[0] != win:
            activate(win)
            due[win] = time.time() + 1
            continue
        tries[win] = tries.get(win, 0) + 1
        due[win] = time.time() + 8
        cmd = open(cmd_file, encoding="utf-8").read().strip()
        print(f"{title}: {cmd} (try {tries[win]})", flush=True)
        if cmd == "ESC":
            key("Escape")
        elif cmd.startswith("TYPE ") and tries[win] == 1:
            key("l", "Control_L")
            time.sleep(4)  # the name field opens late on a busy machine and loses the first letters
            for attempt in range(2):  # so type it twice: the second time the field is open for sure
                key("a", "Control_L")
                for ch in cmd[5:]:
                    key(NAMES.get(ch, ch))
                    time.sleep(0.1)
                time.sleep(3)
            key("Return")
        else:
            key("Return")
