# вся документация взята с https://github.com/libsdl-org/SDL/blob/SDL2/include/SDL_video.h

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
                                                #   В macOS для того, чтобы это возымело какой-либо эффект, в файле Info.plist приложения параметр NSHighResolutionCapable должен быть установлен в значение true.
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


# Подтип события для событий окна

SDL_WINDOWEVENT_NONE: Final[int]            # Никогда не использовалось
SDL_WINDOWEVENT_SHOWN: Final[int]           # Окно стало видимым
SDL_WINDOWEVENT_HIDDEN: Final[int]          # Окно было скрыто
SDL_WINDOWEVENT_EXPOSED: Final[int]         # Окно стало видимым (открылось) и требует перерисовки
SDL_WINDOWEVENT_MOVED: Final[int]           # Окно перемещено в позицию (data1, data2)
SDL_WINDOWEVENT_RESIZED: Final[int]         # Размер окна изменен на data1 x data2
SDL_WINDOWEVENT_SIZE_CHANGED: Final[int]    # TРазмер окна изменился — либо в результате вызова API,
                                            #   либо вследствие действий системы или пользователя.
SDL_WINDOWEVENT_MINIMIZED: Final[int]       # Окно свернуто
SDL_WINDOWEVENT_MAXIMIZED: Final[int]       # Окно развернуто
SDL_WINDOWEVENT_RESTORED: Final[int]        # Окно восстановлено до обычного размера и положения
SDL_WINDOWEVENT_ENTER: Final[int]           # Окно получило фокус мыши
SDL_WINDOWEVENT_LEAVE: Final[int]           # Окно потеряло фокус мыши
SDL_WINDOWEVENT_FOCUS_GAINED: Final[int]    # Окно получило фокус клавиатуры
SDL_WINDOWEVENT_FOCUS_LOST: Final[int]      # Окно потеряло фокус клавиатуры
SDL_WINDOWEVENT_CLOSE: Final[int]           # Диспетчер окон запрашивает закрытие окна
SDL_WINDOWEVENT_TAKE_FOCUS: Final[int]      # Окну предлагается получить фокус (следует вызвать SetWindowInputFocus() для самого окна или его дочернего элемента, либо проигнорировать запрос)
SDL_WINDOWEVENT_HIT_TEST: Final[int]        # Результат проверки попадания (hit test) для окна отличается от SDL_HITTEST_NORMAL.
SDL_WINDOWEVENT_ICCPROF_CHANGED: Final[int] # Изменился ICC-профиль дисплея, на котором отображается окно.
SDL_WINDOWEVENT_DISPLAY_CHANGED: Final[int] # Окно перемещено на дисплей data1.


# Подтип события для событий отображения

SDL_DISPLAYEVENT_NONE: Final[int]           # Никогда не использовалось
SDL_DISPLAYEVENT_ORIENTATION: Final[int]    # Ориентация дисплея изменена на data1
SDL_DISPLAYEVENT_CONNECTED: Final[int]      # Дисплей добавлен в систему
SDL_DISPLAYEVENT_DISCONNECTED: Final[int]   # Дисплей удален из системы
SDL_DISPLAYEVENT_MOVED: Final[int]          # Дисплей изменил положение


# Ориентация дисплея

SDL_ORIENTATION_UNKNOWN: Final[int]             # Не удается определить ориентацию дисплея
SDL_ORIENTATION_LANDSCAPE: Final[int]           # Дисплей находится в альбомной ориентации (повернут вправо относительно портретного режима)
SDL_ORIENTATION_LANDSCAPE_FLIPPED: Final[int]   # Дисплей находится в альбомной ориентации (повернут влево относительно портретного режима)
SDL_ORIENTATION_PORTRAIT: Final[int]            # Дисплей находится в портретной ориентации
SDL_ORIENTATION_PORTRAIT_FLIPPED: Final[int]    # Дисплей находится в портретной ориентации (перевернут)

# Процесс установки оконных отливов

