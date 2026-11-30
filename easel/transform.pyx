# cython: language_level=3
# cython: boundscheck=False
# cython: wraparound=False
# cython: cdivision=True
# cython: initializedcheck=False
# cython: nonecheck=False
# cython: cdivision=True
# cython: c_string_type=unicode
# cython: c_string_encoding=utf-8

from libc.stdint cimport uint32_t, uint8_t, uintptr_t, uint64_t
from libc.math cimport sqrt, sin, cos, floor, fabs, M_PI
from libc.stdlib cimport malloc, free, realloc
from libc.string cimport memcpy

from .surface cimport Surface
from ..pfmath.rect cimport Rect

import sdl2
import sdl2.surface as sdl2_surface
import sdl2.pixels as sdl2_pixels
import sdl2.rect as sdl2_rect

#  Базовые inline-примитивы

cdef inline uint32_t _map_color(Surface s, object color):
    cdef uint32_t v = 0
    if isinstance(color, (tuple, list)):
        v  = (<uint32_t>int(color[0]) << s._Rshift) & s._Rmask
        v |= (<uint32_t>int(color[1]) << s._Gshift) & s._Gmask
        v |= (<uint32_t>int(color[2]) << s._Bshift) & s._Bmask
        if s._Amask:
            if len(color) >= 4:
                v |= (<uint32_t>int(color[3]) << s._Ashift) & s._Amask
            else:
                v |= (<uint32_t>0xFF << s._Ashift) & s._Amask
    else:
        v = <uint32_t>int(color)
    return v


cdef inline void _put_px(Surface s, int x, int y, uint32_t color) noexcept:
    if 0 <= x < s._w and 0 <= y < s._h:
        s._px[y * s._pitch_u32 + x] = color


cdef inline uint32_t _get_px(Surface s, int x, int y) noexcept:
    return s._px[y * s._pitch_u32 + x]


cdef inline void _blend_px_over(Surface s, int x, int y,
                                uint32_t color, uint8_t a) noexcept:
    """Альфа-смешивание source-over (для smoothscale/rotozoom)."""
    if a == 0 or not (0 <= x < s._w and 0 <= y < s._h):
        return
    cdef uint32_t* p = s._px + y * s._pitch_u32 + x
    cdef uint32_t dst = p[0]
    cdef uint32_t sr = (color & s._Rmask) >> s._Rshift
    cdef uint32_t sg = (color & s._Gmask) >> s._Gshift
    cdef uint32_t sb = (color & s._Bmask) >> s._Bshift
    cdef uint32_t dr = (dst & s._Rmask) >> s._Rshift
    cdef uint32_t dg = (dst & s._Gmask) >> s._Gshift
    cdef uint32_t db = (dst & s._Bmask) >> s._Bshift
    cdef uint32_t da = 255
    if s._Amask:
        da = (dst & s._Amask) >> s._Ashift
    cdef uint32_t ia = 255 - a
    cdef uint32_t out_a_num = a * 255 + da * ia
    if out_a_num == 0:
        p[0] = 0
        return
    cdef uint32_t out_a = out_a_num // 255
    cdef uint32_t out_r = (sr * a * 255 + dr * da * ia) // out_a_num
    cdef uint32_t out_g = (sg * a * 255 + dg * da * ia) // out_a_num
    cdef uint32_t out_b = (sb * a * 255 + db * da * ia) // out_a_num
    p[0] = ((out_r << s._Rshift) & s._Rmask) | \
           ((out_g << s._Gshift) & s._Gmask) | \
           ((out_b << s._Bshift) & s._Bmask) | \
           ((out_a << s._Ashift) & s._Amask)


