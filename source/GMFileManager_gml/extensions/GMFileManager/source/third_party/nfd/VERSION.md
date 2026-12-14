nativefiledialog-extended 1.4.1 (https://github.com/btzy/nativefiledialog-extended, tag v1.4.1, commit 73ed723),
zlib licence (LICENSE). Only src/ and the two public headers are kept. One local change, in src/nfd_portal.cpp
(ReadResponseResults): portal response 2 is a cancel, not an error, because GNOME answers 2 when the player closes the
dialog with Esc or its X (seen on Ubuntu 24.04, 2026-12-12). A dialog process that dies also answers 2.
Built into GMFileManager's own library by ../CMakeLists.txt: nfd_win.cpp (Windows), nfd_cocoa.m (macOS),
nfd_portal.cpp (Linux, xdg-desktop-portal over D-Bus: no GTK needed at run time, needs libdbus-1).
