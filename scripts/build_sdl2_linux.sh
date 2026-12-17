#!/usr/bin/env bash
set -euo pipefail

SDL2_VERSION="2.32.10"
INSTALL="/project/.sdl2-install"

if command -v yum >/dev/null 2>&1; then
    yum install -y SDL2-devel
elif command -v dnf >/dev/null 2>&1; then
    dnf install -y SDL2-devel
fi

mkdir -p "$INSTALL/lib" "$INSTALL/include/SDL2"

for d in /usr/lib64 /usr/lib /usr/lib/x86_64-linux-gnu /usr/lib/aarch64-linux-gnu /usr/lib/i386-linux-gnu; do
    if [ -d "$d" ]; then
        cp -a "$d"/libSDL2* "$INSTALL/lib/" 2>/dev/null || true
    fi
done

cp -a /usr/include/SDL2/* "$INSTALL/include/SDL2/" 2>/dev/null || true


echo "=== SDL2 lib ==="
ls -l "$INSTALL/lib" || true


if [ ! -e "$INSTALL/lib/libSDL2.so" ] && [ -e "$INSTALL/lib/libSDL2-2.0.so.0" ]; then
    ln -s libSDL2-2.0.so.0 "$INSTALL/lib/libSDL2.so"
    echo "Created symlink libSDL2.so -> libSDL2-2.0.so.0"
fi

echo "=== SDL2 include ==="
ls "$INSTALL/include/SDL2" || true


if [ ! -e "$INSTALL/lib/libSDL2.so" ] && [ ! -e "$INSTALL/lib/libSDL2.a" ]; then
    echo "ERROR: libSDL2.so / libSDL2.a не найден" >&2
    exit 1
fi