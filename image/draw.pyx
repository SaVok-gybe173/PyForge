from ..cpu.draw cimport (
    line as cpu_line,
    lines as cpu_lines,
    aaline as cpu_aaline,
    aalines as cpu_aalines,
    rect as cpu_rect,
    circle as cpu_circle,
    aacircle as cpu_aacircle,
    ellipse as cpu_ellipse,
    arc as cpu_arc,
    polygon as cpu_polygon,
    flood_fill as cpu_flood_fill

)
from .surface cimport Surface, BACKEND_CPU

cpdef Rect line(Surface surface, color, start_pos, end_pos, int width=1):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_line(surface.backend, color, start_pos, end_pos, width)
    raise
cpdef Rect lines(Surface surface, color, closed, points, int width=1):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_lines(surface.backend, color, closed, points, width)
    raise
cpdef Rect aaline(Surface surface, color, start_pos, end_pos, int width=1):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_aaline(surface.backend, color, start_pos, end_pos, width)
    raise
cpdef Rect aalines(Surface surface, color, closed, points):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_aalines(surface.backend, color, closed, points)
    raise
cpdef Rect rect(Surface surface, object color, object _rect, int width=0,
         int border_radius=-1,
         int border_top_left_radius=-1,
         int border_top_right_radius=-1,
         int border_bottom_left_radius=-1,
         int border_bottom_right_radius=-1):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_rect(surface.backend, color, _rect, width, border_radius, border_top_left_radius, border_top_right_radius, border_bottom_left_radius, border_bottom_right_radius)
    raise
cpdef Rect circle(Surface surface, color, center, radius, int width=0,
           bint draw_top_right=False, bint draw_top_left=False,
           bint draw_bottom_left=False, bint draw_bottom_right=False):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_circle(surface.backend, color, center, radius, width, draw_top_right, draw_top_left, draw_bottom_left, draw_bottom_right)
    raise
cpdef Rect aacircle(Surface surface, color, center, radius, int width=0,
             bint draw_top_right=False, bint draw_top_left=False,
             bint draw_bottom_left=False, bint draw_bottom_right=False):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_aacircle(surface.backend, color, center, radius, width, draw_top_right, draw_top_left, draw_bottom_left, draw_bottom_right)
    raise
cpdef Rect ellipse(Surface surface, color, rect, int width=0):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_ellipse(surface.backend, color, rect, width)
    raise
cpdef Rect arc(Surface surface, color, rect, start_angle, stop_angle, int width=1):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_arc(surface.backend, color, rect, start_angle, stop_angle, width)
    raise
cpdef Rect polygon(Surface surface, color, points, int width=0):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_polygon(surface.backend, color, points, width)
    raise
cpdef Rect flood_fill(Surface surface, color, start_pos):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return cpu_flood_fill(surface.backend, color, start_pos)
    raise