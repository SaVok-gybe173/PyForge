from libc.stdint cimport uint64_t, uint32_t, uint8_t
from ..cpu.backend cimport CPUbackend

cdef inline uint32_t _map_color(CPUbackend s, object color)
cdef inline uint32_t _get_px(CPUbackend s, int x, int y) noexcept
cdef void _threshold(CPUbackend src, CPUbackend dst,
                     uint32_t search_color, uint32_t set_color,
                     int threshold) noexcept

cdef void _flip_hv(CPUbackend src, CPUbackend dst, bint fx, bint fy) noexcept
cdef void _scale_nearest(CPUbackend src, CPUbackend dst, int dw, int dh) noexcept
cdef void _smoothscale(CPUbackend src, CPUbackend dst, int dw, int dh) noexcept
cdef void _rotate_nearest(CPUbackend src, CPUbackend dst, double angle_rad) noexcept
cdef void _rotozoom(CPUbackend src, CPUbackend dst, double angle_rad, double zoom, bint smooth) noexcept
cdef void _scale2x(CPUbackend src, CPUbackend dst) noexcept
cdef void _chop(CPUbackend src, CPUbackend dst, int cx, int cy, int cw, int ch) noexcept
cdef void _average_color(CPUbackend src, uint8_t* r, uint8_t* g, uint8_t* b) noexcept
cdef void _grayscale(CPUbackend src, CPUbackend dst) noexcept
cdef void _invert(CPUbackend src, CPUbackend dst) noexcept
cdef void _laplacian(CPUbackend src, CPUbackend dst) noexcept

# Публичные функции (вызываются из Python)
cpdef object flip(CPUbackend surface, bint flip_x, bint flip_y)
cpdef object scale(CPUbackend surface, size, object dest_surface=*)
cpdef object scale_by(CPUbackend surface, factor, object dest_surface=*)
cpdef object rotate(CPUbackend surface, double angle)
cpdef object rotozoom(CPUbackend surface, double angle, double scale)
cpdef object scale2x(CPUbackend surface, object dest_surface=*)
cpdef object chop(CPUbackend surface, object rect)
cpdef object smoothscale(CPUbackend surface, size, object dest_surface=*)
cpdef object average_surfaces(object surfaces, object dest_surface=*, bint palette_colors=*)
cpdef object average_color(CPUbackend surface)
cpdef object threshold(CPUbackend surface, object search_color, object set_color, int threshold)
cpdef object grayscale(CPUbackend surface, object dest_surface=*)
cpdef object invert(CPUbackend surface, object dest_surface=*)
cpdef object laplacian(CPUbackend surface, object dest_surface=*)
cpdef object get_smoothscale_backend()
cpdef object set_smoothscale_backend(str backend)