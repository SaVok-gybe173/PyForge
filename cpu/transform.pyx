# cython: language_level=3
# cython: boundscheck=False
# cython: wraparound=False
# cython: cdivision=True
# cython: initializedcheck=False
# cython: nonecheck=False

from libc.stdint cimport uint32_t, uint8_t, uint64_t
from libc.math cimport sqrt, sin, cos, floor, fabs, M_PI
from libc.stdlib cimport malloc, free
from libc.string cimport memcpy

from ..cpu.backend cimport CPUbackend
from ..pfmath.rect cimport Rect


#  Inline-примитивы

cdef inline uint32_t _map_color(CPUbackend s, object color):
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


cdef inline uint32_t _get_px(CPUbackend s, int x, int y) noexcept:
    return s._px[y * s._pitch_u32 + x]


cdef inline uint32_t _bilinear(CPUbackend src, double fx, double fy) noexcept:
    """Билинейная интерполяция. Clamp за пределы - sample по краю."""
    # clamp входных координат
    if fx < 0:
        fx = 0
    elif fx > src._w - 1:
        fx = <double>src._w - 1
    if fy < 0:
        fy = 0
    elif fy > src._h - 1:
        fy = <double>src._h - 1

    cdef int x0 = <int>floor(fx)
    cdef int y0 = <int>floor(fy)
    cdef int x1 = x0 + 1
    cdef int y1 = y0 + 1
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

    cdef double w00 = (1.0 - dx) * (1.0 - dy)
    cdef double w10 = dx * (1.0 - dy)
    cdef double w01 = (1.0 - dx) * dy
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

cdef void _flip_hv(CPUbackend src, CPUbackend dst, bint fx, bint fy) noexcept:
    cdef int x, y, sy
    cdef int w = src._w
    cdef int h = src._h
    cdef uint32_t* srow
    cdef uint32_t* drow
    for y in range(h):
        sy = (h - 1 - y) if fy else y
        srow = src._px + sy * src._pitch_u32
        drow = dst._px + y * dst._pitch_u32
        if fx:
            for x in range(w):
                drow[x] = srow[w - 1 - x]
        else:
            memcpy(drow, srow, w * sizeof(uint32_t))


cdef void _scale_nearest(CPUbackend src, CPUbackend dst, int dw, int dh) noexcept:
    cdef int x, y
    cdef double sx = <double>src._w / dw
    cdef double sy = <double>src._h / dh
    cdef uint32_t* drow
    cdef uint32_t* srow
    for y in range(dh):
        srow = src._px + (<int>(y * sy)) * src._pitch_u32
        drow = dst._px + y * dst._pitch_u32
        for x in range(dw):
            drow[x] = srow[<int>(x * sx)]


cdef void _smoothscale(CPUbackend src, CPUbackend dst, int dw, int dh) noexcept:
    cdef int x, y
    cdef double sx = <double>src._w / dw
    cdef double sy = <double>src._h / dh
    cdef uint32_t* drow
    for y in range(dh):
        drow = dst._px + y * dst._pitch_u32
        for x in range(dw):
            drow[x] = _bilinear(src, x * sx, y * sy)


cdef void _rotate_nearest(CPUbackend src, CPUbackend dst, double angle_rad) noexcept:
    cdef int cx = src._w >> 1
    cdef int cy = src._h >> 1
    cdef int dcx = dst._w >> 1
    cdef int dcy = dst._h >> 1
    cdef double ca = cos(angle_rad)
    cdef double sa = sin(angle_rad)
    cdef int x, y, sx, sy
    cdef double rx, ry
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


cdef void _rotozoom(CPUbackend src, CPUbackend dst, double angle_rad,
                    double zoom, bint smooth) noexcept:
    cdef int cx = src._w >> 1
    cdef int cy = src._h >> 1
    cdef int dcx = dst._w >> 1
    cdef int dcy = dst._h >> 1
    cdef double ca = cos(angle_rad) / zoom
    cdef double sa = sin(angle_rad) / zoom
    cdef int x, y, sx, sy
    cdef double rx, ry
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


cdef void _scale2x(CPUbackend src, CPUbackend dst) noexcept:
    """Scale2X (AdvanceMAME)."""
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
            A = srow_prev[x - 1] if x > 0 else E
            B = srow_prev[x]
            C = srow_prev[x + 1] if x < w - 1 else E
            D = srow_cur[x - 1] if x > 0 else E
            F = srow_cur[x + 1] if x < w - 1 else E
            G = srow_next[x - 1] if x > 0 else E
            H = srow_next[x]
            I = srow_next[x + 1] if x < w - 1 else E

            if B != H and D != F:
                drow0[2 * x]     = D if D == B else E
                drow0[2 * x + 1] = F if B == F else E
                drow1[2 * x]     = D if D == H else E
                drow1[2 * x + 1] = F if H == F else E
            else:
                drow0[2 * x] = drow0[2 * x + 1] = E
                drow1[2 * x] = drow1[2 * x + 1] = E


