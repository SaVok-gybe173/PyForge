from .surface cimport Surface
from ..pfmath.rect cimport Rect

cpdef Rect line(Surface surface, color, start_pos, end_pos, int width=*)
cpdef Rect lines(Surface surface, color, closed, points, int width=*)
cpdef Rect aaline(Surface surface, color, start_pos, end_pos, int width=*)
cpdef Rect aalines(Surface surface, color, closed, points)
cpdef Rect rect(Surface surface, object color, object _rect, int width=*,
         int border_radius=*,
         int border_top_left_radius=*,
         int border_top_right_radius=*,
         int border_bottom_left_radius=*,
         int border_bottom_right_radius=*)
cpdef Rect circle(Surface surface, color, center, radius, int width=*,
           bint draw_top_right=*, bint draw_top_left=*,
           bint draw_bottom_left=*, bint draw_bottom_right=*)
cpdef Rect aacircle(Surface surface, color, center, radius, int width=*,
             bint draw_top_right=*, bint draw_top_left=*,
             bint draw_bottom_left=*, bint draw_bottom_right=*)
cpdef Rect ellipse(Surface surface, color, rect, int width=*)
cpdef Rect arc(Surface surface, color, rect, start_angle, stop_angle, int width=*)
cpdef Rect polygon(Surface surface, color, points, int width=*)
cpdef Rect flood_fill(Surface surface, color, start_pos)