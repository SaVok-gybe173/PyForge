# вся документация взята с https://github.com/libsdl-org/SDL/blob/SDL2/include/SDL_pixels.h

from typing import Final, Callable

import sdl2

type Uint8 = int
type Uint16 = int

# name: Определения прозрачности
#
# Здесь альфа определяется как непрозрачность поверхности.

SDL_ALPHA_OPAQUE: Final[int]        = 255
SDL_ALPHA_TRANSPARENT: Final[int]   = 0

# Тип пикселя.
# SDL_PixelType
SDL_PIXELTYPE_UNKNOWN: Final[int]
SDL_PIXELTYPE_INDEX1: Final[int]
SDL_PIXELTYPE_INDEX4: Final[int]
SDL_PIXELTYPE_INDEX8: Final[int]
SDL_PIXELTYPE_PACKED8: Final[int]
SDL_PIXELTYPE_PACKED16: Final[int]
SDL_PIXELTYPE_PACKED32: Final[int]
SDL_PIXELTYPE_ARRAYU8: Final[int]
SDL_PIXELTYPE_ARRAYU16: Final[int]
SDL_PIXELTYPE_ARRAYU32: Final[int]
SDL_PIXELTYPE_ARRAYF16: Final[int]
SDL_PIXELTYPE_ARRAYF32: Final[int]
SDL_PIXELTYPE_INDEX2: Final[int]    # Это должно находиться в конце списка, чтобы не нарушить существующий ABI.

# Порядок битов в пикселе растрового изображения: от старшего бита к младшему.
# SDL_BitmapOrder
SDL_BITMAPORDER_NONE: Final[int]
SDL_BITMAPORDER_4321: Final[int]
SDL_BITMAPORDER_1234: Final[int]

# Упакованный порядок компонентов: от старшего бита к младшему.
# SDL_PackedOrder
SDL_PACKEDORDER_NONE: Final[int]
SDL_PACKEDORDER_XRGB: Final[int]
SDL_PACKEDORDER_RGBX: Final[int]
SDL_PACKEDORDER_ARGB: Final[int]
SDL_PACKEDORDER_RGBA: Final[int]
SDL_PACKEDORDER_XBGR: Final[int]
SDL_PACKEDORDER_BGRX: Final[int]
SDL_PACKEDORDER_ABGR: Final[int]
SDL_PACKEDORDER_BGRA: Final[int]

# Порядок компонентов в массиве: от младшего байта к старшему.
# !!! FIXME: в версии 2.1 изменить значения так, чтобы они не пересекались
# !!! FIXME:  с SDL_PACKEDORDER_* — это позволит упростить SDL_ISPIXELFORMAT_ALPHA
# SDL_ArrayOrder
SDL_ARRAYORDER_NONE: Final[int]
SDL_ARRAYORDER_RGB:  Final[int]
SDL_ARRAYORDER_RGBA: Final[int]
SDL_ARRAYORDER_ARGB: Final[int]
SDL_ARRAYORDER_BGR:  Final[int]
SDL_ARRAYORDER_BGRA: Final[int]
SDL_ARRAYORDER_ABGR: Final[int]

# Плотное размещение компонентов.
# SDL_PackedLayout
SDL_PACKEDLAYOUT_NONE:    Final[int]
SDL_PACKEDLAYOUT_332:     Final[int]
SDL_PACKEDLAYOUT_4444:    Final[int]
SDL_PACKEDLAYOUT_1555:    Final[int]
SDL_PACKEDLAYOUT_5551:    Final[int]
SDL_PACKEDLAYOUT_565:     Final[int]
SDL_PACKEDLAYOUT_8888:    Final[int]
SDL_PACKEDLAYOUT_2101010: Final[int]
SDL_PACKEDLAYOUT_1010102: Final[int]

# SDL_DEFINE_PIXELFOURCC
# SDL_DEFINE_PIXELFORMAT

SDL_PIXELFLAG: Callable[[int], int]
SDL_PIXELTYPE: Callable[[int], int]
SDL_PIXELORDER: Callable[[int], int]
SDL_PIXELLAYOUT: Callable[[int], int]
SDL_BITSPERPIXEL: Callable[[int], int]
SDL_BYTESPERPIXEL: Callable[[int], int]

