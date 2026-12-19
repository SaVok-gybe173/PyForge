from .._sdl2.rect cimport SDL_Rect, c_SDL_Rect
from .._core.game3D.rect cimport Rect3D

cdef class Rect:
    cdef public int x
    cdef public int y
    cdef public int w
    cdef public int h

    cpdef Rect move(self, int x, int y)
    cpdef void move_ip(self, int x, int y)
    cpdef Rect inflate(self, int x, int y)
    cpdef void inflate_ip(self, int x, int y)
    cpdef Rect clamp(self, other)
    cpdef void clamp_ip(self, other)
    cpdef Rect clip(self, other)
    cpdef Rect fit(self, other)
    cpdef void normalize(self)
    cpdef bint colliderect(self, other)
    cpdef bint collidepoint(self, int x, int y)
    cpdef bint contains(self, other)
    cpdef int collidelist(self, other_list)
    cpdef object collidelistall(self, other_list)
    cpdef object collidedict(self, other_dict, int rects_values = *)
    cpdef object collidedictall(self, other_dict, int rects_values = *)
    cpdef Rect union(self, other)
    cpdef void union_ip(self, other)
    cpdef Rect unionall(self, other_seq)
    cpdef void unionall_ip(self, other_seq)
    cpdef Rect gap(self, other)

    # Мост в SDL2
    cdef c_SDL_Rect to_c_SDL_Rect(self)
    cpdef SDL_Rect to_SDL_Rect(self)