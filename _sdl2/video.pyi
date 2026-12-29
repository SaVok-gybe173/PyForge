# вся документация взята с https://github.com/libsdl-org/SDL/blob/SDL2/include/SDL_video.h

from typing import Final, Callable
from .rect import SDL_Rect, SDL_Point
from ..pfmath.rect import RectLike
from .surface import SDL_Surface

class SDL_DisplayMode:
    """
    Структура, определяющая режим отображения
    #                                        
                                             
    - SDL_GetNumDisplayModes                 
    - SDL_GetDisplayMode                     
    - SDL_GetDesktopDisplayMode              
    - SDL_GetCurrentDisplayMode              
    - SDL_GetClosestDisplayMode              
    - SDL_SetWindowDisplayMode               
    - SDL_GetWindowDisplayMode               
    """
    format: int                 # формат пикселей
    w: int                      # ширина в экранных координатах
    h: int                      # высота в экранных координатах
    refresh_rate: int           # частота обновления (или ноль, если не задана)

class SDL_Window:
    def __init__(self, title: str | bytes, x: int, y: int, w: int, h: int, flags: int = 0): ...


SDL_WINDOW_FULLSCREEN: Final[int] = 0x00000001          # полноэкранное окно
SDL_WINDOW_OPENGL: Final[int] = 0x00000002              # окно, совместимое с контекстом OpenGL
SDL_WINDOW_SHOWN: Final[int] = 0x00000004               # окно видимо
SDL_WINDOW_HIDDEN: Final[int] = 0x00000008              # окно невидимо
SDL_WINDOW_BORDERLESS: Final[int] = 0x00000010          # окно без рамок (декораций)
SDL_WINDOW_RESIZABLE: Final[int] = 0x00000020           # окно с возможностью изменения размера
SDL_WINDOW_MINIMIZED: Final[int] = 0x00000040           # окно свернуто
SDL_WINDOW_MAXIMIZED: Final[int] = 0x00000080           # окно развернуто
SDL_WINDOW_MOUSE_GRABBED: Final[int] = 0x00000100       # окно захватило ввод с мыши
SDL_WINDOW_INPUT_FOCUS: Final[int] = 0x00000200         # окно имеет фокус ввода
SDL_WINDOW_MOUSE_FOCUS: Final[int] = 0x00000400         # окно имеет фокус мыши
SDL_WINDOW_FULLSCREEN_DESKTOP: Final[int] = SDL_WINDOW_FULLSCREEN | 0x00001000       #
SDL_WINDOW_FOREIGN: Final[int] = 0x000008000            # окно создано не средствами SDL
SDL_WINDOW_ALLOW_HIGHDPI: Final[int] = 0x00002000       # окно должно быть создано в режиме высокого разрешения (High-DPI), если это поддерживается.
                                                        #   В macOS для того, чтобы это возымело какой-либо эффект, в файле Info.plist приложения параметр NSHighResolutionCapable должен быть установлен в значение true.
SDL_WINDOW_MOUSE_CAPTURE: Final[int] = 0x00004000       # окно захватило мышь (не путать с MOUSE_GRABBED)
SDL_WINDOW_ALWAYS_ON_TOP: Final[int] = 0x00008000       # окно всегда должно находиться поверх остальных
SDL_WINDOW_SKIP_TASKBAR: Final[int] = 0x00010000        # окно не должно отображаться на панели задач
SDL_WINDOW_UTILITY: Final[int] = 0x00020000             # окно должно рассматриваться как вспомогательное (utility) окно
SDL_WINDOW_TOOLTIP: Final[int] = 0x00040000             # окно должно рассматриваться как всплывающая подсказка (tooltip)
SDL_WINDOW_POPUP_MENU: Final[int] = 0x00080000          # окно должно рассматриваться как всплывающее меню (popup menu)
SDL_WINDOW_KEYBOARD_GRABBED:Final[int] = 0x00100000     # окно захватило ввод с клавиатуры
SDL_WINDOW_VULKAN: Final[int] = 0x10000000              # окно, совместимое с поверхностью Vulkan
SDL_WINDOW_METAL: Final[int] = 0x20000000               # окно, совместимое с представлением Metal


# Используется, чтобы показать, что вам неважно, в каком положении находится окно.

SDL_WINDOWPOS_UNDEFINED_MASK:       Final[int] = 0x1FFF0000
SDL_WINDOWPOS_UNDEFINED_DISPLAY:    Callable[[int], int]
SDL_WINDOWPOS_UNDEFINED:            Final[int] = 0x1FFF0000
SDL_WINDOWPOS_ISUNDEFINED:          Callable[[int], bool]


# Используется для указания того, что окно должно быть расположено по центру.

SDL_WINDOWPOS_CENTERED_MASK:        Final[int] = 0x2FFF0000
SDL_WINDOWPOS_CENTERED_DISPLAY:     Callable[[int], int]
SDL_WINDOWPOS_CENTERED:             Final[int] = 0x2FFF0000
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

    - SDL_GL_CreateContext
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
SDL_GL_CONTEXT_PROFILE_CORE: Final[int]
SDL_GL_CONTEXT_PROFILE_COMPATIBILITY: Final[int]
SDL_GL_CONTEXT_PROFILE_ES: Final[int]        # GLX_CONTEXT_ES2_PROFILE_BIT_EXT

# SDL_GLcontextFlag
SDL_GL_CONTEXT_DEBUG_FLAG: Final[int]
SDL_GL_CONTEXT_FORWARD_COMPATIBLE_FLAG: Final[int]
SDL_GL_CONTEXT_ROBUST_ACCESS_FLAG: Final[int]
SDL_GL_CONTEXT_RESET_ISOLATION_FLAG: Final[int]

# SDL_GLcontextReleaseFlag
SDL_GL_CONTEXT_RELEASE_BEHAVIOR_NONE: Final[int]
SDL_GL_CONTEXT_RELEASE_BEHAVIOR_FLUSH: Final[int]

# SDL_GLContextResetNotification
SDL_GL_CONTEXT_RESET_NO_NOTIFICATION: Final[int]
SDL_GL_CONTEXT_RESET_LOSE_CONTEXT: Final[int]

# Возможные возвращаемые значения для обратного вызова SDL_HitTest. 
# SDL_HitTestResult
SDL_HITTEST_NORMAL: Final[int]
SDL_HITTEST_DRAGGABLE: Final[int]
SDL_HITTEST_RESIZE_TOPLEFT: Final[int]
SDL_HITTEST_RESIZE_TOP: Final[int]
SDL_HITTEST_RESIZE_TOPRIGHT: Final[int]
SDL_HITTEST_RESIZE_RIGHT: Final[int]
SDL_HITTEST_RESIZE_BOTTOMRIGHT: Final[int]
SDL_HITTEST_RESIZE_BOTTOM: Final[int]
SDL_HITTEST_RESIZE_BOTTOMLEFT: Final[int]
SDL_HITTEST_RESIZE_LEFT: Final[int]

def SDL_GetNumVideoDrivers() -> int:
    """
    Получает количество видеодрайверов, включенных в сборку SDL. 

    Returns:
        Возвращает число >= 1 в случае успеха или отрицательный код ошибки в случае неудачи; 
            для получения дополнительной информации вызовите SDL_GetError(). 

    Since:
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetVideoDriver
    """

