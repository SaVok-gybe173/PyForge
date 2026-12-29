from libc.stdint cimport uint32_t, uint8_t
from ..cpu.backend cimport CPUbackend
from ..pfmath.rect cimport Rect

cdef void _get_color(CPUbackend s, object color,
                             uint32_t* out_v, uint8_t* out_a,
                             bint* out_blend) except *

cdef void _put_px(CPUbackend s, int x, int y, uint32_t color) noexcept

cdef void _blend_px_over(CPUbackend s, int x, int y,
                                uint32_t color, uint8_t a) noexcept

cdef void _put_px_smart(CPUbackend s, int x, int y,
                                uint32_t color, uint8_t alpha,
                                bint use_blend) noexcept

cdef void _put_px_aa(CPUbackend s, int x, int y,
                             uint32_t color, uint8_t base_alpha, uint8_t coverage,
                             _BB* bb) noexcept


cdef struct _BB:
    int minx, miny, maxx, maxy

cdef void _bb_init(_BB* b) noexcept

cdef void _bb_upd(_BB* b, int x, int y) noexcept

cdef Rect _bb_to_rect(_BB* b, int fx, int fy)


cdef void _fill_rect(CPUbackend s, int x, int y, int w, int h,
                            uint32_t color, _BB* bb) noexcept

cdef void _fill_rect_blend(CPUbackend s, int x, int y, int w, int h,
                                   uint32_t color, uint8_t alpha,
                                   _BB* bb) noexcept

cdef void _fill_rect_smart(CPUbackend s, int x, int y, int w, int h,
                                   uint32_t color, uint8_t alpha,
                                   bint use_blend, _BB* bb) noexcept


cdef void _draw_line_1px_full(CPUbackend s, int x0, int y0, int x1, int y1,
                               uint32_t color, uint8_t alpha,
                               bint use_blend, _BB* bb) noexcept

cdef void _draw_thick_line_full(CPUbackend s, int x0, int y0, int x1, int y1,
                                 int width, uint32_t color, uint8_t alpha,
                                 bint use_blend, _BB* bb) noexcept

cdef void _wu_line(CPUbackend s, uint32_t color, uint8_t alpha,
                   double x0, double y0, double x1, double y1,
                   _BB* bb) noexcept


cdef bint _quadrant_allowed(int dx, int dy,
                                    bint tl, bint tr, bint bl, bint br) noexcept

cdef void _circle_outline_quadrants(CPUbackend s, int cx, int cy, int r, int width,
                                     uint32_t color, uint8_t alpha, bint use_blend,
                                     bint tl, bint tr, bint bl, bint br,
                                     _BB* bb) noexcept

cdef void _fill_circle_quadrants(CPUbackend s, int cx, int cy, int r,
                                  uint32_t color, uint8_t alpha, bint use_blend,
                                  bint tl, bint tr, bint bl, bint br,
                                  _BB* bb) noexcept

cdef void _aa_circle_ring(CPUbackend s, int cx, int cy, double r,
                           uint32_t color, uint8_t alpha,
                           bint tl, bint tr, bint bl, bint br,
                           _BB* bb) noexcept

cdef void _draw_circle_arc(CPUbackend s, int cx, int cy, int r,
                           double a0, double a1, int width,
                           uint32_t color, uint8_t alpha, bint use_blend,
                           _BB* bb) noexcept


cpdef Rect line(CPUbackend surface, color, start_pos, end_pos, int width=*)
cpdef Rect lines(CPUbackend surface, color, closed, points, int width=*)
cpdef Rect aaline(CPUbackend surface, color, start_pos, end_pos, int width=*)
cpdef Rect aalines(CPUbackend surface, color, closed, points)
cpdef Rect rect(CPUbackend surface, color, rect, int width=*,
         int border_radius=*,
         int border_top_left_radius=*,
         int border_top_right_radius=*,
         int border_bottom_left_radius=*,
         int border_bottom_right_radius=*)
cpdef Rect circle(CPUbackend surface, color, center, radius, int width=*,
           bint draw_top_right=*, bint draw_top_left=*,
           bint draw_bottom_left=*, bint draw_bottom_right=*)
cpdef Rect aacircle(CPUbackend surface, color, center, radius, int width=*,
             bint draw_top_right=*, bint draw_top_left=*,
             bint draw_bottom_left=*, bint draw_bottom_right=*)
cpdef Rect ellipse(CPUbackend surface, color, rect, int width=*)
cpdef Rect arc(CPUbackend surface, color, rect, start_angle, stop_angle, int width=*)
cpdef Rect polygon(CPUbackend surface, color, points, int width=*)
cpdef Rect flood_fill(CPUbackend surface, color, start_pos)