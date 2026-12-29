import os
import sys
import struct

_here = os.path.dirname(os.path.abspath(__file__))
_here_real = os.path.normcase(os.path.realpath(_here))


def _is_project_path(p):
    """True, если p указывает на корень проекта или его подкаталог."""
    if not p:
        return True
    try:
        p_real = os.path.normcase(os.path.realpath(p))
    except OSError:
        return False
    return p_real == _here_real or p_real.startswith(_here_real + os.sep)


# Убираем корень проекта и всё под ним, чтобы math/, time.pyx, font/ и т.п.
# не перекрывали stdlib и site-packages при импорте build/setuptools/wheel.
sys.path = [p for p in sys.path if not _is_project_path(p)]

import glob
import shutil

from setuptools import setup, Extension, find_namespace_packages
from Cython.Build import cythonize
import numpy


STAGE_DIR = os.path.join(_here, "PyForge")
STAGE_EXTS = (".py", ".pyx", ".pxd", ".pyi")
SKIP_DIRS = {
    ".git", ".github", "build", "dist", "wheelhouse", "__pycache__",
    ".venv", "venv", "env", ".env", ".tox", ".nox", ".idea", ".vscode",
    "node_modules", ".pytest_cache", ".mypy_cache", ".ruff_cache",
    "PyForge",
}


def _stage_package():
    """Копирует весь исходный код в PyForge/, чтобы wheel получился как
    site-packages/PyForge/... - с импортами вида `import PyForge.cpu`."""
    if os.path.exists(STAGE_DIR):
        shutil.rmtree(STAGE_DIR, ignore_errors=True)
    os.makedirs(STAGE_DIR, exist_ok=True)

    for root, dirs, files in os.walk(_here):
        dirs[:] = [
            d for d in dirs
            if d not in SKIP_DIRS
            and not d.endswith(".egg-info")
            and not d.startswith(".")
        ]
        rel = os.path.relpath(root, _here)
        for f in files:
            if not f.endswith(STAGE_EXTS):
                continue
            src = os.path.join(root, f)
            dst = (
                os.path.join(STAGE_DIR, f)
                if rel == "."
                else os.path.join(STAGE_DIR, rel, f)
            )
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copy2(src, dst)

            # Копируем SDL2.dll в staged-пакет, чтобы она попала в wheel
            if sys.platform == "win32":
                src_dll = os.path.join(SDL2_LIB_DIR, "SDL2.dll")
                if os.path.isfile(src_dll):
                    dst_dll = os.path.join(STAGE_DIR, "_sdl2", "SDL2.dll")
                    os.makedirs(os.path.dirname(dst_dll), exist_ok=True)
                    shutil.copy2(src_dll, dst_dll)


def _cleanup():
    shutil.rmtree(STAGE_DIR, ignore_errors=True)

SDL2_ROOT = os.path.join(_here, ".sdl2-install")
SDL2_INCLUDE = os.path.join(SDL2_ROOT, "include", "SDL2")

_POINTER_BITS = struct.calcsize("P") * 8


def _sdl2_lib_dir():
    base = os.path.join(SDL2_ROOT, "lib")
    # Windows VC-zip: lib\x64 и lib\x86
    if os.path.isdir(os.path.join(base, "x64")) or os.path.isdir(os.path.join(base, "x86")):
        arch = "x64" if _POINTER_BITS == 64 else "x86"
        return os.path.join(base, arch)
    # Linux/macOS: lib/ напрямую
    return base


SDL2_LIB_DIR = _sdl2_lib_dir()

def _is_android():
    return (
        "android" in sys.platform
        or os.environ.get("ANDROID_ROOT") is not None
        or os.environ.get("CIBW_PLATFORM") == "android"
    )

def _build_extensions():
    """Extension'ы из staged .pyx: PyForge.cpu.game3D.camera и т.п."""
    sources = glob.glob(os.path.join(STAGE_DIR, "**", "*.pyx"), recursive=True)
    extensions = []
    for src in sources:
        rel = os.path.relpath(src, STAGE_DIR)
        module_name = "PyForge." + rel[:-4].replace(os.sep, ".").replace("/", ".")

        libraries = ["SDL2"]
        extra_link_args = []
        if _is_android():
            # системные библиотеки, нужные статической SDL2 на Android
            libraries += ["log", "android", "GLESv1_CM", "GLESv2", "OpenSLES", "dl"]
            extra_link_args += ["-Wl,--no-undefined"]

        extensions.append(
            Extension(
                module_name,
                [os.path.relpath(src, _here)],
                include_dirs=[
                    numpy.get_include(),
                    STAGE_DIR,
                    _here,
                    SDL2_INCLUDE,
                ],
                library_dirs=[SDL2_LIB_DIR],
                libraries=libraries,
                extra_link_args=extra_link_args,
            )
        )
    return extensions


def main():
    os.chdir(_here)
    _stage_package()
    try:
        subpackages = find_namespace_packages(where=STAGE_DIR, include=["*"])
        packages = ["PyForge"] + ["PyForge." + p for p in subpackages]

        setup(
    name="PyForge",
    version="0.1.0",
    packages=packages,
    package_dir={"": "."},
    include_package_data=True,
    package_data={"PyForge._sdl2": ["*.dll"]},
    ext_modules=cythonize(
        _build_extensions(),
        language_level=3,
        annotate=False,
        include_path=[_here, STAGE_DIR],
    ),
    python_requires=">=3.11",
    zip_safe=False,
)
    finally:
        _cleanup()


if __name__ == "__main__":
    main()