def SDL_GetNumVideoDrivers(index: int) -> str:

    """
    Получите имя встроенного видеодрайвера. 

    Видеодрайверы представлены в том порядке, в котором они обычно 
    проверено при инициализации. 

    Args:
        index: индекс видеодрайвера. 

    Returns:
        имя видеодрайвера с заданным **индексом**. 

    Since:
        Эта функция доступна начиная с SDL 2.0.0. 

    - SDL_GetNumVideoDrivers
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

    Args:
        driver_name: имя видеодрайвера для инициализации; 
            если передать None, будет использован драйвер по умолчанию.
    
    Returns:
        В случае успеха или отрицательный код ошибки в случае неудачи. 
            дополнительную информацию можно получить с помощью SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetNumVideoDrivers
    - SDL_GetVideoDriver
    - SDL_InitSubSystem
    - SDL_VideoQuit
    """

def SDL_VideoQuit() -> None:
    """
    Завершает работу видеоподсистемы, если она была инициализирована с помощью SDL_VideoInit(). 

    Эта функция закрывает все окна и восстанавливает исходный видеорежим. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_VideoInit
    """

def SDL_GetCurrentVideoDriver() -> str:
    """
    Получает имя текущего инициализированного видеодрайвера. 

    Returns:
        имя текущего видеодрайвера или "", если ни один драйвер не был
            инициализирован. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetNumVideoDrivers
    - SDL_GetVideoDriver
    """

def GetNumVideoDisplays() -> int:
    """
    Получение количества доступных видеодисплеев. 

    Returns:
        число >= 1 или отрицательный код ошибки в случае неудачи; для получения
            дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetDisplayBounds
    """

def SDL_GetDisplayName(displayIndex: int) -> str:
    """
    Получает имя дисплея.

    Args:
        displayIndex: индекс дисплея, с которого следует запросить имя.

    Returns:
        имя дисплея или NULL для недопустимого индекса дисплея или ошибки; 
            вызовите SDL_GetError() для получения дополнительной информации.
    
    Since: 
        Эта функция доступна начиная с SDL 2.0.0.
    
    - SDL_GetNumVideoDisplays
    """

def SDL_GetDisplayBounds(displayIndex: int) -> SDL_Rect:
    """
    Получает область рабочего стола, занимаемую дисплеем. 

    Основной дисплей (с индексом `displayIndex`, равным 0) всегда расположен в координатах (0, 0). 

    Args:
        displayIndex: индекс дисплея, для которого запрашиваются данные.
    
    Returns:
        структура SDL_Rect, в которую будут записаны границы дисплея. 
    
    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetNumVideoDisplays
    """

def SDL_GetDisplayUsableBounds(displayIndex: int) -> SDL_Rect:
    """
    Получите полезную область рабочего стола, представленную дисплеем. 

    Основной дисплей (`displayIndex` ноль) всегда расположен в положении 0,0. 

    Это та же область, что и в отчетах SDL_GetDisplayBounds(), но с частями. 
    зарезервировано системой удалено. Например, в MacOS от Apple это 
    вычитает область, занимаемую строкой меню и доком. 

    Установка окна в полноэкранный режим обычно обходит эти неиспользуемые области, 
    так что это хорошие рекомендации по максимальному пространству, доступному для 
    не полноэкранное окно. 

    Эта функция также возвращает -1, если параметр `displayIndex` находится за пределами 
    диапазон. 

    Args:
        displayIndex: индекс отображения для запроса используемых границ. 
    
    Returns:
        структура SDL_Rect, заполненная границами отображения. 

    Since: 
        Эта функция доступна начиная с SDL 2.0.5. 

    - SDL_GetDisplayBounds 
    - SDL_GetNumVideoDisplays
    """

def SDL_GetDisplayDPI(displayIndex: int) -> tuple[float, float, float]:
    """
    Получение количества точек/пикселей на дюйм (DPI) для дисплея. 

    Можно получить значения DPI по диагонали, горизонтали и вертикали, передав
    соответствующие указатели (если они не равны NULL). 

    Если функция возвращает ошибку, это обычно означает, что информация о DPI
    недоступна либо переданный `displayIndex` выходит за допустимый диапазон. 

    **ПРЕДУПРЕЖДЕНИЕ**: Данная функция возвращает значения DPI, предоставляемые
    аппаратным обеспечением, что не всегда надежно! Как правило, лучше использовать
    `SDL_GetWindowSize()` для определения размера окна (который может быть выражен
    в логических точках, а не в пикселях), а затем — `SDL_GL_GetDrawableSize()`,
    `SDL_Vulkan_GetDrawableSize()`, `SDL_Metal_GetDrawableSize()` или
    `SDL_GetRendererOutputSize()`. Сравнение этих двух значений позволит
    вычислить фактический коэффициент масштабирования. В SDL3 мы пересмотрим подход
    к управлению параметрами высокого разрешения (high-DPI), чтобы сделать его
    более последовательным, надежным и понятным. 

    Args:
        displayIndex: индекс дисплея, для которого запрашивается информация о DPI.

    Returns:
        ddpi указатель, в который будет записано значение DPI по диагонали; 
             может быть равен NULL. 
        hdpi указатель, в который будет записано значение DPI по горизонтали; 
             может быть равен NULL. 
        vdpi указатель, в который будет записано значение DPI по вертикали; 
                может быть равен NULL. 
    
    Since: 
        Эта функция доступна начиная с версии SDL 2.0.4. 

    - SDL_GetNumVideoDisplays
    """

def SDL_GetDisplayOrientation(displayIndex: int) -> int:
    """
    Получение ориентации дисплея. 

    Args:
        displayIndex: индекс дисплея, для которого запрашивается информация. 

    Returns:
        Значение перечисления SDL_DisplayOrientation для данного дисплея или
            `SDL_ORIENTATION_UNKNOWN`, если информация недоступна. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.9. 

    - SDL_GetNumVideoDisplays
    """

def SDL_GetNumDisplayModes(displayIndex: int) -> int:
    """
    Получение количества доступных режимов отображения. 
    
    Параметр `displayIndex` должен находиться в диапазоне от 0 до
    SDL_GetNumVideoDisplays() - 1.

    Args:
        displayIndex: индекс дисплея, для которого запрашиваются данные. 

    Returns:
        число >= 1 в случае успеха или отрицательный код ошибки в случае неудачи; 
            для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetDisplayMode
    - SDL_GetNumVideoDisplays
    """

def SDL_GetDisplayMode(displayIndex: int, mode_index: int) -> SDL_DisplayMode:
    """
    Получение информации о конкретном режиме отображения. 

    Режимы отображения отсортированы в следующем порядке приоритета:

    - ширина — от наибольшей к наименьшей;
    - высота — от наибольшей к наименьшей;
    - количество бит на пиксель — от большего числа цветов к меньшему;
    - формат упаковки пикселей — от наибольшего к наименьшему;
    - частота обновления — от самой высокой к самой низкой.

    Args:
        displayIndex: индекс дисплея, для которого запрашивается информация. 
        mode_index: индекс режима отображения, для которого запрашивается информация. 
        
    Returns:
        указатель на структуру SDL_DisplayMode, которая будет заполнена данными о режиме с индексом `mode_index`. 
    
    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetNumDisplayModes
    """

