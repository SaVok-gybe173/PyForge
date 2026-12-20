from libc.stdint cimport uint8_t, uint16_t, uint32_t
from cpython.mem cimport PyMem_Malloc, PyMem_Free


cdef class SDL_Color:
    """RGBA цвет (4 байта). Все поля 0..255."""

    def __cinit__(self, r=0, g=0, b=0, a=255):
        self._color.r = <uint8_t>r
        self._color.g = <uint8_t>g
        self._color.b = <uint8_t>b
        self._color.a = <uint8_t>a

    @property
    def r(self): return self._color.r
    @r.setter
    def r(self, v): self._color.r = <uint8_t>v

    @property
    def g(self): return self._color.g
    @g.setter
    def g(self, v): self._color.g = <uint8_t>v

    @property
    def b(self): return self._color.b
    @b.setter
    def b(self, v): self._color.b = <uint8_t>v

    @property
    def a(self): return self._color.a
    @a.setter
    def a(self, v): self._color.a = <uint8_t>v

    def __repr__(self):
        return (f"SDL_Color(r={self._color.r}, g={self._color.g}, "
                f"b={self._color.b}, a={self._color.a})")


cdef class SDL_Palette:
    """Палитра цветов. Создаётся через SDL_AllocPalette(), уничтожается
    через SDL_FreePalette()."""

    def __cinit__(self):
        self._ptr = NULL
        self._owns_ptr = False

    def __dealloc__(self):
        if self._owns_ptr and self._ptr != NULL:
            c_SDL_FreePalette(self._ptr)
        self._ptr = NULL
        self._owns_ptr = False

    @property
    def ncolors(self):
        if self._ptr == NULL:
            return 0
        return self._ptr.ncolors

    @property
    def version(self):
        if self._ptr == NULL:
            return 0
        return self._ptr.version

    @property
    def refcount(self):
        if self._ptr == NULL:
            return 0
        return self._ptr.refcount

    def __repr__(self):
        if self._ptr == NULL:
            return "SDL_Palette(NULL)"
        return f"SDL_Palette(ncolors={self._ptr.ncolors})"


cdef SDL_Palette _wrap_palette(c_SDL_Palette* ptr, bint owns):
    cdef SDL_Palette p = SDL_Palette()
    p._ptr = ptr
    p._owns_ptr = owns
    return p


cdef class SDL_PixelFormat:
    """Описание формата пикселей. Создаётся через SDL_AllocFormat(),
    уничтожается через SDL_FreeFormat() (или при сборке GC)."""

    def __cinit__(self):
        self._ptr = NULL
        self._owns_ptr = False

    def __dealloc__(self):
        if self._owns_ptr and self._ptr != NULL:
            c_SDL_FreeFormat(self._ptr)
        self._ptr = NULL
        self._owns_ptr = False

    @property
    def format(self):
        if self._ptr == NULL: return 0
        return self._ptr.format

    @property
    def BitsPerPixel(self):
        if self._ptr == NULL: return 0
        return self._ptr.BitsPerPixel

    @property
    def BytesPerPixel(self):
        if self._ptr == NULL: return 0
        return self._ptr.BytesPerPixel

    @property
    def Rmask(self):
        if self._ptr == NULL: return 0
        return self._ptr.Rmask

    @property
    def Gmask(self):
        if self._ptr == NULL: return 0
        return self._ptr.Gmask

    @property
    def Bmask(self):
        if self._ptr == NULL: return 0
        return self._ptr.Bmask

    @property
    def Amask(self):
        if self._ptr == NULL: return 0
        return self._ptr.Amask

    @property
    def Rloss(self):
        if self._ptr == NULL: return 0
        return self._ptr.Rloss

    @property
    def Gloss(self):
        if self._ptr == NULL: return 0
        return self._ptr.Gloss

    @property
    def Bloss(self):
        if self._ptr == NULL: return 0
        return self._ptr.Bloss

    @property
    def Aloss(self):
        if self._ptr == NULL: return 0
        return self._ptr.Aloss

    @property
    def Rshift(self):
        if self._ptr == NULL: return 0
        return self._ptr.Rshift

    @property
    def Gshift(self):
        if self._ptr == NULL: return 0
        return self._ptr.Gshift

    @property
    def Bshift(self):
        if self._ptr == NULL: return 0
        return self._ptr.Bshift

    @property
    def Ashift(self):
        if self._ptr == NULL: return 0
        return self._ptr.Ashift

    @property
    def refcount(self):
        if self._ptr == NULL: return 0
        return self._ptr.refcount

    @property
    def palette(self):
        """ВНИМАНИЕ: возвращает новую обёртку SDL_Palette каждый раз.
        Если SDL_PixelFormat будет освобождён — указатель станет висячим."""
        if self._ptr == NULL or self._ptr.palette == NULL:
            return None
        return _wrap_palette(self._ptr.palette, False)

    def __repr__(self):
        if self._ptr == NULL:
            return "SDL_PixelFormat(NULL)"
        return (f"SDL_PixelFormat(format=0x{self._ptr.format:x}, "
                f"BitsPerPixel={self._ptr.BitsPerPixel}, "
                f"BytesPerPixel={self._ptr.BytesPerPixel})")


