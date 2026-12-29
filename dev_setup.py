import glob, os
from setuptools import setup, Extension, find_namespace_packages
from Cython.Build import cythonize

SDL2_ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".sdl2-install")

def build_extensions():
    sources = glob.glob("**/*.pyx", recursive=True)
    extensions = []
    for src in sources:
        module_name = "PyForge." + src[:-4].replace("\\", "/").replace("/", ".")
        extensions.append(Extension(
    module_name,
    [src],
    include_dirs=[
        ".",
        os.path.join(SDL2_ROOT, "include", "SDL2"),
    ],
    library_dirs=[os.path.join(SDL2_ROOT, "lib")],
    libraries=["SDL2"],
))
    return extensions

def _copy_sdl2_dll():
    import shutil, struct, platform
    if platform.system() != "Windows":
        return
    arch = "x64" if struct.calcsize("P") == 8 else "x86"
    src = os.path.join(SDL2_ROOT, "lib", arch, "SDL2.dll")
    if not os.path.isfile(src):
        src = os.path.join(SDL2_ROOT, "lib", "SDL2.dll")
    if not os.path.isfile(src):
        return
    # куда кладём — рядом с .pyd
    dst_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "_sdl2")
    if not os.path.isdir(dst_dir):
        return
    shutil.copy2(src, os.path.join(dst_dir, "SDL2.dll"))

def main():
    _copy_sdl2_dll()
    subpackages = find_namespace_packages(where=".", include=["*"])
    packages = ["PyForge"] + ["PyForge." + p for p in subpackages]

    setup(
        name="PyForge",
        version="0.1.0",
        packages=packages,
        package_dir={"PyForge": "."}, 
        package_data={"PyForge._sdl2": ["*.dll"]},
        include_package_data=True,
        ext_modules=cythonize(
            build_extensions(),
            language_level=3,
            annotate=True,
            force=True,
            include_path=["..", "."]
        ),
        python_requires=">=3.12",
        zip_safe=False,
    )


if __name__ == "__main__":
    main()