def SDL_GetCurrentDisplayMode(displayIndex: int) -> SDL_DisplayMode:
    """
    Получение информации о текущем режиме отображения. 

    Эта функция отличается от SDL_GetDesktopDisplayMode() в тех случаях, когда
    приложение SDL работает в полноэкранном режиме с измененным разрешением. 
    В такой ситуации данная функция вернет текущий режим отображения, а не
    исходный (родной) режим дисплея. 

    Args:
        displayIndex: индекс дисплея, для которого запрашивается информация. 

    Returns:
        указатель на структуру SDL_DisplayMode, которая будет заполнена
                данными о текущем режиме отображения. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetDesktopDisplayMode
    - SDL_GetDisplayMode
    - SDL_GetNumVideoDisplays
    - SDL_SetWindowDisplayMode
      """

def SDL_GetDesktopDisplayMode(displayIndex: int) -> SDL_DisplayMode:
    """
    Получение информации о режиме отображения для указанного дисплея. 

    Эта функция отличается от SDL_GetCurrentDisplayMode() в тех случаях, когда
    приложение SDL работает в полноэкранном режиме с измененным разрешением. 
    В такой ситуации данная функция вернет исходный (родной) режим отображения,
    а не текущий. 

    Args:
       displayIndex: индекс дисплея, информацию о котором нужно получить. 

    Returns:
        указатель на структуру SDL_DisplayMode, которая будет заполнена
                данными о текущем режиме отображения. 

      Since: 
          Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetCurrentDisplayMode
    - SDL_GetDisplayMode
    - SDL_SetWindowDisplayMode
      """

def SDL_GetClosestDisplayMode(displayIndex: int, mode: SDL_DisplayMode) -> SDL_DisplayMode | None:
    """
    Находит наиболее близкое соответствие запрошенному режиму отображения.  

    Просматриваются доступные режимы отображения, и в поле `closest` заполняется значение,
    наиболее близкое к запрошенному режиму, и возвращается результат. Формат режима и
    частота обновления по умолчанию соответствуют режиму рабочего стола, если они установлены на 0. Режимы
    сканируются с приоритетом размера, приоритетом формата,
    и, наконец, проверяется частота обновления. Если все доступные режимы слишком   
    малы, возвращается NULL.    

    Args:
       displayIndex: индекс дисплея для запроса. 
       mode: структура SDL_DisplayMode, содержащая желаемый режим отображения.

    Returns:
        структура SDL_DisplayMode, заполненная наиболее близким
            соответствием из доступных режимов отображения. 

    Since: 
        Эта функция доступна начиная с SDL 2.0.0.

    
    - SDL_GetDisplayMode 
    - SDL_GetNumDisplayModes
    """

def SDL_GetClosestDisplayModePtr(displayIndex: int, mode: SDL_DisplayMode) -> int:
    """Возвращает адрес (указатель) ближайшего режима отображения или 0."""

def SDL_GetPointDisplayIndex(point: SDL_Point | tuple[int, int]) -> int:
    """
    Получение индекса дисплея, содержащего указанную точку

    Args:
       point: точка, для которой выполняется запрос.

    Returns:
        индекс дисплея, содержащего точку, или отрицательный код ошибки
             в случае неудачи; для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.24.0. 

    - SDL_GetDisplayBounds
    - SDL_GetNumVideoDisplays
    """

def SDL_GetRectDisplayIndex(rect_obj: SDL_Rect | RectLike) -> int:
    """
    Получение индекса дисплея, в пределах которого преимущественно располагается прямоугольник

    Args:
       rect: прямоугольник, для которого выполняется поиск.

    Returns:
        индекс дисплея, который полностью содержит данный прямоугольник (или дисплея, центр которого ближе всего к центру прямоугольника) — в случае успеха; 
        либо отрицательный код ошибки — в случае неудачи. Для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.24.0. 

    - SDL_GetDisplayBounds
    - SDL_GetNumVideoDisplays
    """

def SDL_GetWindowDisplayIndex(window: SDL_Window) -> int:
    """
    Получение индекса дисплея, связанного с окном. 

    Args:
       window: окно, для которого выполняется запрос. 

    Returns: 
            индекс дисплея, на котором находится центр окна (в случае успеха),
                либо отрицательный код ошибки (в случае неудачи); для получения
                дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetDisplayBounds
    - SDL_GetNumVideoDisplays
    """

def SDL_SetWindowDisplayMode(window: SDL_Window, mode: SDL_DisplayMode) -> None:
    """
    Устанавливает режим отображения, который будет использоваться, когда окно находится в полноэкранном режиме. 

    Это влияет только на режим отображения, применяемый в полноэкранном режиме. Чтобы
    изменить размер окна, когда оно не находится в полноэкранном режиме, используйте
    SDL_SetWindowSize(). 

    Args:
       window: окно, для которого задается режим. 
       mode: структура SDL_DisplayMode, определяющая используемый режим; если передать
                NULL, будут использованы текущие размеры окна, а также формат и частота обновления рабочего стола. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowDisplayMode
    - SDL_SetWindowFullscreen
    """

def SDL_GetWindowDisplayMode(window: SDL_Window) -> SDL_DisplayMode:
    """
    Получает режим отображения, который будет использоваться, когда окно находится в полноэкранном режиме. 

    Args:
       window: окно, для которого запрашивается информация. 

    Returns: 
        структура SDL_DisplayMode, которая будет заполнена данными о режиме отображения для полноэкранного режима.

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_SetWindowDisplayMode
    - SDL_SetWindowFullscreen
    """

def SDL_GetWindowICCProfile(window: SDL_Window) -> bytes:
    """
    Получает необработанные данные ICC-профиля для экрана, на котором в данный момент находится окно. 

    Возвращаемые данные должны быть освобождены с помощью SDL_free. 

    Args:
       window: окно, для которого запрашиваются данные. 

    Returns:
        необработанные данные ICC-профиля в случае успеха или `b''` в случае ошибки; 
            для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.18.
    """

def SDL_GetWindowPixelFormat(window: SDL_Window) -> int:
    """
    Получение формата пикселей, связанного с окном. 

    Args:
        window: окно, для которого выполняется запрос.

    Returns:
        формат пикселей окна в случае успеха или
            SDL_PIXELFORMAT_UNKNOWN в случае неудачи; для получения
            дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0.
    """