SDL_ISPIXELFORMAT_INDEXE: Callable[[int], bool]
SDL_ISPIXELFORMAT_PACKED: Callable[[int], bool]
SDL_ISPIXELFORMAT_ARRAY: Callable[[int], bool]
SDL_ISPIXELFORMAT_ALPHA: Callable[[int], bool]
# Флаг установлен в 1, поскольку 0x1? не входит в диапазон печатных символов ASCII.
SDL_ISPIXELFORMAT_FOURCC: Callable[[int], bool]

# SDL_PixelFormatEnum
SDL_PIXELFORMAT_UNKNOWN: Final[int]          = 0
SDL_PIXELFORMAT_INDEX1LSB: Final[int]        = 0x11100100
SDL_PIXELFORMAT_INDEX1MSB: Final[int]        = 0x11200100
SDL_PIXELFORMAT_INDEX2LSB: Final[int]        = 0x1C100200
SDL_PIXELFORMAT_INDEX2MSB: Final[int]        = 0x1C200200
SDL_PIXELFORMAT_INDEX4LSB: Final[int]        = 0x12100400
SDL_PIXELFORMAT_INDEX4MSB: Final[int]        = 0x12200400
SDL_PIXELFORMAT_INDEX8: Final[int]           = 0x13000801
SDL_PIXELFORMAT_RGB332: Final[int]           = 0x14110801
SDL_PIXELFORMAT_XRGB4444: Final[int]         = 0x15120C02
SDL_PIXELFORMAT_RGB444: Final[int]           = 0x15120C02
SDL_PIXELFORMAT_XBGR4444: Final[int]         = 0x15520C02
SDL_PIXELFORMAT_BGR444: Final[int]           = 0x15520C02
SDL_PIXELFORMAT_XRGB1555: Final[int]         = 0x15130F02
SDL_PIXELFORMAT_RGB555: Final[int]           = 0x15130F02
SDL_PIXELFORMAT_XBGR1555: Final[int]         = 0x15530F02
SDL_PIXELFORMAT_BGR555: Final[int]           = 0x15530F02
SDL_PIXELFORMAT_ARGB4444: Final[int]         = 0x15321002
SDL_PIXELFORMAT_RGBA4444: Final[int]         = 0x15421002
SDL_PIXELFORMAT_ABGR4444: Final[int]         = 0x15721002
SDL_PIXELFORMAT_BGRA4444: Final[int]         = 0x15821002
SDL_PIXELFORMAT_ARGB1555: Final[int]         = 0x15331002
SDL_PIXELFORMAT_RGBA5551: Final[int]         = 0x15441002
SDL_PIXELFORMAT_ABGR1555: Final[int]         = 0x15731002
SDL_PIXELFORMAT_BGRA5551: Final[int]         = 0x15841002
SDL_PIXELFORMAT_RGB565: Final[int]           = 0x15151002
SDL_PIXELFORMAT_BGR565: Final[int]           = 0x15551002
SDL_PIXELFORMAT_RGB24: Final[int]            = 0x17101803
SDL_PIXELFORMAT_BGR24: Final[int]            = 0x17401803
SDL_PIXELFORMAT_XRGB8888: Final[int]         = 0x16161804
SDL_PIXELFORMAT_RGB888: Final[int]           = 0x16161804
SDL_PIXELFORMAT_RGBX8888: Final[int]         = 0x16261804
SDL_PIXELFORMAT_XBGR8888: Final[int]         = 0x16561804
SDL_PIXELFORMAT_BGR888: Final[int]           = 0x16561804
SDL_PIXELFORMAT_BGRX8888: Final[int]         = 0x16661804
SDL_PIXELFORMAT_ARGB8888: Final[int]         = 0x16362004
SDL_PIXELFORMAT_RGBA8888: Final[int]         = 0x16462004
SDL_PIXELFORMAT_ABGR8888: Final[int]         = 0x16762004
SDL_PIXELFORMAT_BGRA8888: Final[int]         = 0x16862004
SDL_PIXELFORMAT_ARGB2101010: Final[int]      = 0x16372004

# Little-endian aliases (x86, ARM64 и т.п.)
SDL_PIXELFORMAT_RGBA32: Final[int]           = 0x16762004
SDL_PIXELFORMAT_ARGB32: Final[int]           = 0x16862004
SDL_PIXELFORMAT_BGRA32: Final[int]           = 0x16362004
SDL_PIXELFORMAT_ABGR32: Final[int]           = 0x16462004
SDL_PIXELFORMAT_RGBX32: Final[int]           = 0x16561804
SDL_PIXELFORMAT_XRGB32: Final[int]           = 0x16661804
SDL_PIXELFORMAT_BGRX32: Final[int]           = 0x16161804
SDL_PIXELFORMAT_XBGR32: Final[int]           = 0x16261804