cdef SDL_PixelFormat _wrap_pixelformat(c_SDL_PixelFormat* ptr, bint owns):
    cdef SDL_PixelFormat p = SDL_PixelFormat()
    p._ptr = ptr
    p._owns_ptr = owns
    return p

cpdef str SDL_GetPixelFormatName(uint32_t format):
    """Возвращает человекочитаемое имя формата пикселей."""
    cdef const char* name = c_SDL_GetPixelFormatName(format)
    if name == NULL:
        return ""
    return name.decode('utf-8', 'replace')


cpdef object SDL_PixelFormatEnumToMasks(uint32_t format):
    """Преобразует SDL_PixelFormatEnum в маски компонентов и bpp.

    Возвращает (bpp, Rmask, Gmask, Bmask, Amask) или None при ошибке.
    """
    cdef int bpp = 0
    cdef uint32_t Rmask = 0, Gmask = 0, Bmask = 0, Amask = 0
    cdef int rc = c_SDL_PixelFormatEnumToMasks(format, &bpp, &Rmask, &Gmask, &Bmask, &Amask)
    if rc == 0:
        return None
    return (bpp, Rmask, Gmask, Bmask, Amask)


cpdef uint32_t SDL_MasksToPixelFormatEnum(int bpp,
                                            uint32_t Rmask,
                                            uint32_t Gmask,
                                            uint32_t Bmask,
                                            uint32_t Amask):
    """Преобразует маски компонентов + bpp в SDL_PixelFormatEnum."""
    return c_SDL_MasksToPixelFormatEnum(bpp, Rmask, Gmask, Bmask, Amask)


cpdef SDL_PixelFormat SDL_AllocFormat(uint32_t pixel_format):
    """Создаёт новый SDL_PixelFormat для указанного формата."""
    cdef c_SDL_PixelFormat* ptr = c_SDL_AllocFormat(pixel_format)
    if ptr == NULL:
        raise RuntimeError("SDL_AllocFormat failed")
    return _wrap_pixelformat(ptr, True)


cpdef void SDL_FreeFormat(SDL_PixelFormat format):
    """Уничтожает SDL_PixelFormat. После вызова объект становится невалидным."""
    if format._owns_ptr and format._ptr != NULL:
        c_SDL_FreeFormat(format._ptr)
        format._ptr = NULL
        format._owns_ptr = False


cpdef SDL_Palette SDL_AllocPalette(int ncolors):
    """Создаёт новую палитру из ncolors цветов."""
    cdef c_SDL_Palette* ptr = c_SDL_AllocPalette(ncolors)
    if ptr == NULL:
        raise RuntimeError("SDL_AllocPalette failed")
    return _wrap_palette(ptr, True)