def SDL_CreateWindow(title: str | bytes, x: int, y: int, w: int, h: int, flags: int = 0) -> SDL_Window:
    """
    Создает окно с заданными положением, размерами и флагами. 

    Параметр `flags` может представлять собой комбинацию (через побитовое ИЛИ) следующих значений:

    - `SDL_WINDOW_FULLSCREEN`: полноэкранный режим.
    - `SDL_WINDOW_FULLSCREEN_DESKTOP`: полноэкранный режим с разрешением рабочего стола.
    - `SDL_WINDOW_OPENGL`: окно, совместимое с контекстом OpenGL.
    - `SDL_WINDOW_VULKAN`: окно, совместимое с экземпляром Vulkan.
    - `SDL_WINDOW_METAL`: окно, совместимое с экземпляром Metal.
    - `SDL_WINDOW_HIDDEN`: окно изначально скрыто.
    - `SDL_WINDOW_BORDERLESS`: окно без рамок (декораций).
    - `SDL_WINDOW_RESIZABLE`: окно с возможностью изменения размера.
    - `SDL_WINDOW_MINIMIZED`: окно свернуто.
    - `SDL_WINDOW_MAXIMIZED`: окно развернуто.
    - `SDL_WINDOW_INPUT_GRABBED`: окно захватывает фокус ввода.
    - `SDL_WINDOW_ALLOW_HIGHDPI`: окно создается в режиме высокого разрешения (High-DPI),
      если это поддерживается (начиная с SDL 2.0.1).

    Флаг `SDL_WINDOW_SHOWN` игнорируется функцией `SDL_CreateWindow()`. Окно
    отображается автоматически, если не установлен флаг `SDL_WINDOW_HIDDEN`. 
    Состояние `SDL_WINDOW_SHOWN` можно проверить позже с помощью `SDL_GetWindowFlags()`. 

    В операционной системе Apple macOS необходимо установить свойство
    `NSHighResolutionCapable` в файле `Info.plist` в значение `YES`; в противном
    случае вы не получите область рисования OpenGL с высоким разрешением (High-DPI). 

    Если окно создано с флагом `SDL_WINDOW_ALLOW_HIGHDPI`, его размер в пикселях
    может отличаться от размера в экранных координатах на платформах с поддержкой
    высокого разрешения (например, iOS и macOS). Используйте `SDL_GetWindowSize()` для получения размера клиентской области окна в экранных координатах, а `SDL_GL_GetDrawableSize()` или `SDL_GetRendererOutputSize()` — для получения размера области отрисовки в пикселях. Обратите внимание: если установлен этот флаг, размер области отрисовки может измениться после создания окна; его следует запрашивать при возникновении значимых событий окна, например, при изменении его размера или перемещении между дисплеями. 

    Если окно переведено в полноэкранный режим, параметры ширины `w` и высоты `h` учитываться не будут. Тем не менее, передача некорректных значений (например, слишком больших) может привести к ошибке. При создании окна его размер ограничен значением 16384 x 16384 для всех платформ. 

    Если окно создается с флагом `SDL_WINDOW_OPENGL` или `SDL_WINDOW_VULKAN`, автоматически вызывается соответствующая функция загрузки библиотеки (`SDL_GL_LoadLibrary` или `SDL_Vulkan_LoadLibrary`), а при вызове `SDL_DestroyWindow()` — соответствующая функция выгрузки. 

    Если указан флаг `SDL_WINDOW_VULKAN`, но в системе отсутствует работающий драйвер Vulkan, функция `SDL_CreateWindow()` завершится с ошибкой, поскольку не удастся выполнить `SDL_Vulkan_LoadLibrary()`. 

    Если указан флаг `SDL_WINDOW_METAL`, а операционная система не поддерживает технологию Metal, функция `SDL_CreateWindow()` завершится с ошибкой. 

    На устройствах, отличных от продукции Apple, SDL требует либо отсутствия статической привязки к загрузчику Vulkan, либо использования динамической библиотеки. В будущих версиях SDL это ограничение может быть снято. 
    
    Args:
       title: заголовок окна в кодировке UTF-8. 
       x: координата X окна; также можно использовать `SDL_WINDOWPOS_CENTERED` или `SDL_WINDOWPOS_UNDEFINED`. *   y положение окна по оси Y; можно использовать `SDL_WINDOWPOS_CENTERED` или
             `SDL_WINDOWPOS_UNDEFINED`. 
       w: ширина окна в экранных координатах. 
       h: высота окна в экранных координатах. 
       flags: 0 либо комбинация одного или нескольких флагов `SDL_WindowFlags`, объединенных побитовым ИЛИ. 

    Returns:
        созданный объект `SDL_Window` или `NULL` в случае ошибки; для получения
            дополнительной информации вызовите `SDL_GetError()`. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_CreateWindowFrom
    - SDL_DestroyWindow
      """

def SDL_CreateWindowFrom(data: int | bytes | None) -> SDL_Window:
    """
    Создает окно SDL на основе уже существующего нативного окна. 

    В некоторых случаях (например, при использовании OpenGL) и на определенных платформах
    (например, в Microsoft Windows) перед вызовом `SDL_CreateWindowFrom()` необходимо
    задать параметр `SDL_HINT_VIDEO_WINDOW_SHARE_PIXEL_FORMAT`. 

    Args:
       data: указатель на данные, необходимые для создания окна (зависят от драйвера);
            как правило, это ваше нативное окно, приведенное к типу `void*`.

    Returns:
        созданное окно или `NULL` в случае ошибки; для получения дополнительной
             информации вызовите `SDL_GetError()`. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_CreateWindow
    - SDL_DestroyWindow
    """

def SDL_DestroyWindow(window: SDL_Window) -> None:
    """
    Уничтожает окно.

    Если `window` равен NULL, эта функция вернется сразу после установки
    сообщения об ошибке SDL в значение "Недопустимое окно". См. SDL_GetError().

    Args:
        window: окно для уничтожения.

    Since: 
        Эта функция доступна начиная с SDL 2.0.0.

    - SDL_CreateWindow
    - SDL_CreateWindowFrom
    """

def SDL_GetWindowID(window: SDL_Window) -> int:
    """
    Получение числового идентификатора окна. 

    Этот числовой идентификатор используется в структуре SDL_WindowEvent и необходим для
    сопоставления таких событий с конкретными объектами SDL_Window. 

    Args:
       window: окно, для которого запрашивается идентификатор.

    Returns:
        идентификатор окна в случае успеха или 0 в случае ошибки; для получения
             дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowFromID
    """

def SDL_GetWindowFromID(id: int) -> SDL_Window | None:
    """
    Получение окна по сохраненному ID.

    Числовой ID используется функцией SDL_WindowEvent и необходим для сопоставления
    этих событий с конкретными объектами SDL_Window.

    Args:
       id: ID окна.

    Returns:
        окно, связанное с `id`, или NULL, если оно не существует;
            для получения дополнительной информации вызовите SDL_GetError().

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0.

    - SDL_GetWindowID
    """

def SDL_GetWindowFlags(window: SDL_Window) -> int:
    """
    Получение флагов окна. 

    Args:
       window: окно, для которого запрашиваются флаги. 

    Returns:
        маску флагов SDL_WindowFlags, относящихся к окну `window`. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_CreateWindow
    - SDL_HideWindow
    - SDL_MaximizeWindow
    - SDL_MinimizeWindow
    - SDL_SetWindowFullscreen
    - SDL_SetWindowGrab
    - SDL_ShowWindow
    """

def SDL_SetWindowTitle(window: SDL_Window, title: str) -> None:
    """
    Установить заголовок окна.

    Ожидается, что эта строка будет в кодировке UTF-8.

    Args:
        window: окно для изменения.
        title: желаемый заголовок окна в формате UTF-8.

    Since: 
        Эта функция доступна начиная с SDL 2.0.0.

    - SDL_GetWindowTitle
    """

