from PyForge.base.logger import printError, printInfo
from typing import Final, overload
from ._sdl2.sdl import SDL_INIT_TIMER, SDL_Init, SDL_INIT_AUDIO, SDL_INIT_VIDEO, SDL_INIT_JOYSTICK, SDL_INIT_HAPTIC, SDL_INIT_GAMECONTROLLER, SDL_INIT_EVENTS, SDL_INIT_SENSOR
from ._sdl2.error import SDL_GetError
import sys
import os

if sys.platform == "win32":
    _dll_dir = os.path.join(os.path.dirname(__file__), "_sdl2")
    if os.path.isdir(_dll_dir):
        os.add_dll_directory(_dll_dir)

try:
    import multiprocessing
    _multiprocessing_activ = True
except Exception:
    multiprocessing = None
    _multiprocessing_activ = False

_InitializedDevices: int = 0

def initSDL2() -> int:
    global _InitializedDevices
    if SDL_Init(SDL_INIT_TIMER) == 0: # таймеры
        _InitializedDevices = _InitializedDevices | SDL_INIT_TIMER
        printInfo("[+] SDL_INIT_TIMER Успешно")
    else:
        printInfo(f"[-] SDL_INIT_TIMER Ошибка {SDL_GetError()}")
    if SDL_Init(SDL_INIT_AUDIO) == 0: # звук
        _InitializedDevices = _InitializedDevices | SDL_INIT_AUDIO
        printInfo("[+] SDL_INIT_AUDIO Успешно")
    else:
        printInfo(f"[-] SDL_INIT_AUDIO Ошибка {SDL_GetError()}")
    if SDL_Init(SDL_INIT_VIDEO) == 0: # видео + окна + события
        _InitializedDevices = _InitializedDevices | SDL_INIT_VIDEO
        printInfo("[+] SDL_INIT_VIDEO Успешно")
    else:
        printInfo(f"[-] SDL_INIT_VIDEO Ошибка {SDL_GetError()}")
    if SDL_Init(SDL_INIT_JOYSTICK) == 0: # джойстики
        _InitializedDevices = _InitializedDevices | SDL_INIT_JOYSTICK
        printInfo("[+] SDL_INIT_JOYSTICK Успешно")
    else:
        printInfo(f"[-] SDL_INIT_JOYSTICK Ошибка {SDL_GetError()}")
    if SDL_Init(SDL_INIT_HAPTIC) == 0: # вибрация
        _InitializedDevices = _InitializedDevices | SDL_INIT_HAPTIC
        printInfo("[+] SDL_INIT_HAPTIC Успешно")
    else:
        printInfo(f"[-] SDL_INIT_HAPTIC Ошибка {SDL_GetError()}")
    if SDL_Init(SDL_INIT_GAMECONTROLLER) == 0: # геймпады
        _InitializedDevices = _InitializedDevices | SDL_INIT_GAMECONTROLLER
        printInfo("[+] SDL_INIT_GAMECONTROLLER Успешно")
    else:
        printInfo(f"[-] SDL_INIT_GAMECONTROLLER Ошибка {SDL_GetError()}")
    if SDL_Init(SDL_INIT_EVENTS) == 0: # очередь событий
        _InitializedDevices = _InitializedDevices | SDL_INIT_EVENTS
        printInfo("[+] SDL_INIT_EVENTS Успешно")
    else:
        printInfo(f"[-] SDL_INIT_EVENTS Ошибка {SDL_GetError()}")
    if SDL_Init(SDL_INIT_SENSOR) == 0: # датчики
        _InitializedDevices = _InitializedDevices | SDL_INIT_SENSOR
        printInfo("[+] SDL_INIT_SENSOR Успешно")
    else:
        printInfo(f"[-] SDL_INIT_SENSOR Ошибка {SDL_GetError()}")
    return _InitializedDevices

def init() -> int:
    """
    Инициализирует multiprocessing и сборку под pyinstaller
    так же полность sdl2 и вывод константы через | которые удалось инициализировать.
    """
    global _multiprocessing_activ
    if _multiprocessing_activ:
        multiprocessing.freeze_support()
    if getattr(sys, 'frozen', False):
        os.environ['PATH'] = sys._MEIPASS + os.pathsep + os.environ['PATH']
    return initSDL2()

@overload
def getInitializedDevices(const: int) -> bool:
    """
    Принимаем константу SDL_INIT_* и возвращает bool (совпало ли)
    """

def getInitializedDevices() -> int:
    """
    Возвращает число из инцилизированных дивайстов
    """

def getInitializedDevices(const: int | None = None) -> bool | int:
    global _InitializedDevices
    if const is None:
        return _InitializedDevices
    elif isinstance(const, int):
        return (const & _InitializedDevices) == const
    else:
        raise ValueError

from .__info__ import __version__

def is_admin():
    if sys.platform == "win32":
        try:
            import ctypes
            return ctypes.windll.shell32.IsUserAnAdmin()
        except:
            return False
    elif sys.platform == "darwin" or sys.platform.startswith("linux"):
        return os.geteuid() == 0
    else: # Для других ОС, предполагаем, что не админ
        return False

'''
if _multiprocessing_activ:
    import easel.window
else:
    import easel.strukture as window
'''
try:
    from .easel.window_processing import Window
except:
    from .easel.window import Window

from .easel.app import App
from .mods.mod import FrameMod

from .easel.scene import Scene