SDL_PIXELFORMAT_YV12: Final[int]             = 0x32315659
SDL_PIXELFORMAT_IYUV: Final[int]             = 0x56555949
SDL_PIXELFORMAT_YUY2: Final[int]             = 0x32595559
SDL_PIXELFORMAT_UYVY: Final[int]             = 0x59565955
SDL_PIXELFORMAT_YVYU: Final[int]             = 0x55595659
SDL_PIXELFORMAT_NV12: Final[int]             = 0x3231564E
SDL_PIXELFORMAT_NV21: Final[int]             = 0x3132564E
SDL_PIXELFORMAT_EXTERNAL_OES: Final[int]     = 0x2053454F

class SDL_Color:
    """
    Биты этой структуры можно напрямую интерпретировать как
    цвет, упакованный в целое число, в формате SDL_PIXELFORMAT_RGBA32
    (SDL_PIXELFORMAT_ABGR8888 в системах с порядком байтов little-endian и
    SDL_PIXELFORMAT_RGBA8888 в системах с порядком байтов big-endian).
    """
    r: Uint8
    g: Uint8
    b: Uint8
    a: Uint8

class SDL_Palette:
    ncolors: int
    version: int
    refcount: int

class SDL_PixelFormat:
    """
    Структура, содержащая информацию о формате пикселей. 

    Все поля в структуре формата пикселей доступны только для чтения. 

    Формат пикселей может включать либо палитру, либо маски. Если используется палитра,
    то значения `Rmask`, `Gmask`, `Bmask` и `Amask` будут равны 0.
    структуры `SDL_Surface`. Каждая поверхность содержит `SDL_PixelFormat` в поле `format`. 

    Если вы планируете выполнять модификации поверхности на уровне отдельных пикселей,
    вам необходимо понимать, как в SDL хранится информация о цвете. 

    Информацию о современных цветовых пространствах пикселей можно найти в следующей
    статье Википедии: http://en.wikipedia.org/wiki/RGBA_color_space

    - SDL_ConvertSurface
    - SDL_GetRGB
    - SDL_GetRGBA
    - SDL_MapRGB
    - SDL_MapRGBA
    - SDL_AllocFormat
    - SDL_FreeFormat
    """
    format: int
    BitsPerPixel: Uint8
    BytesPerPixel: Uint8
    Rmask: int
    Gmask: int
    Bmask: int
    Amask: int
    Rloss: Uint8
    Gloss: Uint8
    Bloss: Uint8
    Aloss: Uint8
    Rshift: Uint8
    Gshift: Uint8
    Bshift: Uint8
    Ashift: Uint8
    refcount: int

def SDL_GetPixelFormatName(format: int) -> str:
    """
    Получение понятного для человека названия формата пикселей. 

    Args:
        format: формат пикселей, для которого нужно получить название. 

    Returns:
        понятное для человека название указанного формата пикселей или
            `SDL_PIXELFORMAT_UNKNOWN`, если формат не распознан. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0.
    """

def SDL_PixelFormatEnumToMasks(format: int) -> tuple[int, int, int, int, int] | None:
    """
    Преобразует один из перечисленных форматов пикселей в значение количества бит на пиксель (bpp) и маски RGBA. 

    Args:
        format: одно из значений SDL_PixelFormatEnum.

    Returns:
        - bpp указатель на переменную, в которую будет записано количество бит на пиксель (обычно 15, 16 или 32). 
        - Rmask указатель на переменную, в которую будет записана маска для красного канала. 
        - Gmask указатель на переменную, в которую будет записана маска для зеленого канала. 
        - Bmask указатель на переменную, в которую будет записана маска для синего канала. 
        - Amask указатель на переменную, в которую будет записана маска для альфа-канала. 
   
    Since: 
        since Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_MasksToPixelFormatEnum
    """