def SDL_GetWindowTitle(window: SDL_Window) -> str:
    """
    Получение заголовка окна. 

    Args:
        window: окно, для которого выполняется запрос.

    Returns:
        заголовок окна в формате UTF-8 или «» (пустую строку), если заголовок отсутствует. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_SetWindowTitle
    """

#

def SDL_SetWindowIcon(window: SDL_Window, icon: SDL_Surface) -> None:
    """
    Установка значка для окна. 

    Args:
        window: окно, для которого нужно установить значок. 
        icon: структура SDL_Surface, содержащая значок для окна. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0.
    """

def SDL_HasWindowSurface(window: SDL_Window) -> bool:
    """
    Возвращает информацию о том, связана ли с окном какая-либо поверхность (surface). 

    Args:
        window: окно, которое нужно проверить. 
    
    Returns:
        TRUE, если с окном связана поверхность, или FALSE в противном случае. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.28.0. 

    - SDL_GetWindowSurface

    """

def SDL_GetWindowSurface(window: SDL_Window) -> SDL_Surface:
    """
    Получение поверхности SDL, связанной с окном. 

    При необходимости будет создана новая поверхность с оптимальным для данного окна форматом. 
    Эта поверхность будет автоматически освобождена при уничтожении окна. Не пытайтесь освобождать её самостоятельно. 

    При изменении размера окна данная поверхность становится недействительной. 
    После изменения размера окна необходимо снова вызвать эту функцию, чтобы получить корректную поверхность. 

    Обратите внимание: на некоторых платформах указатель на пиксельные данные (`pixels`) 
    может меняться после каждого вызова `SDL_UpdateWindowSurface()`. 
    Это позволяет реализовать эффективную двойную или тройную буферизацию на уровне платформы. 

    Эту функцию нельзя использовать одновременно с 3D-графикой или API рендеринга для данного окна. 

    На работу этой функции влияет параметр `SDL_HINT_FRAMEBUFFER_ACCELERATION`. 

    Args:
        window: окно, для которого запрашивается поверхность. 
    
    Returns:
        поверхность, связанную с окном, или `NULL` в случае ошибки; для получения подробной информации вызовите `SDL_GetError()`. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_DestroyWindowSurface
    - SDL_HasWindowSurface
    - SDL_UpdateWindowSurface
    - SDL_UpdateWindowSurfaceRects
    """

def SDL_UpdateWindowSurface(window: SDL_Window) -> int:
    """
    Скопируйте поверхность окна на экран. 

    Это функция, которую вы используете для отражения любых изменений поверхности на 
    экран. 

    Эта функция эквивалентна API SDL 1.2 SDL_Flip(). 

    Args:
        window: окно, которое нужно обновить. 
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; позвонить 
            SDL_GetError() для получения дополнительной информации. 

    Since: 
        Эта функция доступна начиная с SDL 2.0.0. 

    - SDL_GetWindowSurface 
    - SDL_UpdateWindowSurfaceRects
    """

def SDL_UpdateWindowSurfaceRects(window: SDL_Window, rects: list[SDL_Rect | RectLike]) -> int:
    """
    Копирует указанные области поверхности окна на экран. 

    Эта функция используется для отображения на экране изменений, внесенных
    в отдельные части поверхности. 

    Данная функция аналогична функции SDL_UpdateRects() из API SDL 1.2. 

    Обратите внимание: функция обновляет *как минимум* указанные прямоугольные области.
    Это сделано исключительно в целях оптимизации; на практике может быть
    обновлена ​​бо́льшая часть экрана (или даже весь экран целиком!) — всё зависит
    от того, какой именно метод использует SDL для передачи пикселей в систему. 

    Args:
        window: окно, которое необходимо обновить. 
        rects: массив структур SDL_Rect, определяющих области поверхности
                 (в пикселях), которые нужно скопировать. 
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; 
             для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowSurface
    - SDL_UpdateWindowSurface
    """

def SDL_DestroyWindowSurface(window: SDL_Window) -> int:
    """
    Уничтожает поверхность, связанную с окном. 

    Args:
        window: окно, которое нужно обновить.
        
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; для получения
             дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.28.0. 

    - SDL_GetWindowSurface
    - SDL_HasWindowSurface
    """

def SDL_SetWindowPosition(window: SDL_Window, x: int, y: int) -> None:
    """
    Устанавливает положение окна. 

    Начало системы координат окна находится в левом верхнем углу дисплея. 

    Args:
        window: окно, положение которого нужно изменить. 
        x: координата X окна в экранных координатах; также можно использовать
            `SDL_WINDOWPOS_CENTERED` или `SDL_WINDOWPOS_UNDEFINED`. 
        y: координата Y окна в экранных координатах; также можно использовать
            `SDL_WINDOWPOS_CENTERED` или `SDL_WINDOWPOS_UNDEFINED`. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowPosition
    """

def SDL_GetWindowPosition(window: SDL_Window) -> tuple[int, int]:
    """
    Получение позиции окна. 

    Args:
        window: окно, для которого запрашиваются данные. 
        
    Returns:
        x указатель на переменную, в которую будет записана координата X окна
            (в экранных координатах); может быть NULL. 
        y указатель на переменную, в которую будет записана координата Y окна
            (в экранных координатах); может быть NULL. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_SetWindowPosition
      """

def SDL_SetWindowSize(window: SDL_Window, w: int, h: int) -> None:
    """
    Устанавливает размер клиентской области окна. 

    Размер окна в экранных координатах может отличаться от его размера в пикселях,
    если окно было создано с флагом `SDL_WINDOW_ALLOW_HIGHDPI` на платформе
    с поддержкой высокого разрешения (например, iOS или macOS). Используйте
    SDL_GL_GetDrawableSize() или SDL_GetRendererOutputSize(), чтобы получить
    фактический размер клиентской области в пикселях. 

    Размер полноэкранных окон автоматически подстраивается под параметры
    режима отображения (display mode); для его изменения следует использовать
    функцию SDL_SetWindowDisplayMode(). 

    Args:
       window: окно, размер которого нужно изменить. 
       w: ширина окна в экранных координатах (в пикселях); должна быть > 0.
       h: высота окна в экранных координатах (в пикселях); должна быть > 0.

    Threadsafety:
        Эту функцию следует вызывать только из главного потока. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowSize
    - SDL_SetWindowDisplayMode
    """

def SDL_GetWindowSize(window: SDL_Window) -> tuple[int, int]:
    """
    Получение размера клиентской области окна. 

    Размер окна в экранных координатах может отличаться от размера в пикселях,
    если окно было создано с флагом `SDL_WINDOW_ALLOW_HIGHDPI` на платформе
    с поддержкой высокого разрешения (например, iOS или macOS). Для получения
    фактического размера клиентской области в пикселях используйте
    `SDL_GL_GetDrawableSize()`, `SDL_Vulkan_GetDrawableSize()` или
    `SDL_GetRendererOutputSize()`. 

    Args:
        window: окно, для которого запрашиваются ширина и высота. 

    Returns:
        w указатель, в который будет записана ширина окна в экранных
            координатах. 
        h указатель, в который будет записана высота окна в экранных
            координатах. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GL_GetDrawableSize
    - SDL_Vulkan_GetDrawableSize
    - SDL_SetWindowSize
    """

