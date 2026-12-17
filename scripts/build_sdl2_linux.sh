#!/usr/bin/env bash
set -euo pipefail

INSTALL="/project/.sdl2-install"

if command -v yum >/dev/null 2>&1; then
    yum install -y SDL2-devel
elif command -v dnf >/dev/null 2>&1; then
    dnf install -y SDL2-devel
fi

mkdir -p "$INSTALL/lib" "$INSTALL/include/SDL2"

for d in /usr/lib64 /usr/lib /usr/lib/x86_64-linux-gnu /usr/lib/aarch64-linux-gnu /usr/lib/i386-linux-gnu; do
    [ -d "$d" ] && cp -a "$d"/libSDL2* "$INSTALL/lib/" 2>/dev/null || true
done

cp -a /usr/include/SDL2/* "$INSTALL/include/SDL2/" 2>/dev/null || true

if [ ! -e "$INSTALL/lib/libSDL2.so" ]; then
    for f in "$INSTALL/lib"/libSDL2-*.so.*; do
        [ -e "$f" ] || continue
        ln -sf "$(basename "$f")" "$INSTALL/lib/libSDL2.so"
        break
    done
fi

echo "=== libSDL2 in $INSTALL/lib ==="
ls -l "$INSTALL/lib" || true

if [ ! -e "$INSTALL/lib/libSDL2.so" ] && [ ! -e "$INSTALL/lib/libSDL2.a" ]; then
    echo "ERROR: libSDL2.so / libSDL2.a не найден — SDL2-devel не установился" >&2
    exit 1
fi