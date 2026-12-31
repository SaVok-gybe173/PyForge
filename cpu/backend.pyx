c# cython: language_level=3
# cython: boundscheck=False
# cython: wraparound=False
# cython: cdivision=True
# cython: initializedcheck=False
# cython: nonecheck=False

from libc.stdint cimport uint32_t, uint8_t, uintptr_t

from .._sdl2 cimport surface as sdl2_surface
from .._sdl2 cimport pixels as sdl2_pixels
from .._sdl2 cimport rect as sdl2_rect
from .._sdl2.error cimport SDL_GetError

from ..pfmath.rect cimport Rect


cdef class CPUbackend:
    def __init__(self, object sdl, object owned=True, uint32_t flags=CPU_BACKEND_SRCALPHA):
        cdef uint32_t fmt_enum
        cdef uint32_t creation_flags
        cdef int w, h

        if sdl is None:
            raise ValueError("CPUbackend не может быть None")

        if isinstance(sdl, (tuple, list)):
            w = <int>sdl[0]; h = <int>sdl[1]
            creation_flags = flags & ~CPU_BACKEND_SRCALPHA
            fmt_enum = (sdl2_pixels.SDL_PIXELFORMAT_RGBA32
                        if (flags & CPU_BACKEND_SRCALPHA)
                        else sdl2_pixels.SDL_PIXELFORMAT_RGB888)
            self._surface = sdl2_surface.SDL_CreateRGBSurfaceWithFormat(
                creation_flags, w, h, 32, fmt_enum)
            self._owned = True
        elif isinstance(sdl, CPUbackend):
            self._surface = (<CPUbackend>sdl)._surface
            self._owned = (<CPUbackend>sdl)._owned
            (<CPUbackend>sdl)._owned = False
        elif isinstance(sdl, sdl2_surface.SDL_Surface):
            self._surface = <sdl2_surface.SDL_Surface>sdl
            self._owned = bool(owned)
        else:
            raise TypeError(f"CPUbackend не поддерживает {type(sdl).__name__}")

        if self._surface is None:
            raise RuntimeError(f"Не удалось создать поверхность: {SDL_GetError()}")

        self._ptr = self._surface._ptr
        if self._ptr == NULL:
            raise RuntimeError("SDL_Surface._ptr is NULL")

        self._freed = False
        self._cache_fields()

    #  Кэширование полей (один раз при создании / rebind)
    cdef void _cache_fields(self):
        cdef sdl2_surface.c_SDL_Surface* p = self._ptr
        cdef sdl2_pixels.c_SDL_PixelFormat* f = p.format
        self._w = p.w
        self._h = p.h
        self._pitch_u32 = p.pitch // 4
        self._fmt = f
        self._px = <uint32_t*>p.pixels if p.pixels != NULL else NULL
        self._Rmask = f.Rmask; self._Rshift = f.Rshift
        self._Gmask = f.Gmask; self._Gshift = f.Gshift
        self._Bmask = f.Bmask; self._Bshift = f.Bshift
        self._Amask = f.Amask; self._Ashift = f.Ashift

    #  Свойства
    @property
    def width(self):
        return self._w if not self._freed else 0

    @property
    def height(self):
        return self._h if not self._freed else 0

    def get_size(self):
        return (self.width, self.height)

    @property
    def has_alpha(self):
        if self._freed:
            return False
        if self._Amask:
            return True
        return bool(self._ptr.flags & CPU_BACKEND_SRCALPHA)

    @property
    def pointer(self):
        cdef uintptr_t addr = <uintptr_t>self._ptr
        return <object>addr

    cdef inline void _check(self) except *:
        if self._freed or self._ptr == NULL:
            raise RuntimeError("Surface освобождена")

    #  copy / rebind
    cpdef CPUbackend copy(self):
        self._check()
        cdef sdl2_surface.SDL_Surface dup = sdl2_surface.SDL_DuplicateSurface(self._surface)
        if dup is None:
            raise RuntimeError("Не удалось скопировать поверхность: " + SDL_GetError())
        return CPUbackend(dup, owned=True)

    cpdef void rebind(self, sdl_surface, bint owned=False):
        self._surface = <sdl2_surface.SDL_Surface>sdl_surface
        self._owned = owned
        self._freed = False
        self._ptr = self._surface._ptr
        self._cache_fields()

    #  Рисование
    cpdef void fill(self, color):
        self._check()
        cdef uint32_t c
        if isinstance(color, (tuple, list)):
            if len(color) >= 4:
                c = sdl2_pixels.c_SDL_MapRGBA(self._fmt,
                    <uint8_t>int(color[0]), <uint8_t>int(color[1]),
                    <uint8_t>int(color[2]), <uint8_t>int(color[3]))
            else:
                c = sdl2_pixels.c_SDL_MapRGB(self._fmt,
                    <uint8_t>int(color[0]), <uint8_t>int(color[1]),
                    <uint8_t>int(color[2]))
        else:
            c = <uint32_t>int(color)
        sdl2_surface.c_SDL_FillRect(self._ptr, NULL, c)

    cpdef void blit(self, CPUbackend source, tuple dest_pos):
        self._check()
        source._check()
        cdef sdl2_rect.c_SDL_Rect dst
        dst.x = <int>dest_pos[0]
        dst.y = <int>dest_pos[1]
        dst.w = 0
        dst.h = 0
        sdl2_surface.c_SDL_UpperBlit(source._ptr, NULL, self._ptr, &dst)

    cpdef void blit_scaled(self, CPUbackend src, object dst_rect):
        self._check()
        src._check()
        cdef sdl2_rect.c_SDL_Rect dst
        sdl2_rect._fill_rect(&dst, dst_rect)
        sdl2_surface.c_SDL_UpperBlitScaled(src._ptr, NULL, self._ptr, &dst)

    #  colorkey / alpha / blendmode
    cpdef void set_colorkey(self, color):
        self._check()
        cdef uint32_t key
        if isinstance(color, (tuple, list)):
            if len(color) >= 4:
                key = sdl2_pixels.c_SDL_MapRGBA(self._fmt,
                    <uint8_t>int(color[0]), <uint8_t>int(color[1]),
                    <uint8_t>int(color[2]), <uint8_t>int(color[3]))
            else:
                key = sdl2_pixels.c_SDL_MapRGB(self._fmt,
                    <uint8_t>int(color[0]), <uint8_t>int(color[1]),
                    <uint8_t>int(color[2]))
        else:
            key = <uint32_t>int(color)
        sdl2_surface.c_SDL_SetColorKey(self._ptr, 1, key)

    cpdef void clear_colorkey(self):
        self._check()
        sdl2_surface.c_SDL_SetColorKey(self._ptr, 0, 0)

    cpdef void set_alpha(self, alpha):
        self._check()
        sdl2_surface.c_SDL_SetSurfaceAlphaMod(self._ptr, <uint8_t>int(alpha))

    cpdef void set_blendmode(self, mode):
        self._check()
        sdl2_surface.c_SDL_SetSurfaceBlendMode(self._ptr, <int>mode)

    cpdef int get_blendmode(self):
        self._check()
        cdef int m = 0
        sdl2_surface.c_SDL_GetSurfaceBlendMode(self._ptr, &m)
        return m

    #  Пиксельный доступ -- всё в C, никаких Python-масок
    cpdef tuple get_at(self, pos):
        self._check()
        cdef int x = <int>pos[0]
        cdef int y = <int>pos[1]
        if x < 0 or x >= self._w or y < 0 or y >= self._h:
            raise IndexError("pixel index out of range")
        cdef uint32_t v = self._px[y * self._pitch_u32 + x]
        cdef uint8_t r = <uint8_t>((v & self._Rmask) >> self._Rshift)
        cdef uint8_t g = <uint8_t>((v & self._Gmask) >> self._Gshift)
        cdef uint8_t b = <uint8_t>((v & self._Bmask) >> self._Bshift)
        cdef uint8_t a = <uint8_t>((v & self._Amask) >> self._Ashift) if self._Amask else 255
        return (r, g, b, a)

    cpdef void set_at(self, pos, color):
        self._check()
        cdef int x = <int>pos[0]
        cdef int y = <int>pos[1]
        if x < 0 or x >= self._w or y < 0 or y >= self._h:
            raise IndexError("pixel index out of range")
        cdef uint32_t v = 0
        if isinstance(color, (tuple, list)):
            v  = (<uint32_t>int(color[0]) << self._Rshift) & self._Rmask
            v |= (<uint32_t>int(color[1]) << self._Gshift) & self._Gmask
            v |= (<uint32_t>int(color[2]) << self._Bshift) & self._Bmask
            if self._Amask:
                if len(color) >= 4:
                    v |= (<uint32_t>int(color[3]) << self._Ashift) & self._Amask
                else:
                    v |= (<uint32_t>0xFF << self._Ashift) & self._Amask
        else:
            v = <uint32_t>int(color)
        self._px[y * self._pitch_u32 + x] = v

    #  Clip
    cpdef void set_clip(self, clip):
        self._check()
        cdef sdl2_rect.c_SDL_Rect r
        if clip is None:
            sdl2_surface.c_SDL_SetClipRect(self._ptr, NULL)
            return
        if isinstance(clip, Rect):
            r.x = clip.x; r.y = clip.y; r.w = clip.w; r.h = clip.h
        elif isinstance(clip, (tuple, list)):
            if len(clip) == 4:
                r.x = <int>clip[0]; r.y = <int>clip[1]
                r.w = <int>clip[2]; r.h = <int>clip[3]
            elif len(clip) == 2:
                pos, size = clip
                r.x = <int>pos[0]; r.y = <int>pos[1]
                r.w = <int>size[0]; r.h = <int>size[1]
            else:
                raise ValueError("clip: Rect | (x,y,w,h) | ((x,y),(w,h)) | None")
        else:
            raise TypeError("clip: Rect, tuple, list или None")
        sdl2_surface.c_SDL_SetClipRect(self._ptr, &r)

    cpdef object get_clip(self):
        self._check()
        cdef sdl2_rect.c_SDL_Rect r
        sdl2_surface.c_SDL_GetClipRect(self._ptr, &r)
        cdef Rect out = Rect.__new__(Rect)
        out.x = r.x; out.y = r.y; out.w = r.w; out.h = r.h
        return out

    # Жизненный цикл
    def free(self):
        if self._owned and not self._freed and self._surface is not None:
            sdl2_surface.SDL_FreeSurface(self._surface)
        self._surface = None
        self._ptr = NULL
        self._fmt = NULL
        self._px = NULL
        self._freed = True

    def __dealloc__(self):
        # self._surface - Python обёртка; при её уничтожении __dealloc__
        # вызовет SDL_FreeSurface, если _owns_ptr=True. Двойного освобождения
        # не будет: после free() ставим _surface = None.
        if self._owned and not self._freed and self._surface is not None:
            sdl2_surface.SDL_FreeSurface(self._surface)
            self._surface = None

    def __enter__(self):
        return self

    def __exit__(self, *a):
        self.free()

    def __copy__(self):
        return self.copy()