cdef inline uint32_t _bilinear(Surface src, double fx, double fy) noexcept:
    """Билинейная интерполяция по исходной поверхности."""
    cdef int x0 = <int>floor(fx)
    cdef int y0 = <int>floor(fy)
    cdef int x1 = x0 + 1
    cdef int y1 = y0 + 1
    if x0 < 0: x0 = 0
    if y0 < 0: y0 = 0
    if x1 >= src._w: x1 = src._w - 1
    if y1 >= src._h: y1 = src._h - 1
    cdef double dx = fx - x0
    cdef double dy = fy - y0
    cdef uint32_t p00 = _get_px(src, x0, y0)
    cdef uint32_t p10 = _get_px(src, x1, y0)
    cdef uint32_t p01 = _get_px(src, x0, y1)
    cdef uint32_t p11 = _get_px(src, x1, y1)

    cdef uint32_t r00 = (p00 & src._Rmask) >> src._Rshift
    cdef uint32_t g00 = (p00 & src._Gmask) >> src._Gshift
    cdef uint32_t b00 = (p00 & src._Bmask) >> src._Bshift
    cdef uint32_t a00 = 255
    if src._Amask: a00 = (p00 & src._Amask) >> src._Ashift

    cdef uint32_t r10 = (p10 & src._Rmask) >> src._Rshift
    cdef uint32_t g10 = (p10 & src._Gmask) >> src._Gshift
    cdef uint32_t b10 = (p10 & src._Bmask) >> src._Bshift
    cdef uint32_t a10 = 255
    if src._Amask: a10 = (p10 & src._Amask) >> src._Ashift

    cdef uint32_t r01 = (p01 & src._Rmask) >> src._Rshift
    cdef uint32_t g01 = (p01 & src._Gmask) >> src._Gshift
    cdef uint32_t b01 = (p01 & src._Bmask) >> src._Bshift
    cdef uint32_t a01 = 255
    if src._Amask: a01 = (p01 & src._Amask) >> src._Ashift

    cdef uint32_t r11 = (p11 & src._Rmask) >> src._Rshift
    cdef uint32_t g11 = (p11 & src._Gmask) >> src._Gshift
    cdef uint32_t b11 = (p11 & src._Bmask) >> src._Bshift
    cdef uint32_t a11 = 255
    if src._Amask: a11 = (p11 & src._Amask) >> src._Ashift

    cdef double w00 = (1 - dx) * (1 - dy)
    cdef double w10 = dx * (1 - dy)
    cdef double w01 = (1 - dx) * dy
    cdef double w11 = dx * dy

    cdef uint32_t r = <uint32_t>(r00 * w00 + r10 * w10 + r01 * w01 + r11 * w11)
    cdef uint32_t g = <uint32_t>(g00 * w00 + g10 * w10 + g01 * w01 + g11 * w11)
    cdef uint32_t b = <uint32_t>(b00 * w00 + b10 * w10 + b01 * w01 + b11 * w11)
    cdef uint32_t a = <uint32_t>(a00 * w00 + a10 * w10 + a01 * w01 + a11 * w11)

    return ((r << src._Rshift) & src._Rmask) | \
           ((g << src._Gshift) & src._Gmask) | \
           ((b << src._Bshift) & src._Bmask) | \
           ((a << src._Ashift) & src._Amask)


#  Внутренние реализации

cdef void _flip_h(Surface src, Surface dst) noexcept:
    cdef int x, y, src_x
    cdef uint32_t* srow
    cdef uint32_t* drow
    for y in range(src._h):
        srow = src._px + y * src._pitch_u32
        drow = dst._px + y * dst._pitch_u32
        for x in range(src._w):
            src_x = src._w - 1 - x
            drow[x] = srow[src_x]


cdef void _flip_v(Surface src, Surface dst) noexcept:
    cdef int x, y, src_y
    cdef uint32_t* srow
    cdef uint32_t* drow
    for y in range(src._h):
        src_y = src._h - 1 - y
        srow = src._px + src_y * src._pitch_u32
        drow = dst._px + y * dst._pitch_u32
        for x in range(src._w):
            drow[x] = srow[x]


cdef void _scale_nearest(Surface src, Surface dst, int dw, int dh) noexcept:
    """Быстрое масштабирование методом ближайшего соседа."""
    cdef int x, y
    cdef double sx = <double>src._w / dw
    cdef double sy = <double>src._h / dh
    cdef double fx, fy
    cdef uint32_t* drow
    cdef uint32_t* srow
    for y in range(dh):
        fy = y * sy
        srow = src._px + (<int>fy) * src._pitch_u32
        drow = dst._px + y * dst._pitch_u32
        for x in range(dw):
            fx = x * sx
            drow[x] = srow[<int>fx]


cdef void _smoothscale(Surface src, Surface dst, int dw, int dh) noexcept:
    """Билинейная интерполяция (упрощённый smoothscale)."""
    cdef int x, y
    cdef double sx = <double>src._w / dw
    cdef double sy = <double>src._h / dh
    cdef double fx, fy
    cdef uint32_t* drow
    cdef uint32_t color
    for y in range(dh):
        fy = y * sy
        drow = dst._px + y * dst._pitch_u32
        for x in range(dw):
            fx = x * sx
            color = _bilinear(src, fx, fy)
            drow[x] = color