SDL_FLASH_CANCEL: Final[int]                    # Отменить мигание окна
SDL_FLASH_BRIEFLY: Final[int]                   # Кратковременно заставить окно мигать, чтобы привлечь внимание
SDL_FLASH_UNTIL_FOCUSED: Final[int]             # Заставить окно мигать до тех пор, пока оно не получит фокус

class SDL_GLContext:
    """
    Непрозрачный дескриптор контекста OpenGL. 

    as SDL_GL_CreateContext
    """

# Атрибуты конфигурации OpenGL. 
#
# Хотя большинство атрибутов OpenGL можно задавать в обычном порядке, атрибуты,
# перечисленные выше, должны быть определены до того, как SDL создаст окно,
# которое будет использоваться с контекстом OpenGL. Эти атрибуты задаются и
# считываются с помощью функций SDL_GL_SetAttribute и SDL_GL_GetAttribute. 
#
# В ряде случаев указанные значения являются лишь минимальными требованиями; 
# система OpenGL не гарантирует предоставление именно того, что было запрошено. 
# Например, можно запросить 16-битный буфер глубины, а получить 24-битный,
# или же получить буфер трафарета (stencil buffer), даже если он не запрашивался. 
# Если система OpenGL не может обеспечить минимально необходимые параметры,
# создание контекста должно завершиться ошибкой; тем не менее, рекомендуется
# проверять, какие именно параметры были установлены в итоге. 
#
#
# [Многовыборочное сглаживание (Multisample anti-aliasing)](http://en.wikipedia.org/wiki/Multisample_anti-aliasing) —
# это разновидность полноэкранного сглаживания. По умолчанию оно отключено,
# но его можно активировать, установив для SDL_GL_MULTISAMPLEBUFFERS значение 1,
# а для SDL_GL_MULTISAMPLESAMPLES — значение больше 0. Обычно используются
# значения 2 или 4.
#
# Атрибут SDL_GL_CONTEXT_PROFILE_MASK определяет тип создаваемого контекста,
# а SDL_GL_CONTEXT_MAJOR_VERSION и SDL_GL_CONTEXT_MINOR_VERSION — его версию. 
# Все три атрибута должны быть заданы до создания первого окна. Как правило,
# изменить значение SDL_GL_CONTEXT_PROFILE_MASK невозможно, не уничтожив
# предварительно все окна, созданные с использованием предыдущих настроек. 
#
# Для атрибута SDL_GL_CONTEXT_RELEASE_BEHAVIOR можно задать одно из следующих
# значений: SDL_GL_CONTEXT_RELEASE_BEHAVIOR_NONE или
# SDL_GL_CONTEXT_RELEASE_BEHAVIOR_FLUSH.

