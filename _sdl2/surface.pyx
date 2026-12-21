from libc.stdint cimport uint8_t, uint32_t
from libc.stddef cimport size_t

from .error cimport SDL_GetError
from .pixels cimport (
    SDL_PixelFormat, SDL_Palette,
    c_SDL_PixelFormat, c_SDL_Palette,
    _wrap_pixelformat, _wrap_palette,
)
from .rect cimport SDL_Rect, c_SDL_Rect


cdef SDL_Surface _wrap_surface(c_SDL_Surface* ptr, bint owns):
    """Создаёт Python-обёртку SDL_Surface вокруг C-указателя.

    owns=True: SDL_FreeSurface будет вызван в __dealloc__ (нормальный путь
    для SDL_Create*, SDL_Convert*, SDL_Duplicate*, SDL_LoadBMP).
    owns=False: указатель не освобождается (например, для surface, принадлежащей окну).
    """
    cdef SDL_Surface s = SDL_Surface()
    s._ptr = ptr
    s._owns_ptr = owns
    return s


cdef void _fill_rect(c_SDL_Rect* dst, object src):
    """Заполняет C-структуру SDL_Rect из SDL_Rect / tuple / duck-typed объекта."""
    if isinstance(src, SDL_Rect):
        dst.x = (<SDL_Rect>src)._rect.x
        dst.y = (<SDL_Rect>src)._rect.y
        dst.w = (<SDL_Rect>src)._rect.w
        dst.h = (<SDL_Rect>src)._rect.h
    elif isinstance(src, (tuple, list)):
        dst.x = <int>src[0]
        dst.y = <int>src[1]
        dst.w = <int>src[2]
        dst.h = <int>src[3]
    else:
        dst.x = <int>src.x
        dst.y = <int>src.y
        dst.w = <int>src.w
        dst.h = <int>src.h


cdef void _require_ptr(SDL_Surface surface):
    if surface._ptr == NULL:
        raise RuntimeError("SDL_Surface has been freed")


cdef class SDL_Surface:
    """Surface - блок пикселей в памяти.

    Владеет C-структурой SDL_Surface (если _owns_ptr=True). При сборке GC
    вызывает SDL_FreeSurface, поэтому не храните ссылку на SDL_Surface
    дольше, чем нужно.
    """

    def __cinit__(self):
        self._ptr = NULL
        self._owns_ptr = False

    def __dealloc__(self):
        if self._owns_ptr and self._ptr != NULL:
            c_SDL_FreeSurface(self._ptr)
        self._ptr = NULL
        self._owns_ptr = False

    @property
    def flags(self):
        if self._ptr == NULL: return 0
        return self._ptr.flags

    @property
    def format(self):
        """SDL_PixelFormat - формат пикселей (владение: не наше)."""
        if self._ptr == NULL or self._ptr.format == NULL:
            return None
        return _wrap_pixelformat(self._ptr.format, False)

    @property
    def w(self):
        if self._ptr == NULL: return 0
        return self._ptr.w

    @property
    def h(self):
        if self._ptr == NULL: return 0
        return self._ptr.h

    @property
    def pitch(self):
        if self._ptr == NULL: return 0
        return self._ptr.pitch

    @property
    def pixels(self):
        """Адрес буфера пикселей как int."""
        if self._ptr == NULL: return 0
        return <size_t>self._ptr.pixels

    @property
    def userdata(self):
        if self._ptr == NULL: return 0
        return <size_t>self._ptr.userdata

    @userdata.setter
    def userdata(self, value):
        if self._ptr == NULL:
            raise RuntimeError("SDL_Surface has been freed")
        if value is None:
            self._ptr.userdata = NULL
        else:
            self._ptr.userdata = <void*><size_t>int(value)

    @property
    def locked(self):
        if self._ptr == NULL: return 0
        return self._ptr.locked

    @property
    def clip_rect(self):
        if self._ptr == NULL: return None
        cdef c_SDL_Rect r = self._ptr.clip_rect
        return SDL_Rect(r.x, r.y, r.w, r.h)

    @property
    def refcount(self):
        if self._ptr == NULL: return 0
        return self._ptr.refcount

    def pixels_bytes(self):
        """Копирует буфер пикселей в bytes.

        Размер = pitch * h (включая padding строк). Для упакованных форматов
        без padding это w * h * BytesPerPixel.
        """
        if self._ptr == NULL:
            raise RuntimeError("SDL_Surface has been freed")
        if self._ptr.pixels == NULL:
            return b''
        cdef size_t n = <size_t>self._ptr.pitch * <size_t>self._ptr.h
        return (<char*>self._ptr.pixels)[:n]

    def __repr__(self):
        if self._ptr == NULL:
            return "SDL_Surface(NULL)"
        return (f"SDL_Surface(w={self._ptr.w}, h={self._ptr.h}, "
                f"pitch={self._ptr.pitch}, flags=0x{self._ptr.flags:x})")