def SDL_GetWindowBordersSize(window: SDL_Window) -> tuple[int, int, int, int]:
    """
    Получение размеров границ (декораций) окна вокруг клиентской области. 
    
    Примечание: Функция может завершиться неудачей в тех случаях, когда оконная
    система еще не успела добавить к окну декорации (например, сразу после вызова
    SDL_CreateWindow). Рекомендуется подождать, пока окно не будет отображено и
    обработано композитором — это даст оконной системе время добавить декорации
    и предоставить SDL информацию о размерах границ. 

    Args:
        window: окно, для которого запрашиваются размеры границ (декораций).

    Returns:
        top указатель на переменную для сохранения размера верхней границы;
        left указатель на переменную для сохранения размера левой границы;
        bottom указатель на переменную для сохранения размера нижней границы;
        right указатель на переменную для сохранения размера правой границы;

    Since: 
        Функция доступна начиная с версии SDL 2.0.5. 

    - SDL_GetWindowSize
    """

def SDL_GetWindowSizeInPixels(window: SDL_Window) -> tuple[int, int]:
    """
    Получение размера окна в пикселях. 

    Этот показатель может отличаться от значения, возвращаемого функцией SDL_GetWindowSize(),
    если отрисовка выполняется в области с высоким разрешением (high-DPI). Это происходит,
    например, когда окно создано с флагом `SDL_WINDOW_ALLOW_HIGHDPI` на платформе,
    поддерживающей высокий DPI (Apple называет это «Retina»), при условии, что данная
    возможность не была отключена с помощью параметра `SDL_HINT_VIDEO_HIGHDPI_DISABLED`. 

    Args:
        window: окно, для которого требуется получить размер области отрисовки. 

    Returns:
        w указатель на переменную для сохранения ширины в пикселях;
        h указатель на переменную для сохранения высоты в пикселях;

    Since: 
        Функция доступна начиная с версии SDL 2.26.0. 

    - SDL_CreateWindow
    - SDL_GetWindowSize
    """

def SDL_SetWindowMinimumSize(window: SDL_Window, min_w: int, min_h: int) -> None:
    """
    Устанавливает минимальный размер клиентской области окна. 

    Args:
        window: окно, для которого задаются параметры. 
        min_w: минимальная ширина окна в пикселях. 
        min_h: минимальная высота окна в пикселях. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowMinimumSize
    - SDL_SetWindowMaximumSize
    """

def SDL_GetWindowMinimumSize(window: SDL_Window) -> tuple[int, int]:
    """
    Получение минимального размера клиентской области окна. 

    Args:
        window: окно, для которого выполняется запрос. 

    Returns:
        w указатель, в который будет записана минимальная ширина окна;
        h указатель, в который будет записана минимальная высота окна;

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowMaximumSize
    - SDL_SetWindowMinimumSize
    """

def SDL_SetWindowMaximumSize(window: SDL_Window, max_w: int, max_h: int) -> None:
    """
    Устанавливает максимальный размер клиентской области окна. 

    Args:
        window: окно, для которого нужно изменить размер. 
        max_w: максимальная ширина окна в пикселях. 
        max_h: максимальная высота окна в пикселях. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowMaximumSize
    - SDL_SetWindowMinimumSize
    """

def SDL_GetWindowMaximumSize(window: SDL_Window) -> tuple[int, int]:
    """
    Получение максимального размера клиентской области окна. 

    Args:
        window: окно, для которого выполняется запрос.

    Returns:
        w указатель, в который будет записана максимальная ширина окна;
        h указатель, в который будет записана максимальная высота окна;

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowMinimumSize
    - SDL_SetWindowMaximumSize
    """

def SDL_SetWindowBordered(window: SDL_Window, bordered: bool) -> None:
    """
    Установка состояния рамки окна. 

    Эта функция добавляет или удаляет флаг `SDL_WINDOW_BORDERLESS` у окна, а также добавляет или убирает рамку у самого окна. Если текущее состояние рамки окна уже соответствует запрашиваемому, функция не выполняет никаких действий. 

    Изменить состояние рамки для полноэкранного окна невозможно. 

    Args:
        window: окно, для которого нужно изменить состояние рамки. 
        bordered: `FALSE` — чтобы убрать рамку, `TRUE` — чтобы добавить её. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowFlags
    """

def SDL_SetWindowResizable(window: SDL_Window, resizable: bool) -> None:
    """
    Установка возможности изменения размера окна пользователем. 

    Эта функция добавляет или удаляет флаг `SDL_WINDOW_RESIZABLE` у окна,
    разрешая или запрещая пользователю изменять его размер. Если текущее
    состояние окна уже соответствует запрашиваемому, функция ничего не делает. 

    Изменить возможность изменения размера для полноэкранного окна нельзя. 

    Args:
        window: окно, для которого нужно изменить настройку возможности изменения размера. 
        resizable: `TRUE`, чтобы разрешить изменение размера, `FALSE` — чтобы запретить. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.5. 

    - SDL_GetWindowFlags
    """

def SDL_SetWindowAlwaysOnTop(window: SDL_Window, on_top: bool) -> None:
    """
    Установка окна в режим «всегда поверх остальных». 

    Это действие добавляет или удаляет флаг `SDL_WINDOW_ALWAYS_ON_TOP` для указанного окна. 
    В результате окно перемещается на передний план и остается поверх всех остальных окон. 

    Args:
       window: Окно, для которого изменяется состояние «всегда поверх остальных». 
       on_top: Значение `TRUE` устанавливает окно в режим «всегда поверх остальных»,
                  а `FALSE` — отключает этот режим. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.16. 

    - SDL_GetWindowFlags
    """

def SDL_ShowWindow(window: SDL_Window) -> None:
    """
    Показать окно. 

    Args:
        window: окно, которое нужно показать. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_HideWindow
    - SDL_RaiseWindow
    """

def SDL_HideWindow(window: SDL_Window) -> None:
    """
    Скрыть окно.
    
    Args:
        window: окно, которое нужно скрыть. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_ShowWindow
    """

def vSDL_RaiseWindow(window: SDL_Window) -> None:
    """
    Поместить окно поверх других окон и установить в нём фокус ввода. 

    Args:
        window: окно, которое нужно поместить поверх остальных. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0.
    """

def SDL_MaximizeWindow(window: SDL_Window) -> None:
    """
    Сделать окно максимально возможного размера.

    Args:
        window: окно, которое нужно развернуть. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_MinimizeWindow
    - SDL_RestoreWindow
    """

def SDL_MinimizeWindow(window: SDL_Window) -> None:
    """
    Свернуть окно в значок.

    Args:
        window: окно, которое нужно свернуть. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_MaximizeWindow
    - SDL_RestoreWindow
    """

def SDL_RestoreWindow(window: SDL_Window) -> None:
    """
    Восстанавливает размер и положение свернутого или развернутого окна.

    Args:
        window: окно, которое нужно восстановить. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_MaximizeWindow
    - SDL_MinimizeWindow
    """