cdef void _chop(CPUbackend src, CPUbackend dst, int cx, int cy, int cw, int ch) noexcept:
    """Chop: удаляет rect, сдвигает правую часть влево и нижнюю вверх.

    Новая поверхность: (w-cw) x (h-ch).
    - Верхние строки (y < cy): горизонтальный chop, остаются на месте
    - Средние строки (cy..cy+ch-1): полностью удалены
    - Нижние строки (y >= cy+ch): горизонтальный chop, сдвиг вверх на ch
    """
    cdef int w = src._w
    cdef int h = src._h
    cdef int y, dy
    cdef int left_w = cx
    cdef int right_w = w - cx - cw
    cdef int right_x_src = cx + cw
    cdef uint32_t* srow
    cdef uint32_t* drow

    # Верхние строки (выше rect)
    for y in range(0, cy):
        srow = src._px + y * src._pitch_u32
        drow = dst._px + y * dst._pitch_u32
        if left_w > 0:
            memcpy(drow, srow, left_w * sizeof(uint32_t))
        if right_w > 0:
            memcpy(drow + left_w, srow + right_x_src, right_w * sizeof(uint32_t))

    # Нижние строки (ниже rect), сдвиг вверх на ch
    for y in range(cy + ch, h):
        dy = y - ch
        srow = src._px + y * src._pitch_u32
        drow = dst._px + dy * dst._pitch_u32
        if left_w > 0:
            memcpy(drow, srow, left_w * sizeof(uint32_t))
        if right_w > 0:
            memcpy(drow + left_w, srow + right_x_src, right_w * sizeof(uint32_t))
    # Средние строки полностью удалены


cdef void _average_color(CPUbackend src, uint8_t* r, uint8_t* g, uint8_t* b) noexcept:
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


cdef void _threshold(CPUbackend src, CPUbackend dst,
                     uint32_t search_color, uint32_t set_color,
                     int threshold) noexcept:
    cdef int x, y
    cdef uint32_t p
    cdef uint32_t* srow
    cdef uint32_t* drow

    cdef uint32_t sr = (search_color & src._Rmask) >> src._Rshift
    cdef uint32_t sg = (search_color & src._Gmask) >> src._Gshift
    cdef uint32_t sb = (search_color & src._Bmask) >> src._Bshift
    cdef uint32_t sa = 255
    if src._Amask: sa = (search_color & src._Amask) >> src._Ashift

    cdef uint32_t setr = (set_color & src._Rmask) >> src._Rshift
    cdef uint32_t setg = (set_color & src._Gmask) >> src._Gshift
    cdef uint32_t setb = (set_color & src._Bmask) >> src._Bshift
    cdef uint32_t seta = 255
    if src._Amask: seta = (set_color & src._Amask) >> src._Ashift

    cdef uint32_t invr = 255 - setr
    cdef uint32_t invg = 255 - setg
    cdef uint32_t invb = 255 - setb
    cdef uint32_t inv_pixel = ((invr << src._Rshift) & src._Rmask) | \
                              ((invg << src._Gshift) & src._Gmask) | \
                              ((invb << src._Bshift) & src._Bmask) | \
                              ((seta << src._Ashift) & src._Amask)

    cdef uint32_t dr, dg, db, da
    cdef long long dist2
    cdef long long thr2 = <long long>threshold * threshold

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
            dist2 = <long long>(dr - sr) * (dr - sr) + \
                    <long long>(dg - sg) * (dg - sg) + \
                    <long long>(db - sb) * (db - sb) + \
                    <long long>(da - sa) * (da - sa)
            if dist2 <= thr2:
                drow[x] = set_color
            else:
                drow[x] = inv_pixel


cdef void _grayscale(CPUbackend src, CPUbackend dst) noexcept:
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
            gray = <uint32_t>(0.299 * r + 0.587 * g + 0.114 * b)
            drow[x] = ((gray << src._Rshift) & src._Rmask) | \
                      ((gray << src._Gshift) & src._Gmask) | \
                      ((gray << src._Bshift) & src._Bmask) | \
                      (p & src._Amask)


cdef void _invert(CPUbackend src, CPUbackend dst) noexcept:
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