#  Макрос
cpdef bint SDL_MUSTLOCK(SDL_Surface surface):
    """TRUE, если surface требует LockSurface перед доступом к pixels."""
    _require_ptr(surface)
    return (surface._ptr.flags & SDL_RLEACCEL) != 0


cpdef SDL_Surface SDL_CreateRGBSurface(uint32_t flags, int width, int height, int depth,
                                        uint32_t Rmask, uint32_t Gmask, uint32_t Bmask, uint32_t Amask):
    """Создаёт поверхность с явными масками компонентов."""
    cdef c_SDL_Surface* ptr = c_SDL_CreateRGBSurface(flags, width, height, depth,
                                                      Rmask, Gmask, Bmask, Amask)
    if ptr == NULL:
        raise RuntimeError("SDL_CreateRGBSurface: " + SDL_GetError())
    return _wrap_surface(ptr, True)

cpdef SDL_Surface SDL_CreateRGBSurfaceWithFormat(uint32_t flags, int width, int height,
                                                  int depth, uint32_t format):
    """Создаёт поверхность с указанным SDL_PixelFormatEnum."""
    cdef c_SDL_Surface* ptr = c_SDL_CreateRGBSurfaceWithFormat(
        flags, width, height, depth, format)
    if ptr == NULL:
        raise RuntimeError("SDL_CreateRGBSurfaceWithFormat: " + SDL_GetError())
    return _wrap_surface(ptr, True)

cpdef SDL_Surface SDL_CreateRGBSurfaceFrom(object pixels_data, int width, int height,
                                            int depth, int pitch,
                                            uint32_t Rmask, uint32_t Gmask,
                                            uint32_t Bmask, uint32_t Amask):
    """Создаёт surface, оборачивающий внешний буфер пикселей.

    pixels_data - bytes / bytearray / memoryview. Буфер должен жить, пока
    используется surface. SDL_FreeSurface (при GC) не освободит пиксели -
    их владелец остаётся за вами.
    """
    cdef void* pixels_ptr = NULL
    if pixels_data is not None:
        if isinstance(pixels_data, (bytes, bytearray, memoryview)):
            pixels_ptr = <void*>pixels_data
        else:
            pixels_ptr = <void*><size_t>int(pixels_data)
    cdef c_SDL_Surface* ptr = c_SDL_CreateRGBSurfaceFrom(
        pixels_ptr, width, height, depth, pitch, Rmask, Gmask, Bmask, Amask)
    if ptr == NULL:
        raise RuntimeError("SDL_CreateRGBSurfaceFrom: " + SDL_GetError())
    return _wrap_surface(ptr, True)

cpdef SDL_Surface SDL_CreateRGBSurfaceWithFormatFrom(object pixels_data, int width,
                                                      int height, int depth, int pitch,
                                                      uint32_t format):
    """Создаёт surface из внешнего буфера с указанным SDL_PixelFormatEnum."""
    cdef void* pixels_ptr = NULL
    if pixels_data is not None:
        if isinstance(pixels_data, (bytes, bytearray, memoryview)):
            pixels_ptr = <void*>pixels_data
        else:
            pixels_ptr = <void*><size_t>int(pixels_data)
    cdef c_SDL_Surface* ptr = c_SDL_CreateRGBSurfaceWithFormatFrom(
        pixels_ptr, width, height, depth, pitch, format)
    if ptr == NULL:
        raise RuntimeError("SDL_CreateRGBSurfaceWithFormatFrom: " + SDL_GetError())
    return _wrap_surface(ptr, True)

