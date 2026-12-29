from .sdlcursor import SYSTEM_CURSOR_HAND, SYSTEM_CURSOR_ARROW, CreateSystemCursor, SetCursor
from ..easel.event import MouseMotionEvent
from ..pfmath.rect cimport Rect

cdef class Switch:

    def __cinit__(self):
        self.IsActiveSystemCursor = False

    def __init__(self, cursor_hand = SYSTEM_CURSOR_HAND, cursor_arrow = SYSTEM_CURSOR_ARROW):
        self.cursor_hand = <int> cursor_hand
        self.cursor_arrow =  <int> cursor_arrow

    cpdef void mousemotion(self, Rect rect, motion: MouseMotionEvent):
        if rect.collidepoint(motion.x, motion.y):
            # для смены курсора
            self.start()
        else:
            if self.IsActiveSystemCursor:
                self.stop()

    cpdef void start(self):
        """
        Сменяет тип мыши на self.cursor_hand.
        """
        self.IsActiveSystemCursor = True
        hand_cursor = CreateSystemCursor(self.cursor_hand)
        SetCursor(hand_cursor)

    cpdef void stop(self):
        """
        Сменяет тип мыши на self.cursor_arrow.
        """
        self.IsActiveSystemCursor = False
        hand_cursor = CreateSystemCursor(self.cursor_arrow)
        SetCursor(hand_cursor)