cdef void _rotate_nearest(Surface src, Surface dst, double angle_rad) noexcept:
    """Поворот без сглаживания (ближайший сосед)."""
    cdef int cx = src._w >> 1
    cdef int cy = src._h >> 1
    cdef int dcx = dst._w >> 1
    cdef int dcy = dst._h >> 1
    cdef double ca = cos(angle_rad)
    cdef double sa = sin(angle_rad)
    cdef int x, y
    cdef double rx, ry
    cdef int sx, sy
    cdef uint32_t* drow
    for y in range(dst._h):
        drow = dst._px + y * dst._pitch_u32
        for x in range(dst._w):
            rx = (x - dcx) * ca + (y - dcy) * sa + cx
            ry = -(x - dcx) * sa + (y - dcy) * ca + cy
            sx = <int>rx
            sy = <int>ry
            if 0 <= sx < src._w and 0 <= sy < src._h:
                drow[x] = _get_px(src, sx, sy)
            else:
                drow[x] = 0


cdef void _rotozoom(Surface src, Surface dst, double angle_rad,
                    double zoom, bint smooth) noexcept:
    """Комбинированный поворот + масштаб с опциональной билинейной фильтрацией."""
    cdef int cx = src._w >> 1
    cdef int cy = src._h >> 1
    cdef int dcx = dst._w >> 1
    cdef int dcy = dst._h >> 1
    cdef double ca = cos(angle_rad) / zoom
    cdef double sa = sin(angle_rad) / zoom
    cdef int x, y
    cdef double rx, ry
    cdef int sx, sy
    cdef uint32_t* drow
    cdef uint32_t color
    for y in range(dst._h):
        drow = dst._px + y * dst._pitch_u32
        for x in range(dst._w):
            rx = (x - dcx) * ca + (y - dcy) * sa + cx
            ry = -(x - dcx) * sa + (y - dcy) * ca + cy
            if smooth:
                if -1.0 <= rx < src._w and -1.0 <= ry < src._h:
                    color = _bilinear(src, rx, ry)
                else:
                    color = 0
            else:
                sx = <int>rx
                sy = <int>ry
                if 0 <= sx < src._w and 0 <= sy < src._h:
                    color = _get_px(src, sx, sy)
                else:
                    color = 0
            drow[x] = color


cdef void _scale2x(Surface src, Surface dst) noexcept:
    """Алгоритм Scale2X (AdvanceMAME)."""
    cdef int w = src._w
    cdef int h = src._h
    cdef int x, y
    cdef uint32_t A, B, C, D, E, F, G, H, I
    cdef uint32_t* srow_prev
    cdef uint32_t* srow_cur
    cdef uint32_t* srow_next
    cdef uint32_t* drow0
    cdef uint32_t* drow1
    for y in range(h):
        srow_cur = src._px + y * src._pitch_u32
        srow_prev = src._px + (y - 1 if y > 0 else 0) * src._pitch_u32
        srow_next = src._px + (y + 1 if y < h - 1 else h - 1) * src._pitch_u32
        drow0 = dst._px + (2 * y) * dst._pitch_u32
        drow1 = dst._px + (2 * y + 1) * dst._pitch_u32
        for x in range(w):
            E = srow_cur[x]
            A = srow_prev[x] if x > 0 else E
            B = srow_prev[x]
            C = srow_prev[x + 1] if x < w - 1 else E
            D = srow_cur[x - 1] if x > 0 else E
            F = srow_cur[x + 1] if x < w - 1 else E
            G = srow_next[x] if x > 0 else E
            H = srow_next[x]
            I = srow_next[x + 1] if x < w - 1 else E

            if B != H and D != F:
                drow0[2*x]   = D if D == B else E
                drow0[2*x+1] = F if B == F else E
                drow1[2*x]   = D if D == H else E
                drow1[2*x+1] = F if H == F else E
            else:
                drow0[2*x] = drow0[2*x+1] = E
                drow1[2*x] = drow1[2*x+1] = E