def SDL_MasksToPixelFormatEnum(bpp: int, Rmask: int, Gmask: int, Bmask: int, Amask: int) -> int:
    """
    Преобразует значение количества бит на пиксель (bpp) и маски RGBA в перечисляемый формат пикселей. 

    Если преобразование невозможно, функция возвращает `SDL_PIXELFORMAT_UNKNOWN`. 

    Args:
        bpp: количество бит на пиксель; обычно 15, 16 или 32.
        Rmask: маска красного канала для данного формата. 
        Gmask: маска зеленого канала для данного формата. 
        Bmask: маска синего канала для данного формата. 
        Amask: маска альфа-канала для данного формата. 

    Returns:
        одно из значений перечисления `SDL_PixelFormatEnum`. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_PixelFormatEnumToMasks
    """

def SDL_AllocFormat(pixel_format: int) -> SDL_PixelFormat:
    """
    Создает структуру SDL_PixelFormat, соответствующую заданному формату пикселей. 

    Возвращаемая структура может быть взята из общего глобального кэша (то есть она не обязательно выделяется заново), 
    поэтому ее не следует изменять — особенно это касается палитры. 
    В противном случае могут возникнуть странные ошибки, 
    например «Blit combination not supported» (комбинация операций копирования пикселей не поддерживается). 

    Args:
        pixel_format: одно из значений перечисления SDL_PixelFormatEnum.

    Returns:
        новую структуру SDL_PixelFormat или NULL в случае ошибки; для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_FreeFormat
    """

def SDL_FreeFormat(format: SDL_PixelFormat) -> None:
    """
    Освобождает структуру SDL_PixelFormat, выделенную с помощью SDL_AllocFormat(). 

    Args:
        format: структура SDL_PixelFormat, которую нужно освободить. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_AllocFormat
    """

def SDL_AllocPalette(ncolors: int) -> SDL_Palette:
    """
    Создает структуру палитры с заданным количеством цветовых элементов. 

    Элементы палитры инициализируются белым цветом. 

    Args:
        ncolors: количество цветовых элементов в палитре.

    Returns:
        указатель на новую структуру SDL_Palette в случае успеха или NULL в случае ошибки (например, при нехватке памяти); 
            для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_FreePalette
    """

def SDL_SetPixelFormatPalette(format: SDL_PixelFormat, palette: SDL_Palette) -> int:
    """
    Устанавливает палитру для структуры формата пикселей. 

    Args:
        format структура SDL_PixelFormat, для которой будет установлена ​​палитра. 
        palette структура SDL_Palette, которая будет использоваться.

    Returns:
        0 в случае успеха или отрицательный код ошибки в случае неудачи; 
             для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_AllocPalette
    - SDL_FreePalette
    """

def SDL_SetPaletteColors(palette: SDL_Palette, colors: list[tuple[int, int, int] | tuple[int, int, int, int] | SDL_Color], firstcolor: int = 0 ) -> int:
    """
    Устанавливает диапазон цветов в палитре. 

    Args:
        palette: изменяемая структура SDL_Palette. 
        colors: массив структур SDL_Color, которые нужно скопировать в палитру. 
        firstcolor: индекс первого элемента палитры, подлежащего изменению.

    Returns:
        0 в случае успеха или отрицательный код ошибки, если не удалось установить
             все цвета; для получения дополнительной информации вызовите SDL_GetError(). 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_AllocPalette
    - SDL_CreateRGBSurface
    """

def SDL_FreePalette(palette: SDL_Palette) -> None:
    """
    Освобождает палитру, созданную с помощью SDL_AllocPalette(). 

    Args:
        palette: структура SDL_Palette, которую нужно освободить. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_AllocPalette
    """

def SDL_MapRGB(format: SDL_PixelFormat, r: int, g: int, b: int) -> int:
    """
    Преобразует RGB-триплет в значение пикселя (полностью непрозрачного) для заданного формата пикселей. 

    Эта функция преобразует цветовое значение RGB в указанный формат пикселей
    и возвращает значение пикселя, которое наилучшим образом соответствует
    заданному цвету RGB в рамках этого формата. 

    Если формат использует палитру (8-битный), функция возвращает индекс
    наиболее близкого по цвету элемента палитры. 

    Если указанный формат пикселей включает альфа-компонент, он будет установлен
    в значение, при котором все биты равны 1 (полная непрозрачность). 

    Если глубина цвета (bpp) формата пикселей меньше 32 бит, неиспользуемые
    старшие биты возвращаемого значения можно игнорировать (например, для
    16-битного формата результат можно привести к типу Uint16, а для
    8-битного — к типу Uint8). 

    Args:
        format: структура SDL_PixelFormat, описывающая формат пикселей. 
        r: красный компонент цвета (в диапазоне 0–255). 
        g: зеленый компонент цвета (в диапазоне 0–255). 
        b: синий компонент цвета (в диапазоне 0–255).

    Returns:
        значение пикселя. 

    Since: 
        Функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetRGB
    - SDL_GetRGBA
    - SDL_MapRGBA
    """

