from libc.stdint cimport uint8_t, uint16_t, uint32_t

from .rect cimport c_SDL_Rect


cdef extern from "SDL_pixels.h":

    ctypedef struct c_SDL_Color "SDL_Color":
        uint8_t r
        uint8_t g
        uint8_t b
        uint8_t a

    ctypedef struct c_SDL_Palette "SDL_Palette":
        int ncolors
        c_SDL_Color *colors
        uint32_t version
        int refcount

    ctypedef struct c_SDL_PixelFormat "SDL_PixelFormat":
        uint32_t format
        c_SDL_Palette *palette
        uint8_t BitsPerPixel
        uint8_t BytesPerPixel
        uint8_t padding[2]
        uint32_t Rmask
        uint32_t Gmask
        uint32_t Bmask
        uint32_t Amask
        uint8_t Rloss
        uint8_t Gloss
        uint8_t Bloss
        uint8_t Aloss
        uint8_t Rshift
        uint8_t Gshift
        uint8_t Bshift
        uint8_t Ashift
        int refcount
        c_SDL_PixelFormat *next

    const char* c_SDL_GetPixelFormatName "SDL_GetPixelFormatName" (uint32_t format)

    int c_SDL_PixelFormatEnumToMasks "SDL_PixelFormatEnumToMasks" (
        uint32_t format, int *bpp,
        uint32_t *Rmask, uint32_t *Gmask, uint32_t *Bmask, uint32_t *Amask)

    uint32_t c_SDL_MasksToPixelFormatEnum "SDL_MasksToPixelFormatEnum" (
        int bpp, uint32_t Rmask, uint32_t Gmask, uint32_t Bmask, uint32_t Amask)

    c_SDL_PixelFormat* c_SDL_AllocFormat "SDL_AllocFormat" (uint32_t pixel_format)
    void c_SDL_FreeFormat "SDL_FreeFormat" (c_SDL_PixelFormat *format)

    c_SDL_Palette* c_SDL_AllocPalette "SDL_AllocPalette" (int ncolors)
    int c_SDL_SetPixelFormatPalette "SDL_SetPixelFormatPalette" (
        c_SDL_PixelFormat *format, c_SDL_Palette *palette)
    int c_SDL_SetPaletteColors "SDL_SetPaletteColors" (
        c_SDL_Palette *palette, const c_SDL_Color *colors,
        int firstcolor, int ncolors)
    void c_SDL_FreePalette "SDL_FreePalette" (c_SDL_Palette *palette)

    uint32_t c_SDL_MapRGB "SDL_MapRGB" (
        const c_SDL_PixelFormat *format, uint8_t r, uint8_t g, uint8_t b)
    uint32_t c_SDL_MapRGBA "SDL_MapRGBA" (
        const c_SDL_PixelFormat *format, uint8_t r, uint8_t g, uint8_t b, uint8_t a)

    void c_SDL_GetRGB "SDL_GetRGB" (
        uint32_t pixel, const c_SDL_PixelFormat *format,
        uint8_t *r, uint8_t *g, uint8_t *b)
    void c_SDL_GetRGBA "SDL_GetRGBA" (
        uint32_t pixel, const c_SDL_PixelFormat *format,
        uint8_t *r, uint8_t *g, uint8_t *b, uint8_t *a)

    void c_SDL_CalculateGammaRamp "SDL_CalculateGammaRamp" (float gamma, uint16_t *ramp)


