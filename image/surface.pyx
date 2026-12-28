# cython: language_level=3
# cython: boundscheck=False
# cython: wraparound=False
# cython: cdivision=True
# cython: initializedcheck=False
# cython: nonecheck=False

from libc.stdint cimport uint32_t, uint8_t, uintptr_t
import ctypes
from ctypes import c_int, byref

from .._sdl2.error cimport SDL_GetError
from .._sdl2 cimport pixels as sdl2_pixels, surface as sdl2_surface, rect as sdl2_rect
from ..cpu.backend cimport CPUbackend, CPU_BACKEND_SRCALPHA

from ..pfmath.rect cimport Rect
from ..base.logger import printInfo, printError


SRCALPHA      = 0x00010000
PREALLOC      = 0x00000001
RLEACCEL      = 0x00000002
BLEND_NONE    = 0x00000000
BLEND_ALPHA   = 0x00000001
BLEND_ADD     = 0x00000002
BLEND_MOD     = 0x00000004
BLEND_DEFAULT = BLEND_ALPHA
BLEND_MULT    = BLEND_MOD

cdef class Surface:
    def __init__(self, object sdl, bint owned=True, uint32_t flags=CPU_BACKEND_SRCALPHA|BACKEND_FULL):
        self.backend = CPUbackend(sdl, owned, flags&BACKEND_CLEAR)
        self.backend_type = flags&BACKEND_FULL
        if isinstance(self.backend, CPUbackend):
            self.backend_type = BACKEND_CPU

    # свойства
    @property
    def width(self):
        return self.backend.width

    @property
    def height(self):
        return self.backend.height

    def get_size(self):
        return self.backend.get_size()

    cpdef Surface copy(self):
        cdef object dup = self.backend.copy()
        return Surface(dup, owned=True)

    @property
    def has_alpha(self):
        return self.backend.has_alpha

    @property
    def pointer(self):
        return self.backend.pointer

    cdef inline void _check(self) except *:
        self.backend._check()

    cpdef void rebind(self, sdl_surface, bint owned=False):
        if isinstance(sdl_surface, Surface):
            self.backend.rebind((<Surface>sdl_surface).backend, owned)
        else:
            self.backend.rebind(sdl_surface, owned)

    # рисование
    cpdef void fill(self, color):
        self.backend.fill(color)

    cpdef void blit(self, Surface source, tuple dest_pos):
        if isinstance(source, Surface):
            self.backend.blit((<Surface>source).backend, dest_pos)
        else:
            self.backend.blit(source, dest_pos)

    cpdef void blit_scaled(self, Surface src, dst_rect):
        if isinstance(src, Surface):
            self.backend.blit_scaled((<Surface>src).backend, dst_rect)
        else:
            self.backend.blit_scaled(src, dst_rect)

    # colorkey / alpha
    cpdef void set_colorkey(self, color):
        self.backend.set_colorkey(color)

    cpdef void clear_colorkey(self):
        self.backend.clear_colorkey()

    cpdef void set_alpha(self, alpha):
        self.backend.set_alpha(alpha)

    # blend modes
    cpdef void set_blendmode(self, mode):
        self.backend.set_blendmode(mode)

    cpdef int get_blendmode(self):
        return self.backend.get_blendmode()

    # пиксельный доступ (быстрый путь, без ctypes-разыменований)
    cpdef tuple get_at(self, pos):
        return self.backend.get_at(pos)

    cpdef void set_at(self, pos, color):
        self.backend.set_at(pos, color)

    # clip
    cpdef void set_clip(self, clip):
        self.backend.set_clip(clip)

    cpdef object get_clip(self):
        return self.backend.get_clip()

    # жизненный цикл
    def free(self):
        self.backend.free()
        self.backend = None
        self.backend_type = 0

    def __dealloc__(self):
        self.backend = None
        self.backend_type = 0

    def __enter__(self):  return self
    def __exit__(self, *a):
        self.free()

    def __copy__(self):
        return self.copy()