cdef void _laplacian(CPUbackend src, CPUbackend dst) noexcept:
    """Фильтр Лапласа (обнаружение границ)."""
    cdef int x, y, dx, dy
    cdef int w = src._w
    cdef int h = src._h
    cdef uint32_t* srow
    cdef uint32_t* drow
    cdef uint32_t p
    cdef int r, g, b, kr, kg, kb
    for y in range(1, h - 1):
        drow = dst._px + y * dst._pitch_u32
        for x in range(1, w - 1):
            kr = 0; kg = 0; kb = 0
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
            elif kr > 255: kr = 255
            if kg < 0: kg = 0
            elif kg > 255: kg = 255
            if kb < 0: kb = 0
            elif kb > 255: kb = 255
            drow[x] = ((<uint32_t>kr << src._Rshift) & src._Rmask) | \
                      ((<uint32_t>kg << src._Gshift) & src._Gmask) | \
                      ((<uint32_t>kb << src._Bshift) & src._Bmask) | \
                      (src._Amask)


#  Публичный API

cdef CPUbackend _make_dst(CPUbackend src, int dw, int dh, object dest_surface):
    """Создать/валидировать dst-поверхность для transform-операций."""
    cdef CPUbackend dst
    if dest_surface is not None:
        if not isinstance(dest_surface, CPUbackend):
            raise TypeError("dest_surface must be CPUbackend")
        dst = <CPUbackend>dest_surface
        dst._check()
        if dst._w != dw or dst._h != dh:
            raise ValueError(
                f"dest_surface size mismatch: expected ({dw}, {dh}), "
                f"got ({dst._w}, {dst._h})"
            )
        return dst
    return CPUbackend((dw, dh))


cpdef object flip(CPUbackend surface, bint flip_x, bint flip_y):
    """flip(surface, flip_x, flip_y) -> CPUbackend"""
    surface._check()
    cdef CPUbackend dst = surface.copy()
    if flip_x or flip_y:
        _flip_hv(surface, dst, flip_x, flip_y)
    return dst


cpdef object scale(CPUbackend surface, size, object dest_surface=None):
    """scale(surface, size, dest_surface=None) -> CPUbackend"""
    surface._check()
    cdef int dw = int(size[0])
    cdef int dh = int(size[1])
    cdef CPUbackend dst = _make_dst(surface, dw, dh, dest_surface)
    _scale_nearest(surface, dst, dw, dh)
    return dst


cpdef object scale_by(CPUbackend surface, factor, object dest_surface=None):
    """scale_by(surface, factor, dest_surface=None) -> CPUbackend"""
    cdef int dw, dh
    if isinstance(factor, (tuple, list)):
        dw = int(surface._w * factor[0])
        dh = int(surface._h * factor[1])
    else:
        dw = int(surface._w * factor)
        dh = int(surface._h * factor)
    return scale(surface, (dw, dh), dest_surface)


cpdef object rotate(CPUbackend surface, double angle):
    """rotate(surface, angle) -> CPUbackend"""
    surface._check()
    cdef double rad = angle * M_PI / 180.0
    cdef double ca = fabs(cos(rad))
    cdef double sa = fabs(sin(rad))
    cdef int dw = <int>(surface._w * ca + surface._h * sa)
    cdef int dh = <int>(surface._w * sa + surface._h * ca)
    cdef CPUbackend dst = CPUbackend((dw, dh))
    _rotate_nearest(surface, dst, rad)
    return dst


cpdef object rotozoom(CPUbackend surface, double angle, double scale):
    """rotozoom(surface, angle, scale) -> CPUbackend"""
    surface._check()
    cdef double rad = angle * M_PI / 180.0
    cdef double ca = fabs(cos(rad))
    cdef double sa = fabs(sin(rad))
    cdef int dw = <int>((surface._w * ca + surface._h * sa) * scale)
    cdef int dh = <int>((surface._w * sa + surface._h * ca) * scale)
    cdef CPUbackend dst = CPUbackend((dw, dh))
    _rotozoom(surface, dst, rad, scale, True)
    return dst


cpdef object scale2x(CPUbackend surface, object dest_surface=None):
    """scale2x(surface, dest_surface=None) -> CPUbackend"""
    surface._check()
    cdef int dw = surface._w * 2
    cdef int dh = surface._h * 2
    cdef CPUbackend dst = _make_dst(surface, dw, dh, dest_surface)
    _scale2x(surface, dst)
    return dst


cpdef object chop(CPUbackend surface, object rect):
    """chop(surface, rect) -> CPUbackend"""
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
    cdef CPUbackend dst = CPUbackend((dw, dh))
    _chop(surface, dst, cx, cy, cw, ch)
    return dst


cpdef object smoothscale(CPUbackend surface, size, object dest_surface=None):
    """smoothscale(surface, size, dest_surface=None) -> CPUbackend"""
    surface._check()
    cdef int dw = int(size[0])
    cdef int dh = int(size[1])
    cdef CPUbackend dst = _make_dst(surface, dw, dh, dest_surface)
    _smoothscale(surface, dst, dw, dh)
    return dst