# SDL_GLattr
SDL_GL_RED_SIZE: Final[int]                     # минимальное количество бит для красного канала цветового буфера; по умолчанию — 3.
SDL_GL_GREEN_SIZE: Final[int]                   # минимальное количество бит для зеленого канала цветового буфера; по умолчанию — 3.
SDL_GL_BLUE_SIZE: Final[int]                    # минимальное количество бит для синего канала цветового буфера; по умолчанию — 2.
SDL_GL_ALPHA_SIZE: Final[int]                   # минимальное количество бит для альфа-канала цветового буфера; по умолчанию — 0.
SDL_GL_BUFFER_SIZE: Final[int]                  # минимальное количество бит для размера буфера кадра (frame buffer); по умолчанию — 0.
SDL_GL_DOUBLEBUFFER: Final[int]                 # использование одинарной или двойной буферизации; по умолчанию включена двойная буферизация.
SDL_GL_DEPTH_SIZE: Final[int]                   # минимальное количество бит в буфере глубины (depth buffer); по умолчанию — 16.
SDL_GL_STENCIL_SIZE: Final[int]                 # минимальное количество бит в трафаретном буфере (stencil buffer); по умолчанию — 0.
SDL_GL_ACCUM_RED_SIZE: Final[int]               # минимальное количество бит для красного канала буфера накопления (accumulation buffer); по умолчанию — 0.
SDL_GL_ACCUM_GREEN_SIZE: Final[int]             # минимальное количество бит для зеленого канала буфера накопления; по умолчанию — 0.
SDL_GL_ACCUM_BLUE_SIZE: Final[int]              # минимальное количество бит для синего канала буфера накопления; по умолчанию — 0.
SDL_GL_ACCUM_ALPHA_SIZE: Final[int]             # минимальное количество бит для альфа-канала буфера накопления; по умолчанию — 0.
SDL_GL_STEREO: Final[int]                       # использование стереоскопического 3D-режима; по умолчанию — выключено.
SDL_GL_MULTISAMPLEBUFFERS: Final[int]           # количество буферов, используемых для полноэкранного сглаживания (multisample anti-aliasing); по умолчанию — 0.
SDL_GL_MULTISAMPLESAMPLES: Final[int]           # количество выборок (samples) вокруг текущего пикселя, используемых для полноэкранного сглаживания.
SDL_GL_ACCELERATED_VISUAL: Final[int]           # установите 1 для обязательного использования аппаратного ускорения, 0 — для принудительного программного рендеринга; по умолчанию допускается любой вариант.
SDL_GL_RETAINED_BACKING: Final[int]             # не используется (устарело).
SDL_GL_CONTEXT_MAJOR_VERSION: Final[int]        # основная (major) версия контекста OpenGL.
SDL_GL_CONTEXT_MINOR_VERSION: Final[int]        # дополнительная (minor) версия контекста OpenGL.
SDL_GL_CONTEXT_EGL: Final[int]                  # устарело: для включения используйте SDL_GL_CONTEXT_PROFILE_MASK со значением SDL_GL_CONTEXT_PROFILE_ES.
SDL_GL_CONTEXT_FLAGS: Final[int]                # комбинация из одного или нескольких элементов перечисления SDL_GLcontextFlag; по умолчанию — 0.
SDL_GL_CONTEXT_PROFILE_MASK: Final[int]         # тип контекста GL (Core, Compatibility, ES). См. SDL_GLprofile; значение по умолчанию зависит от платформы.
SDL_GL_SHARE_WITH_CURRENT_CONTEXT: Final[int]   # совместное использование контекста OpenGL; по умолчанию — 0.
SDL_GL_FRAMEBUFFER_SRGB_CAPABLE: Final[int]     # запрос визуального режима с поддержкой sRGB; по умолчанию — 0. (начиная с SDL 2.0.1)
SDL_GL_CONTEXT_RELEASE_BEHAVIOR: Final[int]     # определение поведения контекста при освобождении ресурсов; по умолчанию — 1. (>= SDL 2.0.4)
SDL_GL_CONTEXT_RESET_NOTIFICATION: Final[int]
SDL_GL_CONTEXT_NO_ERROR: Final[int]
SDL_GL_FLOATBUFFERS: Final[int]        

# SDL_GLprofile
SDL_GL_CONTEXT_PROFILE_CORE: Final[0x0001]
SDL_GL_CONTEXT_PROFILE_COMPATIBILITY: Final[0x0002]
SDL_GL_CONTEXT_PROFILE_ES: Final[0x0004]        # GLX_CONTEXT_ES2_PROFILE_BIT_EXT

# SDL_GLcontextFlag
SDL_GL_CONTEXT_DEBUG_FLAG: Final[0x0001]
SDL_GL_CONTEXT_FORWARD_COMPATIBLE_FLAG: Final[0x0002]
SDL_GL_CONTEXT_ROBUST_ACCESS_FLAG: Final[0x0004]
SDL_GL_CONTEXT_RESET_ISOLATION_FLAG: Final[0x0008]

# SDL_GLcontextReleaseFlag
SDL_GL_CONTEXT_RELEASE_BEHAVIOR_NONE: Final[0x0000]
SDL_GL_CONTEXT_RELEASE_BEHAVIOR_FLUSH: Final[0x0001]

# SDL_GLContextResetNotification
SDL_GL_CONTEXT_RESET_NO_NOTIFICATION: Final[0x0000]
SDL_GL_CONTEXT_RESET_LOSE_CONTEXT: Final[0x0001]