def SDL_SetWindowFullscreen(window: SDL_Window, flags: int) -> int:
    """
    Устанавливает полноэкранный режим для окна. 

    Параметр `flags` может принимать значения: `SDL_WINDOW_FULLSCREEN` — для «настоящего» полноэкранного режима (с изменением видеорежима); 
    `SDL_WINDOW_FULLSCREEN_DESKTOP` — для «псевдо»-полноэкранного режима (окно занимает весь рабочий стол); или 0 — для оконного режима. 

    Обратите внимание: при использовании некоторых механизмов отрисовки (рендереров) этот вызов может спровоцировать событие `SDL_RENDER_TARGETS_RESET`. 
    Ваше приложение должно быть готово к обработке этого события — в частности, к повторной загрузке текстур! 

    Args:
        window: окно, для которого нужно изменить режим. 
        flags: `SDL_WINDOW_FULLSCREEN`, `SDL_WINDOW_FULLSCREEN_DESKTOP` или 0.

    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; для получения дополнительной информации вызовите `SDL_GetError()`. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowDisplayMode
    - SDL_SetWindowDisplayMode
"""

def SDL_SetWindowGrab(window: SDL_Window, grabbed: bool) -> None:
    """
    Устанавливает режим захвата ввода для окна. 

    При захвате ввода курсор мыши ограничивается пределами окна. Если задан параметр
    `SDL_HINT_GRAB_KEYBOARD`, эта функция также захватывает клавиатуру. Чтобы
    захватить клавиатуру, не захватывая при этом мышь, используйте SDL_SetWindowKeyboardGrab(). 

    Если вызывающий код активирует захват для окна в тот момент, когда захват уже
    установлен для другого окна, то другое окно теряет захват в пользу текущего. 
    
    Args:
        window: окно, для которого устанавливается режим захвата ввода. 
        grabbed: TRUE для включения захвата ввода или FALSE для его отключения. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetGrabbedWindow
    - SDL_GetWindowGrab
    """

def SDL_SetWindowKeyboardGrab(window: SDL_Window, grabbed: bool) -> None:
    """
    Установка режима захвата клавиатуры для окна. 

    Захват клавиатуры позволяет перехватывать системные сочетания клавиш, такие как Alt+Tab
    или клавиша Meta/Super. Обратите внимание, что не все системные сочетания клавиш
    могут быть перехвачены приложениями (например, Ctrl+Alt+Del в Windows). 

    Эта функция предназначена в первую очередь для специализированных приложений,
    таких как VNC-клиенты или интерфейсы виртуальных машин. Обычным играм
    использовать захват клавиатуры не следует. 

    При включенном захвате клавиатуры SDL продолжает обрабатывать сочетание Alt+Tab,
    если окно находится в полноэкранном режиме — это гарантирует, что пользователь
    не окажется «запертым» в вашем приложении. Если у вас предусмотрено собственное
    сочетание клавиш для выхода из полноэкранного режима, это поведение можно
    отключить с помощью параметра `SDL_HINT_ALLOW_ALT_TAB_WHILE_GRABBED`. 

    Если приложение запрашивает захват клавиатуры в тот момент, когда она уже
    захвачена другим окном, то предыдущее окно теряет право на захват в пользу
    нового окна. 

    Args:
        window: Окно, для которого устанавливается режим захвата клавиатуры. 
        grabbed: Значение TRUE включает захват клавиатуры, FALSE — отменяет его. 

    Since: 
        Функция доступна начиная с версии SDL 2.0.16. 

    - SDL_GetWindowKeyboardGrab
    - SDL_SetWindowMouseGrab
    - SDL_SetWindowGrab
    """

def SDL_SetWindowMouseGrab(window: SDL_Window, grabbed: bool) -> None:
    """
    Устанавливает режим захвата мыши для окна. 
    
    Захват мыши ограничивает перемещение курсора пределами окна. 
    
    Args:
        window: Окно, для которого устанавливается режим захвата мыши. 
        grabbed: Значение TRUE включает захват мыши, а FALSE — отключает его. 
    
    Since: 
        Эта функция доступна начиная с версии SDL 2.0.16. 
    
    - SDL_GetWindowMouseGrab
    - SDL_SetWindowKeyboardGrab
    - SDL_SetWindowGrab
    """

def SDL_GetWindowGrab(window: SDL_Window) -> bool:
    """
    Получение режима захвата ввода для окна. 

    Args:
        window: окно, для которого выполняется запрос. 
    
    Returns:
        TRUE, если ввод захвачен, в противном случае — FALSE. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_SetWindowGrab
    """

def SDL_GetWindowKeyboardGrab(window: SDL_Window) -> bool:
    """
    Получение состояния захвата клавиатуры для окна. 

    Args:
        window: окно, для которого выполняется запрос. 
    
    Returns:
        SDL_TRUE, если клавиатура захвачена, и SDL_FALSE в противном случае. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.16. 

    - SDL_SetWindowKeyboardGrab
    - SDL_GetWindowGrab
    """

def SDL_GetWindowMouseGrab(window: SDL_Window) -> bool:
    """
    Получение режима захвата мыши для окна. 

    Args:
        window: окно, для которого выполняется запрос. 
    
    Returns:
        SDL_TRUE, если мышь захвачена, и SDL_FALSE в противном случае. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.16. 

    - SDL_SetWindowKeyboardGrab
    - SDL_GetWindowGrab
    """

def SDL_GetGrabbedWindow() -> SDL_Window | None:
    """
    Получает окно, для которого в данный момент включен захват ввода. 

    Returns:
        окно, если для него включен захват ввода, или NULL в противном случае. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.4. 

    - SDL_GetWindowGrab
    - SDL_SetWindowGrab
    """

def SDL_SetWindowMouseRect(window: SDL_Window, rect_obj: SDL_Rect | RectLike) -> int:
    """
    Ограничивает перемещение курсора заданной областью окна. 

    Обратите внимание: это НЕ «захватывает» (grab) курсор, а лишь определяет область,
    в пределах которой он может перемещаться, когда окно находится в фокусе мыши. 

    Args:
        window: Окно, с которым будет связан барьер. 
        rect: Прямоугольная область в координатах относительно окна. Если передано NULL,
                барьер для указанного окна будет удален. 
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; 
             для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.18. 

    - SDL_GetWindowMouseRect
    - SDL_SetWindowMouseGrab
    """

def SDL_GetWindowMouseRect(window: SDL_Window) -> SDL_Rect | None:
    """
    Получение прямоугольника, ограничивающего перемещение мыши в окне. 

    Args:
        window: Окно, для которого выполняется запрос. 
    
    Returns:
        Указатель на прямоугольник, ограничивающий перемещение мыши в окне,
             или NULL, если такой прямоугольник не задан. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.18. 

    - SDL_SetWindowMouseRect
    """

def SDL_SetWindowBrightness(window: SDL_Window, brightness: float) -> int:
    """
    Устанавливает яркость (множитель гаммы) для дисплея, на котором находится указанное окно. 

    Несмотря на название и сигнатуру, этот метод задает яркость всего дисплея, а не отдельного окна. Окно считается принадлежащим тому дисплею, на котором находится его центральный пиксель. (Индекс этого дисплея можно получить с помощью функции SDL_GetWindowDisplayIndex().) Установленное значение яркости не будет «следовать» за окном, если его переместить на другой дисплей. 

    В современных системах многие платформы блокируют возможность изменения яркости дисплея. Рекомендуется использовать шейдеры для корректировки гаммы во время рендеринга или применять другие аналогичные подходы. 

    Args:
        window: окно, используемое для выбора дисплея, яркость которого будет изменена. 
        brightness: значение яркости (множитель гаммы): 0.0 соответствует полной темноте, 1.0 — нормальной яркости. 
    
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetWindowBrightness
    - SDL_SetWindowGammaRamp
    """

