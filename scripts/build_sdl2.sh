#!/usr/bin/env bash
set -euo pipefail

SDL2_VERSION="${SDL2_VERSION:-2.32.10}"
PLATFORM="${CIBW_PLATFORM:-}"

if [ -z "$PLATFORM" ]; then
    case "$(uname -s 2>/dev/null || echo Linux)" in
        Linux*)                 PLATFORM=linux ;;
        Darwin*)                PLATFORM=macos ;;
        MINGW*|MSYS*|CYGWIN*)   PLATFORM=windows ;;
        *)                      PLATFORM=linux ;;
    esac
fi

if [ -d "/project" ]; then
    INSTALL_ROOT="/project/.sdl2-install"
elif [ -n "${GITHUB_WORKSPACE:-}" ]; then
    INSTALL_ROOT="${GITHUB_WORKSPACE}/.sdl2-install"
else
    INSTALL_ROOT="$(pwd)/.sdl2-install"
fi

echo "[SDL2] platform=$PLATFORM install_root=$INSTALL_ROOT"

rm -rf "$INSTALL_ROOT"
mkdir -p "$INSTALL_ROOT/lib" "$INSTALL_ROOT/include/SDL2"

# ANDROID
if [ "$PLATFORM" = "android" ]; then
    echo "[SDL2] Android: сборка через NDK"
    : "${ANDROID_NDK_HOME:?ANDROID_NDK_HOME не задан}"
    ABI="${ANDROID_ABI:-arm64-v8a}"
    API="${ANDROID_API_LEVEL:-21}"

    if [ ! -d "/tmp/SDL2-${SDL2_VERSION}" ]; then
        curl -L "https://www.libsdl.org/release/SDL2-${SDL2_VERSION}.tar.gz" -o /tmp/sdl2.tar.gz
        tar -xzf /tmp/sdl2.tar.gz -C /tmp
    fi
    cd "/tmp/SDL2-${SDL2_VERSION}"
    cmake -S . -B "build-$ABI" \
        -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" \
        -DANDROID_ABI="$ABI" \
        -DANDROID_PLATFORM="android-$API" \
        -DCMAKE_BUILD_TYPE=Release \
        -DSDL_STATIC=ON -DSDL_SHARED=OFF \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DCMAKE_INSTALL_PREFIX="$INSTALL_ROOT"
    cmake --build "build-$ABI" -j"$(nproc 2>/dev/null || echo 2)"
    cmake --install "build-$ABI"

# WINDOWS
elif [ "$PLATFORM" = "windows" ]; then
    echo "[SDL2] Windows: VC-zip"
    URL="https://libsdl.org/release/SDL2-devel-${SDL2_VERSION}-VC.zip"
    ZIP="/tmp/sdl2-vc.zip"; TMP="/tmp/sdl2-vc"
    curl -L "$URL" -o "$ZIP"
    rm -rf "$TMP" && mkdir -p "$TMP"
    if command -v unzip >/dev/null 2>&1; then
        unzip -q -o "$ZIP" -d "$TMP"
    elif command -v python3 >/dev/null 2>&1; then
        python3 -m zipfile -e "$ZIP" "$TMP"
    else
        python -m zipfile -e "$ZIP" "$TMP"
    fi

    ROOT="$TMP/SDL2-${SDL2_VERSION}"
    [ -d "$ROOT" ] || ROOT="$(find "$TMP" -maxdepth 1 -mindepth 1 -type d | head -n1)"

    # include: либо include/SDL2/*, либо плоско include/*.h
    mkdir -p "$INSTALL_ROOT/include/SDL2"
    if [ -d "$ROOT/include/SDL2" ]; then
        cp -a "$ROOT/include/SDL2/"* "$INSTALL_ROOT/include/SDL2/"
    else
        cp -a "$ROOT/include/"*.h "$INSTALL_ROOT/include/SDL2/"
        for sub in "$ROOT/include/"*/; do
            [ -d "$sub" ] && cp -a "$sub"* "$INSTALL_ROOT/include/SDL2/" 2>/dev/null || true
        done
    fi

    # lib: x64 и x86 в подпапки
    for arch in x64 x86; do
        if [ -d "$ROOT/lib/$arch" ]; then
            mkdir -p "$INSTALL_ROOT/lib/$arch"
            cp -a "$ROOT/lib/$arch/"*.lib "$INSTALL_ROOT/lib/$arch/"
            cp -a "$ROOT/lib/$arch/"*.dll "$INSTALL_ROOT/lib/$arch/"
        fi
    done

    # x64 плоско - для локальной 64-битной сборки (dev_build.py)
    cp -a "$INSTALL_ROOT/lib/x64/"*.lib "$INSTALL_ROOT/lib/" 2>/dev/null || true

# LINUX / MACOS
else
    echo "[SDL2] $PLATFORM: сборка из исходников"
    SRC="/tmp/SDL2-${SDL2_VERSION}"
    if [ ! -d "$SRC" ]; then
        curl -L "https://www.libsdl.org/release/SDL2-${SDL2_VERSION}.tar.gz" -o /tmp/sdl2.tar.gz
        tar -xzf /tmp/sdl2.tar.gz -C /tmp
    fi
    cd "$SRC"
    JOBS="$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 2)"
    cmake -S . -B build \
        -DCMAKE_BUILD_TYPE=Release \
        -DSDL_STATIC=ON -DSDL_SHARED=OFF \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DCMAKE_INSTALL_PREFIX="$INSTALL_ROOT"
    cmake --build build -j"$JOBS"
    cmake --install build
fi

echo "[SDL2] === $INSTALL_ROOT/lib ==="
ls -l "$INSTALL_ROOT/lib" || true
echo "[SDL2] === $INSTALL_ROOT/lib/x64 ==="
ls -l "$INSTALL_ROOT/lib/x64" 2>/dev/null || echo "(нет)"
echo "[SDL2] === $INSTALL_ROOT/lib/x86 ==="
ls -l "$INSTALL_ROOT/lib/x86" 2>/dev/null || echo "(нет)"
echo "[SDL2] === include/SDL2/SDL.h ==="
ls -l "$INSTALL_ROOT/include/SDL2/SDL.h" 2>/dev/null || echo "(нет)"
echo "[SDL2] DONE"