cpdef int SDL_SetPixelFormatPalette(SDL_PixelFormat format, SDL_Palette palette):
    """Устанавливает палитру для SDL_PixelFormat."""
    if format._ptr == NULL:
        raise RuntimeError("SDL_PixelFormat has been freed")
    return c_SDL_SetPixelFormatPalette(format._ptr, palette._ptr)


cpdef int SDL_SetPaletteColors(SDL_Palette palette, list colors, int firstcolor=0):
    """Заполняет палитру начиная с firstcolor.

    colors — список SDL_Color / объектов с .r/.g/.b/.a / tuple (r,g,b) или (r,g,b,a).
    """
    cdef int n = len(colors)
    cdef c_SDL_Color* arr = NULL
    cdef int i

    if palette._ptr == NULL:
        raise RuntimeError("SDL_Palette has been freed")
    if n == 0:
        return c_SDL_SetPaletteColors(palette._ptr, NULL, firstcolor, 0)

    arr = <c_SDL_Color*>PyMem_Malloc(n * sizeof(c_SDL_Color))
    if arr == NULL:
        raise MemoryError()
    try:
        for i in range(n):
            c = colors[i]
            if isinstance(c, SDL_Color):
                arr[i] = (<SDL_Color>c)._color
            elif isinstance(c, (tuple, list)) and len(c) >= 3:
                arr[i].r = <uint8_t>c[0]
                arr[i].g = <uint8_t>c[1]
                arr[i].b = <uint8_t>c[2]
                arr[i].a = <uint8_t>(c[3] if len(c) >= 4 else 255)
            else:
                arr[i].r = <uint8_t>c.r
                arr[i].g = <uint8_t>c.g
                arr[i].b = <uint8_t>c.b
                arr[i].a = <uint8_t>getattr(c, "a", 255)
        return c_SDL_SetPaletteColors(palette._ptr, arr, firstcolor, n)
    finally:
        PyMem_Free(arr)


cpdef void SDL_FreePalette(SDL_Palette palette):
    """Уничтожает палитру. После вызова объект становится невалидным."""
    if palette._owns_ptr and palette._ptr != NULL:
        c_SDL_FreePalette(palette._ptr)
        palette._ptr = NULL
        palette._owns_ptr = False


cpdef uint32_t SDL_MapRGB(SDL_PixelFormat format, uint32_t r, uint32_t g, uint32_t b):
    """Преобразует RGB в пиксель формата format."""
    if format._ptr == NULL:
        raise RuntimeError("SDL_PixelFormat has been freed")
    return c_SDL_MapRGB(format._ptr, <uint8_t>r, <uint8_t>g, <uint8_t>b)


cpdef uint32_t SDL_MapRGBA(SDL_PixelFormat format, uint32_t r, uint32_t g, uint32_t b, uint32_t a):
    """Преобразует RGBA в пиксель формата format."""
    if format._ptr == NULL:
        raise RuntimeError("SDL_PixelFormat has been freed")
    return c_SDL_MapRGBA(format._ptr, <uint8_t>r, <uint8_t>g, <uint8_t>b, <uint8_t>a)


cpdef tuple SDL_GetRGB(uint32_t pixel, SDL_PixelFormat format):
    """Извлекает RGB из пикселя. Возвращает (r, g, b)."""
    cdef uint8_t r = 0, g = 0, b = 0
    if format._ptr == NULL:
        raise RuntimeError("SDL_PixelFormat has been freed")
    c_SDL_GetRGB(pixel, format._ptr, &r, &g, &b)
    return (r, g, b)


