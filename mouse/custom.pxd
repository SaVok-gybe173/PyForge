from ..easel.event import MouseMotionEvent
from ..pfmath.rect cimport Rect

cdef class Switch:
    cdef public int cursor_hand     # как выглядит мыш при наведение
    cdef public int cursor_arrow    # как выглядит мыш когда убираем мыш с кнопки

    cdef public bint IsActiveSystemCursor

    cpdef void mousemotion(self, Rect rect, motion: MouseMotionEvent)

    cpdef void start(self)
    cpdef void stop(self)