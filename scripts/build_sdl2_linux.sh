#!/usr/bin/env bash
set -euo pipefail

SDL2_VERSION="2.32.10"
INSTALL="/project/.sdl2-install"

# В manylinux используется yum/dnf (CentOS/AlmaLinux)
if command -v yum >/dev/null 2>&1; then
    yum install -y SDL2-devel
elif command -v dnf >/dev/null 2>&1; then
    dnf install -y SDL2-devel
fi

mkdir -p "$INSTALL/lib" "$INSTALL/include"
cp -a /usr/lib64/libSDL2* "$INSTALL/lib/" 2>/dev/null || true
cp -a /usr/lib/x86_64-linux-gnu/libSDL2* "$INSTALL/lib/" 2>/dev/null || true
cp -a /usr/include/SDL2 "$INSTALL/include/" 2>/dev/null || true

echo "=== SDL2 installed: ==="
ls -l "$INSTALL/lib"
ls -d "$INSTALL/include/SDL2"