cpdef tuple SDL_GetRGBA(uint32_t pixel, SDL_PixelFormat format):
    """Извлекает RGBA из пикселя. Возвращает (r, g, b, a)."""
    cdef uint8_t r = 0, g = 0, b = 0, a = 0
    if format._ptr == NULL:
        raise RuntimeError("SDL_PixelFormat has been freed")
    c_SDL_GetRGBA(pixel, format._ptr, &r, &g, &b, &a)
    return (r, g, b, a)


cpdef list SDL_CalculateGammaRamp(float gamma):
    """Вычисляет гамма-рампу (256 значений Uint16) для gamma."""
    cdef uint16_t ramp[256]
    c_SDL_CalculateGammaRamp(gamma, ramp)
    return [ramp[i] for i in range(256)]


cpdef uint32_t SDL_PIXELFLAG(uint32_t x):
    return (x >> 28) & 0x0F

cpdef uint32_t SDL_PIXELTYPE(uint32_t x):
    return (x >> 24) & 0x0F

cpdef uint32_t SDL_PIXELORDER(uint32_t x):
    return (x >> 20) & 0x0F

cpdef uint32_t SDL_PIXELLAYOUT(uint32_t x):
    return (x >> 16) & 0x0F

cpdef uint32_t SDL_BITSPERPIXEL(uint32_t x):
    return (x >> 8) & 0xFF

cpdef uint32_t SDL_BYTESPERPIXEL(uint32_t x):
    if SDL_ISPIXELFORMAT_FOURCC(x):
        if x == SDL_PIXELFORMAT_YUY2 or x == SDL_PIXELFORMAT_UYVY or x == SDL_PIXELFORMAT_YVYU:
            return 2
        return 1
    return x & 0xFF

cpdef bint SDL_ISPIXELFORMAT_FOURCC(uint32_t format):
    return (format != 0) and (SDL_PIXELFLAG(format) != 1)

cpdef bint SDL_ISPIXELFORMAT_INDEXED(uint32_t format):
    if SDL_ISPIXELFORMAT_FOURCC(format):
        return False
    t = SDL_PIXELTYPE(format)
    return (t == SDL_PIXELTYPE_INDEX1 or t == SDL_PIXELTYPE_INDEX2 or
            t == SDL_PIXELTYPE_INDEX4 or t == SDL_PIXELTYPE_INDEX8)

cpdef bint SDL_ISPIXELFORMAT_PACKED(uint32_t format):
    if SDL_ISPIXELFORMAT_FOURCC(format):
        return False
    t = SDL_PIXELTYPE(format)
    return (t == SDL_PIXELTYPE_PACKED8 or t == SDL_PIXELTYPE_PACKED16 or
            t == SDL_PIXELTYPE_PACKED32)

cpdef bint SDL_ISPIXELFORMAT_ARRAY(uint32_t format):
    if SDL_ISPIXELFORMAT_FOURCC(format):
        return False
    t = SDL_PIXELTYPE(format)
    return (t == SDL_PIXELTYPE_ARRAYU8 or t == SDL_PIXELTYPE_ARRAYU16 or
            t == SDL_PIXELTYPE_ARRAYU32 or t == SDL_PIXELTYPE_ARRAYF16 or
            t == SDL_PIXELTYPE_ARRAYF32)

cpdef bint SDL_ISPIXELFORMAT_ALPHA(uint32_t format):
    if SDL_ISPIXELFORMAT_PACKED(format):
        o = SDL_PIXELORDER(format)
        return (o == SDL_PACKEDORDER_ARGB or o == SDL_PACKEDORDER_RGBA or
                o == SDL_PACKEDORDER_ABGR or o == SDL_PACKEDORDER_BGRA)
    if SDL_ISPIXELFORMAT_ARRAY(format):
        o = SDL_PIXELORDER(format)
        return (o == SDL_ARRAYORDER_ARGB or o == SDL_ARRAYORDER_RGBA or
                o == SDL_ARRAYORDER_ABGR or o == SDL_ARRAYORDER_BGRA)
    return False