cpdef object average_surfaces(object surfaces, object dest_surface=None,
                              bint palette_colors=False):
    """average_surfaces(surfaces, dest_surface=None, palette_colors=False) -> CPUbackend"""
    cdef int n = len(surfaces)
    if n == 0:
        raise ValueError("surfaces must not be empty")
    if not isinstance(surfaces[0], CPUbackend):
        raise TypeError("surfaces[0] must be CPUbackend")
    cdef CPUbackend first = <CPUbackend>surfaces[0]
    first._check()
    cdef int w = first._w
    cdef int h = first._h

    cdef uint64_t* acc = <uint64_t*>malloc(<size_t>w * h * 4 * sizeof(uint64_t))
    if acc == NULL:
        raise MemoryError()

    cdef int i, x, y
    cdef CPUbackend s
    cdef uint32_t p
    cdef uint32_t* row
    cdef uint64_t total_idx

    for i in range(<int>(<size_t>w * h * 4)):
        acc[i] = 0

    for i in range(n):
        if not isinstance(surfaces[i], CPUbackend):
            free(acc)
            raise TypeError(f"surfaces[{i}] must be CPUbackend")
        s = <CPUbackend>surfaces[i]
        s._check()
        if s._w != w or s._h != h:
            free(acc)
            raise ValueError("all surfaces must have the same size")
        for y in range(h):
            row = s._px + y * s._pitch_u32
            for x in range(w):
                p = row[x]
                total_idx = <uint64_t>(y * w + x) * 4
                acc[total_idx + 0] += (p & s._Rmask) >> s._Rshift
                acc[total_idx + 1] += (p & s._Gmask) >> s._Gshift
                acc[total_idx + 2] += (p & s._Bmask) >> s._Bshift
                acc[total_idx + 3] += 255  # alpha

    cdef CPUbackend dst
    if dest_surface is not None:
        if not isinstance(dest_surface, CPUbackend):
            free(acc)
            raise TypeError("dest_surface must be CPUbackend")
        dst = <CPUbackend>dest_surface
        if dst._w != w or dst._h != h:
            free(acc)
            raise ValueError("dest_surface size mismatch")
    else:
        dst = CPUbackend((w, h))

    cdef uint32_t* drow
    cdef uint32_t r, g, b, a
    for y in range(h):
        drow = dst._px + y * dst._pitch_u32
        for x in range(w):
            total_idx = <uint64_t>(y * w + x) * 4
            r = <uint32_t>(acc[total_idx + 0] // n)
            g = <uint32_t>(acc[total_idx + 1] // n)
            b = <uint32_t>(acc[total_idx + 2] // n)
            a = <uint32_t>(acc[total_idx + 3] // n)
            drow[x] = ((r << dst._Rshift) & dst._Rmask) | \
                      ((g << dst._Gshift) & dst._Gmask) | \
                      ((b << dst._Bshift) & dst._Bmask) | \
                      ((a << dst._Ashift) & dst._Amask)

    free(acc)
    return dst


cpdef object average_color(CPUbackend surface):
    """average_color(surface) -> (r, g, b)"""
    surface._check()
    cdef uint8_t r, g, b
    _average_color(surface, &r, &g, &b)
    return (r, g, b)


cpdef object threshold(CPUbackend surface, object search_color,
                       object set_color, int thr):
    """threshold(surface, search_color, set_color, thr) -> CPUbackend"""
    surface._check()
    cdef uint32_t sc = _map_color(surface, search_color)
    cdef uint32_t setc = _map_color(surface, set_color)
    cdef CPUbackend dst = surface.copy()
    _threshold(surface, dst, sc, setc, thr)
    return dst


cpdef object grayscale(CPUbackend surface, object dest_surface=None):
    """grayscale(surface, dest_surface=None) -> CPUbackend"""
    surface._check()
    cdef CPUbackend dst = _make_dst(surface, surface._w, surface._h, dest_surface)
    _grayscale(surface, dst)
    return dst


cpdef object invert(CPUbackend surface, object dest_surface=None):
    """invert(surface, dest_surface=None) -> CPUbackend"""
    surface._check()
    cdef CPUbackend dst = _make_dst(surface, surface._w, surface._h, dest_surface)
    _invert(surface, dst)
    return dst


cpdef object laplacian(CPUbackend surface, object dest_surface=None):
    """laplacian(surface, dest_surface=None) -> CPUbackend"""
    surface._check()
    cdef CPUbackend dst = _make_dst(surface, surface._w, surface._h, dest_surface)
    _laplacian(surface, dst)
    return dst


#  smoothscale backend (заглушки - реализации на Cython нет)

cpdef object get_smoothscale_backend():
    """get_smoothscale_backend() -> str"""
    return "GENERIC"


cpdef object set_smoothscale_backend(str backend):
    """set_smoothscale_backend(backend) -> None"""
    if backend not in ("GENERIC", "MMX", "SSE"):
        raise ValueError(f"unknown backend: {backend}")
    return None