cpdef void SDL_FreeSurface(SDL_Surface surface):
    """Освобождает SDL_Surface немедленно. Объект становится невалидным."""
    if surface._ptr != NULL and surface._owns_ptr:
        c_SDL_FreeSurface(surface._ptr)
    surface._ptr = NULL
    surface._owns_ptr = False


cpdef int SDL_SetSurfacePalette(SDL_Surface surface, SDL_Palette palette):
    _require_ptr(surface)
    if palette._ptr == NULL:
        raise RuntimeError("SDL_Palette has been freed")
    return c_SDL_SetSurfacePalette(surface._ptr, palette._ptr)

cpdef int SDL_LockSurface(SDL_Surface surface):
    _require_ptr(surface)
    return c_SDL_LockSurface(surface._ptr)

cpdef void SDL_UnlockSurface(SDL_Surface surface):
    _require_ptr(surface)
    c_SDL_UnlockSurface(surface._ptr)


cpdef SDL_Surface SDL_LoadBMP(str file):
    """Загружает BMP-файл в новую SDL_Surface."""
    cdef bytes fb = file.encode('utf-8')
    cdef c_SDL_RWops* rw = c_SDL_RWFromFile(fb, b"rb")
    if rw == NULL:
        raise RuntimeError("SDL_LoadBMP(" + file + "): " + SDL_GetError())
    # freesrc=1 → SDL_RWclose сам вызовется
    cdef c_SDL_Surface* ptr = c_SDL_LoadBMP_RW(rw, 1)
    if ptr == NULL:
        raise RuntimeError("SDL_LoadBMP(" + file + "): " + SDL_GetError())
    return _wrap_surface(ptr, True)

cpdef int SDL_SaveBMP(SDL_Surface surface, str file):
    """Сохраняет SDL_Surface в BMP-файл. Возвращает 0 при успехе."""
    _require_ptr(surface)
    cdef bytes fb = file.encode('utf-8')
    cdef c_SDL_RWops* rw = c_SDL_RWFromFile(fb, b"wb")
    if rw == NULL:
        raise RuntimeError("SDL_SaveBMP(" + file + "): " + SDL_GetError())
    return c_SDL_SaveBMP_RW(surface._ptr, rw, 1)


cpdef int SDL_SetSurfaceRLE(SDL_Surface surface, bint flag):
    _require_ptr(surface)
    return c_SDL_SetSurfaceRLE(surface._ptr, 1 if flag else 0)

cpdef bint SDL_HasSurfaceRLE(SDL_Surface surface):
    _require_ptr(surface)
    return c_SDL_HasSurfaceRLE(surface._ptr) != 0

cpdef int SDL_SetColorKey(SDL_Surface surface, bint flag, uint32_t key):
    _require_ptr(surface)
    return c_SDL_SetColorKey(surface._ptr, 1 if flag else 0, key)

cpdef bint SDL_HasColorKey(SDL_Surface surface):
    _require_ptr(surface)
    return c_SDL_HasColorKey(surface._ptr) != 0

cpdef object SDL_GetColorKey(SDL_Surface surface):
    """Возвращает цветовой ключ как int или None."""
    _require_ptr(surface)
    cdef uint32_t key = 0
    cdef int rc = c_SDL_GetColorKey(surface._ptr, &key)
    if rc != 0:
        return None
    return key


cpdef int SDL_SetSurfaceColorMod(SDL_Surface surface, int r, int g, int b):
    _require_ptr(surface)
    return c_SDL_SetSurfaceColorMod(surface._ptr, <uint8_t>r, <uint8_t>g, <uint8_t>b)

cpdef tuple SDL_GetSurfaceColorMod(SDL_Surface surface):
    _require_ptr(surface)
    cdef uint8_t r = 0, g = 0, b = 0
    c_SDL_GetSurfaceColorMod(surface._ptr, &r, &g, &b)
    return (r, g, b)

cpdef int SDL_SetSurfaceAlphaMod(SDL_Surface surface, int alpha):
    _require_ptr(surface)
    return c_SDL_SetSurfaceAlphaMod(surface._ptr, <uint8_t>alpha)

cpdef int SDL_GetSurfaceAlphaMod(SDL_Surface surface):
    _require_ptr(surface)
    cdef uint8_t a = 0
    cdef int rc = c_SDL_GetSurfaceAlphaMod(surface._ptr, &a)
    if rc != 0:
        return 0
    return a