cpdef enum:
    SDL_ALPHA_OPAQUE      = 255
    SDL_ALPHA_TRANSPARENT = 0

    # SDL_PixelType
    SDL_PIXELTYPE_UNKNOWN    = 0
    SDL_PIXELTYPE_INDEX1     = 1
    SDL_PIXELTYPE_INDEX4     = 2
    SDL_PIXELTYPE_INDEX8     = 3
    SDL_PIXELTYPE_PACKED8    = 4
    SDL_PIXELTYPE_PACKED16   = 5
    SDL_PIXELTYPE_PACKED32   = 6
    SDL_PIXELTYPE_ARRAYU8    = 7
    SDL_PIXELTYPE_ARRAYU16   = 8
    SDL_PIXELTYPE_ARRAYU32   = 9
    SDL_PIXELTYPE_ARRAYF16   = 10
    SDL_PIXELTYPE_ARRAYF32   = 11
    SDL_PIXELTYPE_INDEX2     = 12

    # SDL_BitmapOrder
    SDL_BITMAPORDER_NONE = 0
    SDL_BITMAPORDER_4321 = 1
    SDL_BITMAPORDER_1234 = 2

    # SDL_PackedOrder
    SDL_PACKEDORDER_NONE = 0
    SDL_PACKEDORDER_XRGB = 1
    SDL_PACKEDORDER_RGBX = 2
    SDL_PACKEDORDER_ARGB = 3
    SDL_PACKEDORDER_RGBA = 4
    SDL_PACKEDORDER_XBGR = 5
    SDL_PACKEDORDER_BGRX = 6
    SDL_PACKEDORDER_ABGR = 7
    SDL_PACKEDORDER_BGRA = 8

    # SDL_ArrayOrder
    SDL_ARRAYORDER_NONE = 0
    SDL_ARRAYORDER_RGB  = 1
    SDL_ARRAYORDER_RGBA = 2
    SDL_ARRAYORDER_ARGB = 3
    SDL_ARRAYORDER_BGR  = 4
    SDL_ARRAYORDER_BGRA = 5
    SDL_ARRAYORDER_ABGR = 6

    # SDL_PackedLayout
    SDL_PACKEDLAYOUT_NONE    = 0
    SDL_PACKEDLAYOUT_332     = 1
    SDL_PACKEDLAYOUT_4444    = 2
    SDL_PACKEDLAYOUT_1555    = 3
    SDL_PACKEDLAYOUT_5551    = 4
    SDL_PACKEDLAYOUT_565     = 5
    SDL_PACKEDLAYOUT_8888    = 6
    SDL_PACKEDLAYOUT_2101010 = 7
    SDL_PACKEDLAYOUT_1010102 = 8

    # SDL_PixelFormatEnum
    SDL_PIXELFORMAT_UNKNOWN          = 0
    SDL_PIXELFORMAT_INDEX1LSB        = 0x11100100
    SDL_PIXELFORMAT_INDEX1MSB        = 0x11200100
    SDL_PIXELFORMAT_INDEX2LSB        = 0x1C100200
    SDL_PIXELFORMAT_INDEX2MSB        = 0x1C200200
    SDL_PIXELFORMAT_INDEX4LSB        = 0x12100400
    SDL_PIXELFORMAT_INDEX4MSB        = 0x12200400
    SDL_PIXELFORMAT_INDEX8           = 0x13000801
    SDL_PIXELFORMAT_RGB332           = 0x14110801
    SDL_PIXELFORMAT_XRGB4444         = 0x15120C02
    SDL_PIXELFORMAT_RGB444           = 0x15120C02
    SDL_PIXELFORMAT_XBGR4444         = 0x15520C02
    SDL_PIXELFORMAT_BGR444           = 0x15520C02
    SDL_PIXELFORMAT_XRGB1555         = 0x15130F02
    SDL_PIXELFORMAT_RGB555           = 0x15130F02
    SDL_PIXELFORMAT_XBGR1555         = 0x15530F02
    SDL_PIXELFORMAT_BGR555           = 0x15530F02
    SDL_PIXELFORMAT_ARGB4444         = 0x15321002
    SDL_PIXELFORMAT_RGBA4444         = 0x15421002
    SDL_PIXELFORMAT_ABGR4444         = 0x15721002
    SDL_PIXELFORMAT_BGRA4444         = 0x15821002
    SDL_PIXELFORMAT_ARGB1555         = 0x15331002
    SDL_PIXELFORMAT_RGBA5551         = 0x15441002
    SDL_PIXELFORMAT_ABGR1555         = 0x15731002
    SDL_PIXELFORMAT_BGRA5551         = 0x15841002
    SDL_PIXELFORMAT_RGB565           = 0x15151002
    SDL_PIXELFORMAT_BGR565           = 0x15551002
    SDL_PIXELFORMAT_RGB24            = 0x17101803
    SDL_PIXELFORMAT_BGR24            = 0x17401803
    SDL_PIXELFORMAT_XRGB8888         = 0x16161804
    SDL_PIXELFORMAT_RGB888           = 0x16161804
    SDL_PIXELFORMAT_RGBX8888         = 0x16261804
    SDL_PIXELFORMAT_XBGR8888         = 0x16561804
    SDL_PIXELFORMAT_BGR888           = 0x16561804
    SDL_PIXELFORMAT_BGRX8888         = 0x16661804
    SDL_PIXELFORMAT_ARGB8888         = 0x16362004
    SDL_PIXELFORMAT_RGBA8888         = 0x16462004
    SDL_PIXELFORMAT_ABGR8888         = 0x16762004
    SDL_PIXELFORMAT_BGRA8888         = 0x16862004
    SDL_PIXELFORMAT_ARGB2101010      = 0x16372004

    # Little-endian aliases (x86, ARM64 и т.п.)
    SDL_PIXELFORMAT_RGBA32           = 0x16762004
    SDL_PIXELFORMAT_ARGB32           = 0x16862004
    SDL_PIXELFORMAT_BGRA32           = 0x16362004
    SDL_PIXELFORMAT_ABGR32           = 0x16462004
    SDL_PIXELFORMAT_RGBX32           = 0x16561804
    SDL_PIXELFORMAT_XRGB32           = 0x16661804
    SDL_PIXELFORMAT_BGRX32           = 0x16161804
    SDL_PIXELFORMAT_XBGR32           = 0x16261804

    SDL_PIXELFORMAT_YV12             = 0x32315659
    SDL_PIXELFORMAT_IYUV             = 0x56555949
    SDL_PIXELFORMAT_YUY2             = 0x32595559
    SDL_PIXELFORMAT_UYVY             = 0x59565955
    SDL_PIXELFORMAT_YVYU             = 0x55595659
    SDL_PIXELFORMAT_NV12             = 0x3231564E
    SDL_PIXELFORMAT_NV21             = 0x3132564E
    SDL_PIXELFORMAT_EXTERNAL_OES     = 0x2053454F


