from libc.stdint cimport uint32_t, uint8_t


cpdef enum:
    CPU_BACKEND_SRCALPHA      = 0x00010000
    CPU_BACKEND_PREALLOC      = 0x00000001
    CPU_BACKEND_RLEACCEL      = 0x00000002
    CPU_BACKEND_BLEND_NONE    = 0x00000000
    CPU_BACKEND_BLEND_ALPHA   = 0x00000001
    CPU_BACKEND_BLEND_ADD     = 0x00000002
    CPU_BACKEND_BLEND_MOD     = 0x00000004
    CPU_BACKEND_BLEND_DEFAULT = CPU_BACKEND_BLEND_ALPHA
    CPU_BACKEND_BLEND_MULT    = CPU_BACKEND_BLEND_MOD

# cython: language_level=3

from libc.stdint cimport uint32_t, uint8_t

from .._sdl2 cimport surface as sdl2_surface
from .._sdl2 cimport pixels as sdl2_pixels
from .._sdl2 cimport rect as sdl2_rect


cdef class CPUbackend:
    cdef public sdl2_surface.SDL_Surface _surface

    cdef sdl2_surface.c_SDL_Surface* _ptr
    cdef sdl2_pixels.c_SDL_PixelFormat* _fmt
    cdef uint32_t* _px
    cdef int _w, _h
    cdef int _pitch_u32

    cdef uint32_t _Rmask, _Gmask, _Bmask, _Amask
    cdef uint8_t  _Rshift, _Gshift, _Bshift, _Ashift

    cdef bint _owned
    cdef bint _freed

    cdef void _cache_fields(self)
    cdef inline void _check(self) except *

    cpdef CPUbackend copy(self)
    cpdef void rebind(self, sdl_surface, bint owned=*)
    cpdef void fill(self, color)
    cpdef void blit(self, CPUbackend source, tuple dest_pos)
    cpdef void blit_scaled(self, CPUbackend src, object dst_rect)
    cpdef void set_colorkey(self, color)
    cpdef void clear_colorkey(self)
    cpdef void set_alpha(self, alpha)
    cpdef void set_blendmode(self, mode)
    cpdef int  get_blendmode(self)
    cpdef tuple get_at(self, pos)
    cpdef void set_at(self, pos, color)
    cpdef void set_clip(self, clip)
    cpdef object get_clip(self)