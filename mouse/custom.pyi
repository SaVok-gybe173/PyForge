from .sdlcursor import SYSTEM_CURSOR_HAND, SYSTEM_CURSOR_ARROW, CreateSystemCursor, SetCursor
from ..easel.event import MouseMotionEvent
from ..pfmath.rect import Rect

class Switch:
    cursor_hand: int
    cursor_arrow: int

    IsActiveSystemCursor: bool

    def __init__(self, cursor_hand: int = SYSTEM_CURSOR_HAND, cursor_arrow: int = SYSTEM_CURSOR_ARROW) -> None:
        """
        Автоматически сменяет вид курсока
        Когда пересекает -> cursor_arrow, обратно cursor_hand
        """

    def mousemotion(self, rect: Rect, motion: MouseMotionEvent) -> None:
        """
        Авто смена курсора когда мышка будет наведена на rect
        """

    def start(self) -> None:
        """
        Сменяет тип мыши на self.cursor_hand.
        """

    def stop(self):
        """
        Сменяет тип мыши на self.cursor_arrow.
        """