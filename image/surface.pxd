from libc.stdint cimport uint32_t, uint8_t
from .._sdl2.surface cimport SDL_Surface
from ..cpu.backend cimport CPUbackend, CPU_BACKEND_SRCALPHA

cpdef enum:
    BACKEND_CLEAR = 0xFF0FFFFF
    BACKEND_FULL  = 0x00F00000
    BACKEND_CPU   = 0x00100000
    BACKEND_GL    = 0x00200000
    BACKEND_VK    = 0x00400000
    BACKEND_METAL = 0x00800000

cdef class Surface:
    cdef public object backend
    cdef public uint32_t backend_type

    cpdef Surface copy(self)
    cdef void _check(self) except *
    cpdef void rebind(self, sdl_surface, bint owned=*)
    cpdef void fill(self, color)
    cpdef void blit(self, Surface source, tuple dest_pos)
    cpdef void blit_scaled(self, Surface src, dst_rect)
    cpdef void set_colorkey(self, color)
    cpdef void clear_colorkey(self)
    cpdef void set_alpha(self, alpha)
    cpdef void set_blendmode(self, mode)
    cpdef int  get_blendmode(self)
    cpdef tuple get_at(self, pos)
    cpdef void set_at(self, pos, color)
    cpdef void set_clip(self, clip)
    cpdef object get_clip(self)