def SDL_MapRGBA(format: SDL_PixelFormat, r: int, g: int, b: int, a: int) -> int:
    """
    Преобразует набор значений RGBA в значение пикселя для заданного формата пикселей. 

    Эта функция преобразует цветовые значения RGBA в указанный формат пикселей
    и возвращает значение пикселя, которое наилучшим образом соответствует
    заданным компонентам RGBA для этого формата. 

    Если в указанном формате пикселей отсутствует альфа-компонент, значение
    альфа-канала игнорируется (аналогично форматам с палитрой). 

    Если формат использует палитру (8-битный), функция возвращает индекс
    наиболее близкого по цвету элемента в этой палитре. 

    Если глубина цвета (bpp) формата составляет менее 32 бит, неиспользуемые
    старшие биты возвращаемого значения можно игнорировать (например, для
    16-битного формата результат можно сохранить в переменную типа Uint16,
    а для 8-битного — в переменную типа Uint8). 

    Args:
        format: структура SDL_PixelFormat, описывающая формат пикселя. 
        r: красный компонент цвета (в диапазоне 0–255). 
        g: зеленый компонент цвета (в диапазоне 0–255). 
        b: синий компонент цвета (в диапазоне 0–255). 
        a: альфа-компонент (прозрачность) (в диапазоне 0–255).

    Returns:
        значение пикселя. 

    Since: 
        Функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetRGB
    - SDL_GetRGBA
    - SDL_MapRGB
    """

def SDL_GetRGB(pixel: int, format: SDL_PixelFormat) -> tuple[int, int, int]:
    """
    Получение значений RGB для пикселя в указанном формате. 

    При преобразовании цветовых компонентов из форматов, в которых на каждый
    компонент RGB отводится менее 8 бит, эта функция использует полный
    8-битный диапазон [0..255] (например, для полностью белого пикселя в формате
    RGB565 (16 бит) результатом будет [0xff, 0xff, 0xff], а не [0xf8, 0xfc, 0xf8]). 

    Args:
        pixel: значение пикселя. 
        format: структура SDL_PixelFormat, описывающая формат пикселя.

    Returns:
        - r указатель, в который будет записан красный компонент. 
        - g указатель, в который будет записан зеленый компонент. 
        - b указатель, в который будет записан синий компонент. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetRGBA
    - SDL_MapRGB
    - SDL_MapRGBA
    """

def SDL_GetRGBA(pixel: int, format: SDL_PixelFormat) -> tuple[int, int, int, int]:
    """
    Получение значений RGBA для пикселя в указанном формате. 

    При преобразовании цветовых компонентов из форматов, в которых на каждый
    RGB-компонент отводится менее 8 бит, данная функция использует полный
    8-битный диапазон [0..255] (например, для полностью белого пикселя в формате
    RGB565 (16 бит) будет возвращено значение [0xff, 0xff, 0xff], а не [0xf8,
    0xfc, 0xf8]). 

    Если в формате поверхности отсутствует альфа-компонент, то в качестве
    значения альфа-канала будет возвращено 0xff (100% непрозрачность). 

    Args:
        pixel: значение пикселя.
        format: структура SDL_PixelFormat, описывающая формат пикселя.

    Returns:
        - r указатель, по которому будет записан красный компонент. 
        - g указатель, по которому будет записан зеленый компонент. 
        - b указатель, по которому будет записан синий компонент. 
        - a указатель, по которому будет записан альфа-компонент. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_GetRGB
    - SDL_MapRGB
    - SDL_MapRGBA
    """

def SDL_CalculateGammaRamp(gamma: float) -> list[Uint16]:
    """
    Вычисляет гамма-кривую (gamma ramp), состоящую из 256 значений, для заданного коэффициента гаммы. 

    Args:
        gamma: коэффициент гаммы, где 0.0 соответствует черному цвету, а 1.0 — линейному отображению (без изменений).
        
    Returns:
        массив из 256 значений, в который будет записана гамма-кривая. 

    Since: 
        Эта функция доступна начиная с версии SDL 2.0.0. 

    - SDL_SetWindowGammaRamp
    """