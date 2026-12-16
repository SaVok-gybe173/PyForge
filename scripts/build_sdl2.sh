#!/usr/bin/env bash
set -euo pipefail

SDL2_VERSION="2.32.0"
SDL2_URL="https://www.libsdl.org/release/SDL2-${SDL2_VERSION}.tar.gz"
INSTALL_DIR="/tmp/sdl2-install"

# Скачиваем и распаковываем SDL2
curl -L "$SDL2_URL" -o /tmp/sdl2.tar.gz
tar -xzf /tmp/sdl2.tar.gz -C /tmp
cd "/tmp/SDL2-${SDL2_VERSION}"

if [[ "${CIBW_PLATFORM:-}" == "android" ]]; then
    # Сборка для Android через ndk-build
    # NDK и ndk-build уже доступны в окружении cibuildwheel
    export NDK_MODULE_PATH="$(dirname "$PWD")"
    ndk-build APP_MODULES="SDL2 SDL2_main" \
              NDK_LIBS_OUT="$INSTALL_DIR/lib" \
              NDK_OUT="$INSTALL_DIR/obj"
    # Копируем заголовки
    mkdir -p "$INSTALL_DIR/include"
    cp -r include/* "$INSTALL_DIR/include/"
else
    # Сборка для десктопа (Linux/macOS/Windows)
    mkdir -p build && cd build
    cmake .. -DCMAKE_BUILD_TYPE=Release \
             -DSDL_STATIC=ON \
             -DSDL_SHARED=OFF \
             -DCMAKE_INSTALL_PREFIX="$INSTALL_DIR"
    cmake --build . --config Release
    cmake --install . --config Release
fi

echo "SDL2 installed to $INSTALL_DIR"