cdef class SDL_Color:
    cdef c_SDL_Color _color

cdef class SDL_Palette:
    cdef c_SDL_Palette *_ptr
    cdef bint _owns_ptr

cdef class SDL_PixelFormat:
    cdef c_SDL_PixelFormat *_ptr
    cdef bint _owns_ptr


# Внутренние C-функции для обёртки указателей
cdef SDL_Palette _wrap_palette(c_SDL_Palette* ptr, bint owns)
cdef SDL_PixelFormat _wrap_pixelformat(c_SDL_PixelFormat* ptr, bint owns)


cpdef str SDL_GetPixelFormatName(uint32_t format)
cpdef object SDL_PixelFormatEnumToMasks(uint32_t format)
cpdef uint32_t SDL_MasksToPixelFormatEnum(int bpp, uint32_t Rmask, uint32_t Gmask, uint32_t Bmask, uint32_t Amask)

cpdef SDL_PixelFormat SDL_AllocFormat(uint32_t pixel_format)
cpdef void SDL_FreeFormat(SDL_PixelFormat format)

cpdef SDL_Palette SDL_AllocPalette(int ncolors)
cpdef int SDL_SetPixelFormatPalette(SDL_PixelFormat format, SDL_Palette palette)
cpdef int SDL_SetPaletteColors(SDL_Palette palette, list colors, int firstcolor=*)
cpdef void SDL_FreePalette(SDL_Palette palette)

cpdef uint32_t SDL_MapRGB(SDL_PixelFormat format, uint32_t r, uint32_t g, uint32_t b)
cpdef uint32_t SDL_MapRGBA(SDL_PixelFormat format, uint32_t r, uint32_t g, uint32_t b, uint32_t a)
cpdef tuple SDL_GetRGB(uint32_t pixel, SDL_PixelFormat format)
cpdef tuple SDL_GetRGBA(uint32_t pixel, SDL_PixelFormat format)

cpdef list SDL_CalculateGammaRamp(float gamma)

cpdef uint32_t SDL_PIXELFLAG(uint32_t x)
cpdef uint32_t SDL_PIXELTYPE(uint32_t x)
cpdef uint32_t SDL_PIXELORDER(uint32_t x)
cpdef uint32_t SDL_PIXELLAYOUT(uint32_t x)
cpdef uint32_t SDL_BITSPERPIXEL(uint32_t x)
cpdef uint32_t SDL_BYTESPERPIXEL(uint32_t x)
cpdef bint SDL_ISPIXELFORMAT_INDEXED(uint32_t format)
cpdef bint SDL_ISPIXELFORMAT_PACKED(uint32_t format)
cpdef bint SDL_ISPIXELFORMAT_ARRAY(uint32_t format)
cpdef bint SDL_ISPIXELFORMAT_ALPHA(uint32_t format)
cpdef bint SDL_ISPIXELFORMAT_FOURCC(uint32_t format)

