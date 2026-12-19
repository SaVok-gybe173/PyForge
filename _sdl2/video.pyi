# вся документация взята с https://github.com/libsdl-org/SDL/blob/SDL2/include/SDL_video.h

import sdl2
sdl2.SDL_WINDOWPOS_CENTERED_DISPLAY

SDL_WINDOWPOS_UNDEFINED_MASK = 0x1FFF0000
SDL_WINDOWPOS_UNDEFINED_DISPLAY = lambda x: (SDL_WINDOWPOS_UNDEFINED_MASK | x)
SDL_WINDOWPOS_UNDEFINED = SDL_WINDOWPOS_UNDEFINED_DISPLAY(0)
SDL_WINDOWPOS_ISUNDEFINED = lambda x: ((x & 0xFFFF0000) == SDL_WINDOWPOS_UNDEFINED_MASK)

SDL_WINDOWPOS_CENTERED_MASK = 0x2FFF0000
SDL_WINDOWPOS_CENTERED_DISPLAY = lambda x: (SDL_WINDOWPOS_CENTERED_MASK | x)
SDL_WINDOWPOS_CENTERED = SDL_WINDOWPOS_CENTERED_DISPLAY(0)
SDL_WINDOWPOS_ISCENTERED = lambda x: ((x & 0xFFFF0000) == SDL_WINDOWPOS_CENTERED_MASK)

from typing import Final, Callable

# 
# Структура, определяющая режим отображения
# 
# sa SDL_GetNumDisplayModes
# sa SDL_GetDisplayMode
# sa SDL_GetDesktopDisplayMode
# sa SDL_GetCurrentDisplayMode
# sa SDL_GetClosestDisplayMode
# sa SDL_SetWindowDisplayMode
# sa SDL_GetWindowDisplayMode
# 

class SDL_DisplayMode:
    format: int                 # формат пикселей
    w: int                      # ширина в экранных координатах
    h: int                      # высота в экранных координатах
    refresh_rate: int           # частота обновления (или ноль, если не задана)

class SDL_Window:
    def __init__(self, title: str | bytes, x: int, y: int, w: int, h: int, flags: int = 0): ...


SDL_WINDOW_FULLSCREEN: Final[0x00000001]        # полноэкранное окно
SDL_WINDOW_OPENGL: Final[0x00000002]            # окно, совместимое с контекстом OpenGL
SDL_WINDOW_SHOWN: Final[0x00000004]             # окно видимо
SDL_WINDOW_HIDDEN: Final[0x00000008]            # окно невидимо
SDL_WINDOW_BORDERLESS: Final[0x00000010]        # окно без рамок (декораций)
SDL_WINDOW_RESIZABLE: Final[0x00000020]         # окно с возможностью изменения размера
SDL_WINDOW_MINIMIZED: Final[0x00000040]         # окно свернуто
SDL_WINDOW_MAXIMIZED: Final[0x00000080]         # окно развернуто
SDL_WINDOW_MOUSE_GRABBED: Final[0x00000100]     # окно захватило ввод с мыши
SDL_WINDOW_INPUT_FOCUS: Final[0x00000200]       # окно имеет фокус ввода
SDL_WINDOW_MOUSE_FOCUS: Final[0x00000400]       # окно имеет фокус мыши
SDL_WINDOW_FULLSCREEN_DESKTOP: Final[int]       #
SDL_WINDOW_FOREIGN: Final[0x00000800]           # окно создано не средствами SDL
SDL_WINDOW_ALLOW_HIGHDPI: Final[0x00002000]     # окно должно быть создано в режиме высокого разрешения (High-DPI), если это поддерживается.
                                                # В macOS для того, чтобы это возымело какой-либо эффект, в файле Info.plist приложения параметр NSHighResolutionCapable должен быть установлен в значение true.
SDL_WINDOW_MOUSE_CAPTURE: Final[0x00004000]     # окно захватило мышь (не путать с MOUSE_GRABBED)
SDL_WINDOW_ALWAYS_ON_TOP: Final[0x00008000]     # окно всегда должно находиться поверх остальных
SDL_WINDOW_SKIP_TASKBAR: Final[0x00010000]      # окно не должно отображаться на панели задач
SDL_WINDOW_UTILITY: Final[0x00020000]           # окно должно рассматриваться как вспомогательное (utility) окно
SDL_WINDOW_TOOLTIP: Final[0x00040000]           # окно должно рассматриваться как всплывающая подсказка (tooltip)
SDL_WINDOW_POPUP_MENU: Final[0x00080000]        # окно должно рассматриваться как всплывающее меню (popup menu)
SDL_WINDOW_KEYBOARD_GRABBED:Final[0x00100000]   # окно захватило ввод с клавиатуры
SDL_WINDOW_VULKAN: Final[0x10000000]            # окно, совместимое с поверхностью Vulkan
SDL_WINDOW_METAL: Final[0x20000000]             # окно, совместимое с представлением Metal

 
# Используется, чтобы показать, что вам неважно, в каком положении находится окно.

SDL_WINDOWPOS_UNDEFINED_MASK:       Final[0x1FFF0000]
SDL_WINDOWPOS_UNDEFINED_DISPLAY:    Callable[[int], int]
SDL_WINDOWPOS_UNDEFINED:            Final[int]
SDL_WINDOWPOS_ISUNDEFINED:          Callable[[int], bool]

# Используется для указания того, что окно должно быть расположено по центру.

SDL_WINDOWPOS_CENTERED_MASK:        Final[0x2FFF0000]
SDL_WINDOWPOS_CENTERED_DISPLAY:     Callable[[int], int]
SDL_WINDOWPOS_CENTERED:             Final[int]
SDL_WINDOWPOS_ISCENTERED:           Callable[[int], bool]