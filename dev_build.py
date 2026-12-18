import os
import sys
import subprocess
import urllib.request
import zipfile
import shutil
import platform
import glob

HERE = os.path.dirname(os.path.abspath(__file__))
SDL2_ROOT = os.path.join(HERE, ".sdl2-install")
SDL2_VERSION = "2.32.10"


def _has_sdl2():
    header = os.path.join(SDL2_ROOT, "include", "SDL2", "SDL.h")
    lib_dir = os.path.join(SDL2_ROOT, "lib")

    if not os.path.isfile(header):
        print(f"[SDL2] _has_sdl2: нет {header}")
        return False
    if not os.path.isdir(lib_dir):
        print(f"[SDL2] _has_sdl2: нет папки {lib_dir}")
        return False

    libs = os.listdir(lib_dir)
    print(f"[SDL2] _has_sdl2: lib = {libs}")

    has_lib = any(f.lower().startswith(("libsdl2", "sdl2")) for f in libs)
    has_dll = any(f.lower() == "sdl2.dll" for f in libs) if platform.system() == "Windows" else True
    return has_lib and has_dll


def _download_windows():
    url = f"https://libsdl.org/release/SDL2-devel-{SDL2_VERSION}-VC.zip"
    print(f"[SDL2] Windows: качаю {url}")
    zip_path = os.path.join(HERE, f"SDL2-devel-{SDL2_VERSION}-VC.zip")
    urllib.request.urlretrieve(url, zip_path)

    tmp_dir = os.path.join(HERE, "_sdl2_tmp")
    shutil.rmtree(tmp_dir, ignore_errors=True)
    with zipfile.ZipFile(zip_path) as zf:
        zf.extractall(tmp_dir)

    # Ищем SDL.h рекурсивно. Приоритет — папка с именем SDL2.
    all_sdl_h = glob.glob(os.path.join(tmp_dir, "**", "SDL.h"), recursive=True)
    if not all_sdl_h:
        raise RuntimeError("В архиве SDL2 не найден SDL.h")

    preferred = [p for p in all_sdl_h if os.path.basename(os.path.dirname(p)) == "SDL2"]
    chosen = preferred[0] if preferred else all_sdl_h[0]
    inc_src_dir = os.path.dirname(chosen)  # папка, где лежит SDL.h

    # Чистим старую установку
    if os.path.exists(SDL2_ROOT):
        shutil.rmtree(SDL2_ROOT)

    # Копируем папку с SDL.h в .sdl2-install/include/SDL2
    inc_dst = os.path.join(SDL2_ROOT, "include", "SDL2")
    os.makedirs(os.path.dirname(inc_dst), exist_ok=True)
    shutil.copytree(inc_src_dir, inc_dst)

    # Ищем lib/x64 (или lib/x86) рекурсивно
    lib_candidates = glob.glob(os.path.join(tmp_dir, "**", "lib", "x64"), recursive=True)
    if not lib_candidates:
        lib_candidates = glob.glob(os.path.join(tmp_dir, "**", "lib", "x86"), recursive=True)
    if not lib_candidates:
        raise RuntimeError("В архиве SDL2 не найдена папка lib/x64 или lib/x86")

    lib_src = lib_candidates[0]
    lib_dst = os.path.join(SDL2_ROOT, "lib")
    os.makedirs(lib_dst, exist_ok=True)
    for f in os.listdir(lib_src):
        if f.lower().endswith((".lib", ".dll")):
            shutil.copy2(os.path.join(lib_src, f), os.path.join(lib_dst, f))

    print("[SDL2] После копирования:")
    print("  include/SDL2/SDL.h :", os.path.isfile(os.path.join(inc_dst, "SDL.h")))
    print("  lib                :", os.listdir(lib_dst))

    shutil.rmtree(tmp_dir, ignore_errors=True)
    os.remove(zip_path)

def _install_linux():
    if shutil.which("apt-get"):
        r = subprocess.run(["dpkg", "-s", "libsdl2-dev"], capture_output=True)
        if r.returncode == 0:
            print("[SDL2] Linux: libsdl2-dev уже установлен (системный)")
    _build_from_source()


def _install_macos():
    if shutil.which("brew"):
        r = subprocess.run(["brew", "list", "sdl2"], capture_output=True)
        if r.returncode == 0:
            print("[SDL2] macOS: sdl2 уже установлен через brew (системный)")
    _build_from_source()


def _build_from_source():
    """Скачивает исходники SDL2 и собирает статическую библиотеку в .sdl2-install."""
    import tarfile
    url = f"https://www.libsdl.org/release/SDL2-{SDL2_VERSION}.tar.gz"
    print(f"[SDL2] Качаю исходники {url}")
    tgz = os.path.join(HERE, f"SDL2-{SDL2_VERSION}.tar.gz")
    urllib.request.urlretrieve(url, tgz)

    tmp = os.path.join(HERE, "_sdl2_src")
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp, exist_ok=True)
    with tarfile.open(tgz) as tf:
        tf.extractall(tmp)

    src = os.path.join(tmp, f"SDL2-{SDL2_VERSION}")
    build = os.path.join(src, "build")

    subprocess.check_call([
        "cmake", "-S", src, "-B", build,
        "-DCMAKE_BUILD_TYPE=Release",
        "-DSDL_STATIC=ON", "-DSDL_SHARED=OFF",
        f"-DCMAKE_INSTALL_PREFIX={SDL2_ROOT}",
    ])
    subprocess.check_call(["cmake", "--build", build, "--config", "Release"])
    subprocess.check_call(["cmake", "--install", build, "--config", "Release"])

    shutil.rmtree(tmp, ignore_errors=True)
    os.remove(tgz)


def ensure_sdl2():
    if _has_sdl2():
        print(f"[SDL2] Найдено в {SDL2_ROOT}")
        return

    system = platform.system()
    if system == "Windows":
        _download_windows()
    elif system == "Linux":
        _install_linux()
    elif system == "Darwin":
        _install_macos()
    else:
        raise RuntimeError(f"Неподдерживаемая платформа: {system}")

    if not _has_sdl2():
        raise RuntimeError(f"SDL2 не установился в {SDL2_ROOT}. Проверь лог выше.")


def _copy_dll_next_to_pyd():
    """Копирует SDL2.dll в PyForge/_sdl2/, чтобы Windows-загрузчик её нашёл."""
    if platform.system() != "Windows":
        return
    import struct
    arch = "x64" if struct.calcsize("P") == 8 else "x86"
    src = os.path.join(SDL2_ROOT, "lib", arch, "SDL2.dll")
    if not os.path.isfile(src):
        src = os.path.join(SDL2_ROOT, "lib", "SDL2.dll")  # плоская установка (как в _download_windows)
    if not os.path.isfile(src):
        print(f"[SDL2] WARN: SDL2.dll не найден ни в lib/{arch}, ни в lib/")
        return
    dst_dir = os.path.join(HERE, "_sdl2")
    if not os.path.isdir(dst_dir):
        print(f"[SDL2] WARN: нет папки {dst_dir} — некуда копировать DLL")
        return
    shutil.copy2(src, os.path.join(dst_dir, "SDL2.dll"))
    print(f"[SDL2] SDL2.dll -> {os.path.join(dst_dir, 'SDL2.dll')}")


if __name__ == "__main__":
    ensure_sdl2()
    _copy_dll_next_to_pyd()
    sys.exit(subprocess.call(
        [sys.executable, os.path.join(HERE, "dev_setup.py"), "build_ext", "--inplace", "--force"],
        cwd=HERE,
    ))