cdef void _chop(Surface src, Surface dst, int cx, int cy, int cw, int ch) noexcept:
    """Удаляет внутреннюю область, сдвигая угловые части вместе."""
    cdef int w = src._w
    cdef int h = src._h
    # верхняя часть
    for y in range(0, cy):
        memcpy(&dst._px[y * dst._pitch_u32],
               &src._px[y * src._pitch_u32],
               w * sizeof(uint32_t))
    # нижняя часть (сдвиг вверх)
    for y in range(cy + ch, h):
        memcpy(&dst._px[(y - ch) * dst._pitch_u32],
               &src._px[y * src._pitch_u32],
               w * sizeof(uint32_t))
    # средние строки: левая и правая части
    for y in range(cy, cy + ch):
        memcpy(&dst._px[(y - 0) * dst._pitch_u32],  # упрощённо
               &src._px[y * src._pitch_u32],
               cx * sizeof(uint32_t))
        memcpy(&dst._px[(y - 0) * dst._pitch_u32 + cx],
               &src._px[y * src._pitch_u32 + cx + cw],
               (w - cx - cw) * sizeof(uint32_t))


cdef void _average_color(Surface src, uint8_t* r, uint8_t* g, uint8_t* b) noexcept:
    cdef uint64_t sr = 0, sg = 0, sb = 0
    cdef int x, y
    cdef uint32_t p
    cdef uint32_t* row
    cdef uint64_t total = <uint64_t>src._w * src._h
    for y in range(src._h):
        row = src._px + y * src._pitch_u32
        for x in range(src._w):
            p = row[x]
            sr += (p & src._Rmask) >> src._Rshift
            sg += (p & src._Gmask) >> src._Gshift
            sb += (p & src._Bmask) >> src._Bshift
    r[0] = <uint8_t>(sr // total) if total else 0
    g[0] = <uint8_t>(sg // total) if total else 0
    b[0] = <uint8_t>(sb // total) if total else 0


cdef void _threshold(Surface src, Surface dst,
                     uint32_t search_color, int threshold) noexcept:
    cdef int x, y
    cdef uint32_t p
    cdef uint32_t* srow
    cdef uint32_t* drow
    cdef uint32_t sr = (search_color & src._Rmask) >> src._Rshift
    cdef uint32_t sg = (search_color & src._Gmask) >> src._Gshift
    cdef uint32_t sb = (search_color & src._Bmask) >> src._Bshift
    cdef uint32_t sa = 255
    if src._Amask: sa = (search_color & src._Amask) >> src._Ashift
    cdef uint32_t dr, dg, db, da
    cdef double dist
    cdef uint32_t thr2 = threshold * threshold
    for y in range(src._h):
        srow = src._px + y * src._pitch_u32
        drow = dst._px + y * dst._pitch_u32
        for x in range(src._w):
            p = srow[x]
            dr = (p & src._Rmask) >> src._Rshift
            dg = (p & src._Gmask) >> src._Gshift
            db = (p & src._Bmask) >> src._Bshift
            da = 255
            if src._Amask: da = (p & src._Amask) >> src._Ashift
            dist = (dr - sr)*(dr - sr) + (dg - sg)*(dg - sg) + \
                   (db - sb)*(db - sb) + (da - sa)*(da - sa)
            if dist <= thr2:
                drow[x] = 0xFFFFFFFF  # белый
            else:
                drow[x] = 0xFF000000  # чёрный


cdef void _grayscale(Surface src, Surface dst) noexcept:
    cdef int x, y
    cdef uint32_t p, r, g, b, gray
    cdef uint32_t* srow
    cdef uint32_t* drow
    for y in range(src._h):
        srow = src._px + y * src._pitch_u32
        drow = dst._px + y * dst._pitch_u32
        for x in range(src._w):
            p = srow[x]
            r = (p & src._Rmask) >> src._Rshift
            g = (p & src._Gmask) >> src._Gshift
            b = (p & src._Bmask) >> src._Bshift
            gray = <uint32_t>(0.299*r + 0.587*g + 0.114*b)
            drow[x] = ((gray << src._Rshift) & src._Rmask) | \
                      ((gray << src._Gshift) & src._Gmask) | \
                      ((gray << src._Bshift) & src._Bmask) | \
                      (p & src._Amask)


cdef void _invert(Surface src, Surface dst) noexcept:
    cdef int x, y
    cdef uint32_t p, r, g, b
    cdef uint32_t* srow
    cdef uint32_t* drow
    for y in range(src._h):
        srow = src._px + y * src._pitch_u32
        drow = dst._px + y * dst._pitch_u32
        for x in range(src._w):
            p = srow[x]
            r = 255 - ((p & src._Rmask) >> src._Rshift)
            g = 255 - ((p & src._Gmask) >> src._Gshift)
            b = 255 - ((p & src._Bmask) >> src._Bshift)
            drow[x] = ((r << src._Rshift) & src._Rmask) | \
                      ((g << src._Gshift) & src._Gmask) | \
                      ((b << src._Bshift) & src._Bmask) | \
                      (p & src._Amask)


cdef void _laplacian(Surface src, Surface dst) noexcept:
    """Простой фильтр Лапласа (обнаружение границ)."""
    cdef int x, y
    cdef int w = src._w
    cdef int h = src._h
    cdef uint32_t* srow
    cdef uint32_t* drow
    cdef int r, g, b
    cdef int kr, kg, kb
    for y in range(1, h - 1):
        drow = dst._px + y * dst._pitch_u32
        for x in range(1, w - 1):
            kr = 0; kg = 0; kb = 0
            # ядро Лапласа: [-1 -1 -1; -1 8 -1; -1 -1 -1]
            for dy in range(-1, 2):
                srow = src._px + (y + dy) * src._pitch_u32
                for dx in range(-1, 2):
                    p = srow[x + dx]
                    r = (p & src._Rmask) >> src._Rshift
                    g = (p & src._Gmask) >> src._Gshift
                    b = (p & src._Bmask) >> src._Bshift
                    if dx == 0 and dy == 0:
                        kr += 8 * r; kg += 8 * g; kb += 8 * b
                    else:
                        kr -= r; kg -= g; kb -= b
            if kr < 0: kr = 0
            if kr > 255: kr = 255
            if kg < 0: kg = 0
            if kg > 255: kg = 255
            if kb < 0: kb = 0
            if kb > 255: kb = 255
            drow[x] = ((<uint32_t>kr << src._Rshift) & src._Rmask) | \
                      ((<uint32_t>kg << src._Gshift) & src._Gmask) | \
                      ((<uint32_t>kb << src._Bshift) & src._Bmask) | \
                      (src._Amask)


#  Публичные функции

cpdef object flip(Surface surface, bint flip_x, bint flip_y):
    """flip(surface, flip_x, flip_y) -> Surface"""
    surface._check()
    cdef object dup = sdl2_surface.SDL_ConvertSurface(
        surface._surface, surface._fmt_ctype, 0)
    cdef Surface dst = Surface(dup, owned=True)
    if flip_x:
        _flip_h(surface, dst)
    if flip_y:
        _flip_v(surface, dst)
    if not flip_x and not flip_y:
        # просто копия
        memcpy(dst._px, surface._px,
               surface._w * surface._h * sizeof(uint32_t))
    return dst


cpdef object scale(Surface surface, size, object dest_surface=None):
    """scale(surface, size, dest_surface=None) -> Surface"""
    surface._check()
    cdef int dw = int(size[0])
    cdef int dh = int(size[1])
    cdef Surface dst
    if dest_surface is not None:
        dst = <Surface>dest_surface
    else:
        cdef object dup = sdl2_surface.SDL_ConvertSurface(
            surface._surface, surface._fmt_ctype, 0)
        dst = Surface(dup, owned=True)
        # пересоздаём под нужный размер
        sdl2_surface.SDL_FreeSurface(dst._surface)
        dst._surface = sdl2_surface.SDL_CreateRGBSurfaceWithFormat(
            0, dw, dh, 32, sdl2_pixels.SDL_PIXELFORMAT_RGBA32)
        dst.rebind(dst._surface, owned=True)
    _scale_nearest(surface, dst, dw, dh)
    return dst


cpdef object scale_by(Surface surface, factor, object dest_surface=None):
    """scale_by(surface, factor, dest_surface=None) -> Surface"""
    cdef int dw, dh
    if isinstance(factor, (tuple, list)):
        dw = int(surface._w * factor[0])
        dh = int(surface._h * factor[1])
    else:
        dw = int(surface._w * factor)
        dh = int(surface._h * factor)
    return scale(surface, (dw, dh), dest_surface)


cpdef object rotate(Surface surface, double angle):
    """rotate(surface, angle) -> Surface"""
    surface._check()
    cdef double rad = angle * M_PI / 180.0
    cdef double ca = fabs(cos(rad))
    cdef double sa = fabs(sin(rad))
    cdef int dw = <int>(surface._w * ca + surface._h * sa)
    cdef int dh = <int>(surface._w * sa + surface._h * ca)
    cdef object dup = sdl2_surface.SDL_CreateRGBSurfaceWithFormat(
        0, dw, dh, 32, sdl2_pixels.SDL_PIXELFORMAT_RGBA32)
    cdef Surface dst = Surface(dup, owned=True)
    _rotate_nearest(surface, dst, rad)
    return dst


cpdef object rotozoom(Surface surface, double angle, double scale):
    """rotozoom(surface, angle, scale) -> Surface"""
    surface._check()
    cdef double rad = angle * M_PI / 180.0
    cdef double ca = fabs(cos(rad))
    cdef double sa = fabs(sin(rad))
    cdef int dw = <int>((surface._w * ca + surface._h * sa) * scale)
    cdef int dh = <int>((surface._w * sa + surface._h * ca) * scale)
    cdef object dup = sdl2_surface.SDL_CreateRGBSurfaceWithFormat(
        0, dw, dh, 32, sdl2_pixels.SDL_PIXELFORMAT_RGBA32)
    cdef Surface dst = Surface(dup, owned=True)
    _rotozoom(surface, dst, rad, scale, True)  # smooth=True
    return dst


cpdef object scale2x(Surface surface, object dest_surface=None):
    """scale2x(surface, dest_surface=None) -> Surface"""
    surface._check()
    cdef int dw = surface._w * 2
    cdef int dh = surface._h * 2
    cdef Surface dst
    if dest_surface is not None:
        dst = <Surface>dest_surface
    else:
        cdef object dup = sdl2_surface.SDL_CreateRGBSurfaceWithFormat(
            0, dw, dh, 32, sdl2_pixels.SDL_PIXELFORMAT_RGBA32)
        dst = Surface(dup, owned=True)
    _scale2x(surface, dst)
    return dst


cpdef object chop(Surface surface, object rect):
    """chop(surface, rect) -> Surface"""
    surface._check()
    cdef int cx, cy, cw, ch
    if isinstance(rect, Rect):
        cx = rect.x; cy = rect.y; cw = rect.w; ch = rect.h
    else:
        cx = <int>rect[0]; cy = <int>rect[1]
        cw = <int>rect[2]; ch = <int>rect[3]
    cdef int dw = surface._w - cw
    cdef int dh = surface._h - ch
    if dw < 1 or dh < 1:
        raise ValueError("chop: resulting surface would have non-positive size")
    cdef object dup = sdl2_surface.SDL_CreateRGBSurfaceWithFormat(
        0, dw, dh, 32, sdl2_pixels.SDL_PIXELFORMAT_RGBA32)
    cdef Surface dst = Surface(dup, owned=True)
    _chop(surface, dst, cx, cy, cw, ch)
    return dst


cpdef object smoothscale(Surface surface, size, object dest_surface=None):
    """smoothscale(surface, size, dest_surface=None) -> Surface"""
    surface._check()
    cdef int dw = int(size[0])
    cdef int dh = int(size[1])
    cdef Surface dst
    if dest_surface is not None:
        dst = <Surface>dest_surface
    else:
        cdef object dup = sdl2_surface.SDL_CreateRGBSurfaceWithFormat(
            0, dw, dh, 32, sdl2_pixels.SDL_PIXELFORMAT_RGBA32)
        dst = Surface(dup, owned=True)
    _smoothscale(surface, dst, dw, dh)
    return dst


cpdef object average_surfaces(object surfaces, object dest_surface=None,
                              bint palette_colors=False):
    """average_surfaces(surfaces, dest_surface=None, palette_colors=False) -> Surface"""
    cdef int n = len(surfaces)
    if n == 0:
        raise ValueError("surfaces must not be empty")
    cdef Surface first = <Surface>surfaces[0]
    first._check()
    cdef int w = first._w
    cdef int h = first._h
    cdef uint64_t* acc = <uint64_t*>malloc(w * h * 4 * sizeof(uint64_t))
    if acc == NULL:
        raise MemoryError()
    cdef int i, x, y
    cdef Surface s
    cdef uint32_t p
    cdef uint32_t* row
    # обнуляем
    for i in range(w * h * 4):
        acc[i] = 0
    for i in range(n):
        s = <Surface>surfaces[i]
        s._check()
        if s._w != w or s._h != h:
            free(acc)
            raise ValueError("all surfaces must have the same size")
        for y in range(h):
            row = s._px + y * s._pitch_u32
            for x in range(w):
                p = row[x]
                acc[(y*w + x)*4 + 0] += (p & s._Rmask) >> s._Rshift
                acc[(y*w + x)*4 + 1] += (p & s._Gmask) >> s._Gshift
                acc[(y*w + x)*4 + 2] += (p & s._Bmask) >> s._Bshift
                acc[(y*w + x)*4 + 3] += 255  # alpha
    cdef Surface dst
    if dest_surface is not None:
        dst = <Surface>dest_surface
    else:
        cdef object dup = sdl2_surface.SDL_CreateRGBSurfaceWithFormat(
            0, w, h, 32, sdl2_pixels.SDL_PIXELFORMAT_RGBA32)
        dst = Surface(dup, owned=True)
    cdef uint32_t* drow
    cdef uint32_t r, g, b, a
    for y in range(h):
        drow = dst._px + y * dst._pitch_u32
        for x in range(w):
            r = <uint32_t>(acc[(y*w + x)*4 + 0] // n)
            g = <uint32_t>(acc[(y*w + x)*4 + 1] // n)
            b = <uint32_t>(acc[(y*w + x)*4 + 2] // n)
            a = <uint32_t>(acc[(y*w + x)*4 + 3] // n)
            drow[x] = ((r << dst._Rshift) & dst._Rmask) | \
                      ((g << dst._Gshift) & dst._Gmask) | \
                      ((b << dst._Bshift) & dst._Bmask) | \
                      ((a << dst._Ashift) & dst._Amask)
    free(acc)
    return dst


cpdef object average_color(Surface surface):
    """average_color(surface) -> (r, g, b)"""
    surface._check()
    cdef uint8_t r, g, b
    _average_color(surface, &r, &g, &b)
    return (r, g, b)


cpdef object threshold(Surface surface, object search_color, object set_color,
                       int threshold):
    """threshold(surface, search_color, set_color, threshold) -> Surface"""
    surface._check()
    cdef uint32_t sc = _map_color(surface, search_color)
    cdef object dup = sdl2_surface.SDL_ConvertSurface(
        surface._surface, surface._fmt_ctype, 0)
    cdef Surface dst = Surface(dup, owned=True)
    _threshold(surface, dst, sc, threshold)
    return dst


cpdef object grayscale(Surface surface, object dest_surface=None):
    """grayscale(surface, dest_surface=None) -> Surface"""
    surface._check()
    cdef Surface dst
    if dest_surface is not None:
        dst = <Surface>dest_surface
    else:
        cdef object dup = sdl2_surface.SDL_ConvertSurface(
            surface._surface, surface._fmt_ctype, 0)
        dst = Surface(dup, owned=True)
    _grayscale(surface, dst)
    return dst


cpdef object invert(Surface surface, object dest_surface=None):
    """invert(surface, dest_surface=None) -> Surface"""
    surface._check()
    cdef Surface dst
    if dest_surface is not None:
        dst = <Surface>dest_surface
    else:
        cdef object dup = sdl2_surface.SDL_ConvertSurface(
            surface._surface, surface._fmt_ctype, 0)
        dst = Surface(dup, owned=True)
    _invert(surface, dst)
    return dst


cpdef object laplacian(Surface surface, object dest_surface=None):
    """laplacian(surface, dest_surface=None) -> Surface"""
    surface._check()
    cdef Surface dst
    if dest_surface is not None:
        dst = <Surface>dest_surface
    else:
        cdef object dup = sdl2_surface.SDL_ConvertSurface(
            surface._surface, surface._fmt_ctype, 0)
        dst = Surface(dup, owned=True)
    _laplacian(surface, dst)
    return dst


#  smoothscale backend (заглушки, так как реализация на Cython)

cpdef object get_smoothscale_backend():
    """get_smoothscale_backend() -> str"""
    return "GENERIC"


cpdef object set_smoothscale_backend(str backend):
    """set_smoothscale_backend(backend) -> None"""
    if backend not in ("GENERIC", "MMX", "SSE"):
        raise ValueError("unknown backend: %s" % backend)
    # ничего не делаем — наша реализация всегда GENERIC
    return None