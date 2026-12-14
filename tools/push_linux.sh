#!/bin/bash
# Copies the repo (without .git and build output) to the Ubuntu VM (ssh ubuntuvm): ~/Github/GMFileManager
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
tar cf - --exclude=.git --exclude=out --exclude='*.dll' --exclude='*.dylib' --exclude='*.zip' --exclude='*.so' . |
    ssh -o BatchMode=yes ubuntuvm 'mkdir -p ~/Github/GMFileManager && cd ~/Github/GMFileManager && tar xf - 2>/dev/null'
