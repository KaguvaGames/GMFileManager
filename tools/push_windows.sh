#!/bin/bash
# Copies the repo (without .git and build output) to the Windows PC: C:\gmx\gmfilemanager\GMFileManager
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
tar cf - --exclude=.git --exclude=out --exclude='*.dll' --exclude='*.dylib' --exclude='*.zip' . |
    ssh -o BatchMode=yes windowspc "powershell -NoProfile -Command \"New-Item -ItemType Directory -Force C:\gmx\gmfilemanager\GMFileManager | Out-Null; Set-Location C:\gmx\gmfilemanager\GMFileManager; tar xf -\""