def SDL_GetNumVideoDrivers() -> int:
    """
    Получает количество видеодрайверов, включенных в сборку SDL. 

    returns Возвращает число >= 1 в случае успеха или отрицательный код ошибки в случае неудачи; 
            для получения дополнительной информации вызовите SDL_GetError(). 

    since Эта функция доступна начиная с версии SDL 2.0.0. 

    sa SDL_GetVideoDriver
    """

def SDL_GetNumVideoDrivers(index: int) -> str:

    """
    Получите имя встроенного видеодрайвера. 

    Видеодрайверы представлены в том порядке, в котором они обычно 
    проверено при инициализации. 

    param index индекс видеодрайвера. 
    возвращает имя видеодрайвера с заданным **индексом**. 

    since Эта функция доступна начиная с SDL 2.0.0. 

    sa SDL_GetNumVideoDrivers
    """

def SDL_VideoInit(driver_name: str | bytes | None = None) -> int:
    """
    Инициализирует видеоподсистему; при необходимости можно указать конкретный видеодрайвер. 

    Эта функция выполняет инициализацию видеоподсистемы: устанавливает соединение с
    оконным менеджером и т. д., а также определяет доступные режимы отображения и
    форматы пикселей, однако не создает окно и не устанавливает графический режим. 

    Если вы используете эту функцию, не задействовав флаг SDL_INIT_VIDEO при вызове
    SDL_Init() или SDL_InitSubSystem(), вам следует вызвать SDL_VideoQuit()
    перед вызовом SDL_Quit(). 

    Эту функцию можно безопасно вызывать несколько раз. Если видеоподсистема уже
    была инициализирована, SDL_VideoInit() сама вызовет SDL_VideoQuit(). 

    Для поиска конкретного видеодрайвера (`driver_name`) можно воспользоваться
    функциями SDL_GetNumVideoDrivers() и SDL_GetVideoDriver(). 

    param driver_name имя видеодрайвера для инициализации; если передать NULL,
                       будет использован драйвер по умолчанию. 
    eturns 0 в случае успеха или отрицательный код ошибки в случае неудачи; 
             дополнительную информацию можно получить с помощью SDL_GetError(). 

    since Эта функция доступна начиная с версии SDL 2.0.0. 

    sa SDL_GetNumVideoDrivers
    sa SDL_GetVideoDriver
    sa SDL_InitSubSystem
    sa SDL_VideoQuit
    """

def SDL_VideoQuit() -> None:
    """
    Завершает работу видеоподсистемы, если она была инициализирована с помощью SDL_VideoInit(). 

    Эта функция закрывает все окна и восстанавливает исходный видеорежим. 

    since Эта функция доступна начиная с версии SDL 2.0.0. 

    sa SDL_VideoInit
    """

def SDL_GetCurrentVideoDriver() -> str:
    """
    Получает имя текущего инициализированного видеодрайвера. 

    returns имя текущего видеодрайвера или "", если ни один драйвер не был
            инициализирован. 

    since Эта функция доступна начиная с версии SDL 2.0.0. 

    sa SDL_GetNumVideoDrivers
    sa SDL_GetVideoDriver
    """

def GetNumVideoDisplays() -> int:
    """
    Получение количества доступных видеодисплеев. 

    returns число >= 1 или отрицательный код ошибки в случае неудачи; для получения
            дополнительной информации вызовите SDL_GetError(). 

    since Эта функция доступна начиная с версии SDL 2.0.0. 

    sa SDL_GetDisplayBounds
    """

def SDL_GetDisplayName() -> str:
    """
    Получает имя дисплея в кодировке UTF-8.

    param displayIndex индекс дисплея, с которого следует запросить имя.
    returns имя дисплея или NULL для недопустимого индекса дисплея или
    ошибки; вызовите SDL_GetError() для получения дополнительной информации.
    
    since Эта функция доступна начиная с SDL 2.0.0.
    
    sa SDL_GetNumVideoDisplays
    """