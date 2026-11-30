# transform.pxd
from libc.stdint cimport uint32_t, uint8_t
from .surface cimport Surface

cdef inline uint32_t _map_color(Surface s, object color)
cdef inline void _put_px(Surface s, int x, int y, uint32_t color) noexcept
cdef inline uint32_t _get_px(Surface s, int x, int y) noexcept
cdef inline void _blend_px_over(Surface s, int x, int y, uint32_t color, uint8_t a) noexcept

cdef void _flip_h(Surface src, Surface dst) noexcept
cdef void _flip_v(Surface src, Surface dst) noexcept
cdef void _scale_nearest(Surface src, Surface dst, int dw, int dh) noexcept
cdef void _smoothscale(Surface src, Surface dst, int dw, int dh) noexcept
cdef void _rotate_nearest(Surface src, Surface dst, double angle_rad) noexcept
cdef void _rotozoom(Surface src, Surface dst, double angle_rad, double zoom, bint smooth) noexcept
cdef void _scale2x(Surface src, Surface dst) noexcept
cdef void _chop(Surface src, Surface dst, int cx, int cy, int cw, int ch) noexcept
cdef void _average_color(Surface src, uint8_t* r, uint8_t* g, uint8_t* b) noexcept
cdef void _threshold(Surface src, Surface dst, uint32_t search_color, int threshold) noexcept
cdef void _grayscale(Surface src, Surface dst) noexcept
cdef void _invert(Surface src, Surface dst) noexcept
cdef void _laplacian(Surface src, Surface dst) noexcept

# Публичные функции (вызываются из Python)
cpdef object flip(Surface surface, bint flip_x, bint flip_y)
cpdef object scale(Surface surface, size, object dest_surface=*)
cpdef object scale_by(Surface surface, factor, object dest_surface=*)
cpdef object rotate(Surface surface, double angle)
cpdef object rotozoom(Surface surface, double angle, double scale)
cpdef object scale2x(Surface surface, object dest_surface=*)
cpdef object chop(Surface surface, object rect)
cpdef object smoothscale(Surface surface, size, object dest_surface=*)
cpdef object average_surfaces(object surfaces, object dest_surface=*, bint palette_colors=*)
cpdef object average_color(Surface surface)
cpdef object threshold(Surface surface, object search_color, object set_color, int threshold)
cpdef object grayscale(Surface surface, object dest_surface=*)
cpdef object invert(Surface surface, object dest_surface=*)
cpdef object laplacian(Surface surface, object dest_surface=*)
cpdef object get_smoothscale_backend()
cpdef object set_smoothscale_backend(str backend)