cpdef int SDL_SetSurfaceBlendMode(SDL_Surface surface, int blendMode):
    _require_ptr(surface)
    return c_SDL_SetSurfaceBlendMode(surface._ptr, blendMode)

cpdef int SDL_GetSurfaceBlendMode(SDL_Surface surface):
    _require_ptr(surface)
    cdef int mode = 0
    cdef int rc = c_SDL_GetSurfaceBlendMode(surface._ptr, &mode)
    if rc != 0:
        raise RuntimeError("SDL_GetSurfaceBlendMode: " + SDL_GetError())
    return mode


cpdef bint SDL_SetClipRect(SDL_Surface surface, object rect_obj):
    """Устанавливает clip-прямоугольник. None → отключить clip.

    Возвращает True, если прямоугольник пересекается с поверхностью.
    """
    _require_ptr(surface)
    cdef c_SDL_Rect rc
    cdef c_SDL_Rect* p_rc = NULL
    if rect_obj is not None:
        _fill_rect(&rc, rect_obj)
        p_rc = &rc
    return c_SDL_SetClipRect(surface._ptr, p_rc) != 0


cpdef SDL_Rect SDL_GetClipRect(SDL_Surface surface):
    """Возвращает текущий clip-прямоугольник."""
    _require_ptr(surface)
    cdef c_SDL_Rect rc
    c_SDL_GetClipRect(surface._ptr, &rc)
    return SDL_Rect(rc.x, rc.y, rc.w, rc.h)


cpdef SDL_Surface SDL_DuplicateSurface(SDL_Surface surface):
    _require_ptr(surface)
    cdef c_SDL_Surface* ptr = c_SDL_DuplicateSurface(surface._ptr)
    if ptr == NULL:
        raise RuntimeError("SDL_DuplicateSurface: " + SDL_GetError())
    return _wrap_surface(ptr, True)

cpdef SDL_Surface SDL_ConvertSurface(SDL_Surface src, SDL_PixelFormat fmt, uint32_t flags=0):
    _require_ptr(src)
    if fmt._ptr == NULL:
        raise RuntimeError("SDL_PixelFormat has been freed")
    cdef c_SDL_Surface* ptr = c_SDL_ConvertSurface(src._ptr, fmt._ptr, flags)
    if ptr == NULL:
        raise RuntimeError("SDL_ConvertSurface: " + SDL_GetError())
    return _wrap_surface(ptr, True)

cpdef SDL_Surface SDL_ConvertSurfaceFormat(SDL_Surface src, uint32_t pixel_format, uint32_t flags=0):
    _require_ptr(src)
    cdef c_SDL_Surface* ptr = c_SDL_ConvertSurfaceFormat(src._ptr, pixel_format, flags)
    if ptr == NULL:
        raise RuntimeError("SDL_ConvertSurfaceFormat: " + SDL_GetError())
    return _wrap_surface(ptr, True)


cpdef int SDL_FillRect(SDL_Surface dst, object rect_obj, uint32_t color):
    """Заливает прямоугольник (или всю поверхность, если rect_obj is None)."""
    _require_ptr(dst)
    cdef c_SDL_Rect rc
    cdef c_SDL_Rect* p_rc = NULL
    if rect_obj is not None:
        _fill_rect(&rc, rect_obj)
        p_rc = &rc
    return c_SDL_FillRect(dst._ptr, p_rc, color)

cpdef int SDL_FillRects(SDL_Surface dst, list rects, uint32_t color):
    """Заливает несколько прямоугольников."""
    _require_ptr(dst)
    cdef int n = len(rects)
    if n == 0:
        return 0
    from cpython.mem cimport PyMem_Malloc, PyMem_Free
    cdef c_SDL_Rect* arr = <c_SDL_Rect*>PyMem_Malloc(n * sizeof(c_SDL_Rect))
    if arr == NULL:
        raise MemoryError()
    cdef int i
    try:
        for i in range(n):
            _fill_rect(&arr[i], rects[i])
        return c_SDL_FillRects(dst._ptr, arr, n, color)
    finally:
        PyMem_Free(arr)