def SDL_GetWindowBrightness(window: SDL_Window) -> float:
    """
    Получение яркости (множителя гаммы) для дисплея, к которому относится указанное окно. 

    Несмотря на название и сигнатуру, этот метод возвращает яркость всего дисплея, а не отдельного окна. Окно считается принадлежащим тому дисплею, на котором находится его центральный пиксель. (Индекс этого дисплея можно получить с помощью функции SDL_GetWindowDisplayIndex().)

    Args:
        window: окно, используемое для выбора дисплея, яркость которого необходимо узнать. 
    
    Returns:
        яркость дисплея, где 0.0 соответствует полной темноте, а 1.0 — нормальной яркости. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_SetWindowBrightness
    """

def SDL_SetWindowOpacity(window: SDL_Window, opacity: float) -> int:
    """
    Устанавливает прозрачность окна. 

    Значение параметра `opacity` будет приведено к диапазону от 0.0f
    (полностью прозрачное) до 1.0f (полностью непрозрачное). 

    Если установка прозрачности не поддерживается, функция возвращает -1. 

    Args:
        window: окно, для которого устанавливается прозрачность. 
        opacity: значение прозрачности (0.0f — полностью прозрачное, 1.0f — полностью непрозрачное). 
    
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; 
             для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.5. 

    - SDL_GetWindowOpacity
    """

def SDL_GetWindowOpacity(window: SDL_Window) -> float:
    """
    Получение степени непрозрачности окна. 

    Если на данной платформе прозрачность не поддерживается, функция вернет
    значение 1.0f (полная непрозрачность) без возникновения ошибки. 

    Если параметр `out_opacity` равен NULL, он игнорируется. 

    Функция также возвращает -1, если был передан недействительный указатель на окно. 

    Args:
        window: окно, для которого требуется получить текущее значение непрозрачности. 
        out_opacity: указатель на переменную типа float, в которую будет записано значение
                       (0.0f — полностью прозрачное, 1.0f — полностью непрозрачное). 
    
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; 
             подробности можно узнать с помощью функции SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.5. 

    - SDL_SetWindowOpacity
    """

def SDL_SetWindowModalFor(modal_window: SDL_Window, parent_window: SDL_Window) -> int:
    """
    Устанавливает окно в качестве модального по отношению к другому окну. 

    Args:
        modal_window: окно, которое должно стать модальным. 
        parent_window: родительское окно для модального окна. 
    
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; 
             для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.5.
    """

def SDL_SetWindowInputFocus(window: SDL_Window) -> int:
    """
    Явно устанавливает фокус ввода на окно. 

    Скорее всего, вам стоит воспользоваться функцией SDL_RaiseWindow() вместо этой. 
    Применяйте её с осторожностью: можно передать фокус окну, которое
    полностью перекрыто другими окнами. 

    Args:
        window: окно, которое должно получить фокус ввода. 
    
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; 
             для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.5. 

    - SDL_RaiseWindow
"""

# SDL_SetWindowGammaRamp
# SDL_GetWindowGammaRamp

#  SDL_HitTestResult
# SDL_SetWindowHitTest

def SDL_FlashWindow(window: SDL_Window, operation: int) -> int:
    """
    Запросить привлечение внимания к окну со стороны пользователя. 

    Args:
        window: окно, к которому нужно привлечь внимание. 
        operation: операция привлечения внимания (мигания). 
    
    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; для получения
             дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.16.
    """

def SDL_IsScreenSaverEnabled() -> bool:
    """
    Проверяет, включена ли в данный момент экранная заставка. 

    Начиная с версии SDL 2.0.2, экранная заставка по умолчанию отключена. 
    В версиях до SDL 2.0.2 она была включена по умолчанию. 

    Поведение по умолчанию также можно изменить с помощью параметра `SDL_HINT_VIDEO_ALLOW_SCREENSAVER`. 

    Returns:
        Возвращает `TRUE`, если экранная заставка включена, и `FALSE`, если она отключена. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_DisableScreenSaver
    - SDL_EnableScreenSaver
    """

def SDL_EnableScreenSaver() -> None:
    """
    Разрешить включение экранной заставки. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_DisableScreenSaver
    - SDL_IsScreenSaverEnabled
    """

def SDL_DisableScreenSaver() -> None:
    """
    Предотвращает отключение экрана (включение экранной заставки). 

    Если вы отключаете экранную заставку, она будет автоматически включена снова
    при завершении работы SDL. 

    Начиная с версии SDL 2.0.2, экранная заставка по умолчанию отключена. 
    В версиях до SDL 2.0.2 она была включена по умолчанию. 

    Since: 
        Эта функция доступна начиная с SDL 2.0.0. 

    - SDL_EnableScreenSaver
    - SDL_IsScreenSaverEnabled
    """


def SDL_GL_LoadLibrary(path: str) -> int:
    """Загружает библиотеку OpenGL."""

def SDL_GL_GetProcAddress(proc: str) -> int:
    """Возвращает адрес функции OpenGL."""

def SDL_GL_UnloadLibrary() -> None:
    """Выгружает библиотеку OpenGL."""

def SDL_GL_ExtensionSupported(extension: str) -> bool:
    """Проверяет поддержку расширения OpenGL."""

def SDL_GL_ResetAttributes() -> None:
    """Сбрасывает атрибуты OpenGL по умолчанию."""

def SDL_GL_SetAttribute(attr: int, value: int) -> int:
    """Устанавливает атрибут OpenGL."""

def SDL_GL_GetAttribute(attr: int) -> int:
    """Возвращает значение атрибута OpenGL."""

def SDL_GL_CreateContext(window: SDL_Window) -> SDL_GLContext:
    """Создаёт контекст OpenGL для окна."""

def SDL_GL_MakeCurrent(window: SDL_Window, context: SDL_GLContext) -> int:
    """Делает контекст OpenGL текущим для окна."""

def SDL_GL_GetCurrentWindow() -> SDL_Window | None:
    """Возвращает окно, для которого текущий контекст OpenGL является текущим."""

def SDL_GL_GetCurrentContext() -> SDL_GLContext | None:
    """Возвращает текущий контекст OpenGL."""

def SDL_GL_GetDrawableSize(window: SDL_Window) -> tuple[int, int]:
    """Возвращает размер drawable области окна в пикселях."""

def SDL_GL_SetSwapInterval(interval: int) -> int:
    """Устанавливает интервал обмена буферов."""

def SDL_GL_GetSwapInterval() -> int:
    """Возвращает интервал обмена буферов."""

def SDL_GL_SwapWindow(window: SDL_Window) -> None:
    """Обменивает буферы окна."""

def SDL_GL_DeleteContext(context: SDL_GLContext) -> None:
    """Удаляет контекст OpenGL."""