from .surface import Surface
from ..pfmath.rect import Rect

def line(surface: Surface, color: tuple[int, int, int], start_pos: tuple[int, int], end_pos: tuple[int, int], width: int=1) -> Rect:
    """
    
    """

def lines(surface: Surface, color, closed, points, width=1):
    """
    
    """

def aaline(surface, color, start_pos, end_pos, width=1) -> Rect: ...

def aalines(surface, color, closed, points) -> Rect: ...

def rect(surface, color, rect, width=0,
         border_radius=-1,
         border_top_left_radius=-1,
         border_top_right_radius=-1,
         border_bottom_left_radius=-1,
         border_bottom_right_radius=-1) -> Rect: ...