cpdef int SDL_UpperBlit(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect):
    """Копирует пиксели (с обрезкой по clip-прямоугольнику dst).

    srcrect/dstrect - SDL_Rect / tuple / duck-typed / None.
    None означает «весь src» / «позиция (0,0)».
    """
    _require_ptr(src)
    _require_ptr(dst)
    cdef c_SDL_Rect src_rc, dst_rc
    cdef c_SDL_Rect* p_src = NULL
    cdef c_SDL_Rect* p_dst = NULL
    if srcrect is not None:
        _fill_rect(&src_rc, srcrect)
        p_src = &src_rc
    if dstrect is not None:
        _fill_rect(&dst_rc, dstrect)
        p_dst = &dst_rc
    return c_SDL_UpperBlit(src._ptr, p_src, dst._ptr, p_dst)

cpdef int SDL_LowerBlit(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect):
    _require_ptr(src)
    _require_ptr(dst)
    cdef c_SDL_Rect src_rc, dst_rc
    cdef c_SDL_Rect* p_src = NULL
    cdef c_SDL_Rect* p_dst = NULL
    if srcrect is not None:
        _fill_rect(&src_rc, srcrect)
        p_src = &src_rc
    if dstrect is not None:
        _fill_rect(&dst_rc, dstrect)
        p_dst = &dst_rc
    return c_SDL_LowerBlit(src._ptr, p_src, dst._ptr, p_dst)

cpdef int SDL_SoftStretch(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect):
    _require_ptr(src)
    _require_ptr(dst)
    cdef c_SDL_Rect src_rc, dst_rc
    cdef c_SDL_Rect* p_src = NULL
    cdef c_SDL_Rect* p_dst = NULL
    if srcrect is not None:
        _fill_rect(&src_rc, srcrect)
        p_src = &src_rc
    if dstrect is not None:
        _fill_rect(&dst_rc, dstrect)
        p_dst = &dst_rc
    return c_SDL_SoftStretch(src._ptr, p_src, dst._ptr, p_dst)

cpdef int SDL_SoftStretchLinear(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect):
    _require_ptr(src)
    _require_ptr(dst)
    cdef c_SDL_Rect src_rc, dst_rc
    cdef c_SDL_Rect* p_src = NULL
    cdef c_SDL_Rect* p_dst = NULL
    if srcrect is not None:
        _fill_rect(&src_rc, srcrect)
        p_src = &src_rc
    if dstrect is not None:
        _fill_rect(&dst_rc, dstrect)
        p_dst = &dst_rc
    return c_SDL_SoftStretchLinear(src._ptr, p_src, dst._ptr, p_dst)

cpdef int SDL_UpperBlitScaled(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect):
    """Копирует с масштабированием."""
    _require_ptr(src)
    _require_ptr(dst)
    cdef c_SDL_Rect src_rc, dst_rc
    cdef c_SDL_Rect* p_src = NULL
    cdef c_SDL_Rect* p_dst = NULL
    if srcrect is not None:
        _fill_rect(&src_rc, srcrect)
        p_src = &src_rc
    if dstrect is not None:
        _fill_rect(&dst_rc, dstrect)
        p_dst = &dst_rc
    return c_SDL_UpperBlitScaled(src._ptr, p_src, dst._ptr, p_dst)

cpdef int SDL_LowerBlitScaled(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect):
    _require_ptr(src)
    _require_ptr(dst)
    cdef c_SDL_Rect src_rc, dst_rc
    cdef c_SDL_Rect* p_src = NULL
    cdef c_SDL_Rect* p_dst = NULL
    if srcrect is not None:
        _fill_rect(&src_rc, srcrect)
        p_src = &src_rc
    if dstrect is not None:
        _fill_rect(&dst_rc, dstrect)
        p_dst = &dst_rc
    return c_SDL_LowerBlitScaled(src._ptr, p_src, dst._ptr, p_dst)


#  YUV conversion mode
cpdef void SDL_SetYUVConversionMode(int mode):
    c_SDL_SetYUVConversionMode(mode)


cpdef int SDL_GetYUVConversionMode():
    return c_SDL_GetYUVConversionMode()


cpdef int SDL_GetYUVConversionModeForResolution(int width, int height):
    return c_SDL_GetYUVConversionModeForResolution(width, height)