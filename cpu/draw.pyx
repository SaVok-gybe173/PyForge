# cython: language_level=3
# cython: boundscheck=False
# cython: wraparound=False
# cython: cdivision=True
# cython: initializedcheck=False
# cython: nonecheck=False

from libc.math cimport sqrt, sin, cos, floor, fabs, ceil, M_PI
from libc.stdlib cimport malloc, free, realloc
from libc.stdint cimport uint32_t, uint8_t
from ..cpu.backend cimport CPUbackend
from ..pfmath.rect cimport Rect

#  Цвет

cdef inline void _get_color(CPUbackend s, object color,
                             uint32_t* out_v, uint8_t* out_a,
                             bint* out_blend) except *:
    if s._freed:
        raise RuntimeError("Surface освобождена")
    cdef uint32_t v = 0
    cdef uint8_t a = 255
    if isinstance(color, (tuple, list)):
        if len(color) < 3:
            raise ValueError("color tuple must have 3 or 4 elements")
        if len(color) >= 4:
            a = <uint8_t>int(color[3])
        v  = (<uint32_t>int(color[0]) << s._Rshift) & s._Rmask
        v |= (<uint32_t>int(color[1]) << s._Gshift) & s._Gmask
        v |= (<uint32_t>int(color[2]) << s._Bshift) & s._Bmask
        if s._Amask:
            v |= (<uint32_t>a << s._Ashift) & s._Amask
    else:
        v = <uint32_t>int(color)
        if s._Amask:
            a = <uint8_t>((v & s._Amask) >> s._Ashift)
    out_v[0] = v
    out_a[0] = a
    out_blend[0] = (a < 255)


#  Пиксели

cdef inline void _put_px(CPUbackend s, int x, int y, uint32_t color) noexcept:
    if 0 <= x < s._w and 0 <= y < s._h:
        s._px[y * s._pitch_u32 + x] = color


cdef inline void _blend_px_over(CPUbackend s, int x, int y,
                                uint32_t color, uint8_t a) noexcept:
    if a == 0 or not (0 <= x < s._w and 0 <= y < s._h):
        return
    cdef uint32_t* p = s._px + y * s._pitch_u32 + x
    if a == 255:
        p[0] = color
        return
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


cdef inline void _put_px_smart(CPUbackend s, int x, int y,
                                uint32_t color, uint8_t alpha,
                                bint use_blend) noexcept:
    if not (0 <= x < s._w and 0 <= y < s._h):
        return
    if use_blend:
        _blend_px_over(s, x, y, color, alpha)
    else:
        s._px[y * s._pitch_u32 + x] = color


cdef inline void _put_px_aa(CPUbackend s, int x, int y,
                             uint32_t color, uint8_t base_alpha, uint8_t coverage,
                             _BB* bb) noexcept:
    """Anti-aliased plot: combined = base_alpha * coverage / 255."""
    if not (0 <= x < s._w and 0 <= y < s._h):
        return
    cdef uint8_t a
    if base_alpha == 255:
        a = coverage
    elif coverage == 255:
        a = base_alpha
    else:
        a = <uint8_t>((<uint32_t>base_alpha * coverage) // 255)
    if a == 0:
        return
    _blend_px_over(s, x, y, color, a)
    _bb_upd(bb, x, y)


#  Bounding box

cdef struct _BB:
    int minx, miny, maxx, maxy

cdef inline void _bb_init(_BB* b) noexcept:
    b.minx = 0x7fffffff
    b.miny = 0x7fffffff
    b.maxx = -1
    b.maxy = -1

cdef inline void _bb_upd(_BB* b, int x, int y) noexcept:
    if x < b.minx: b.minx = x
    if x > b.maxx: b.maxx = x
    if y < b.miny: b.miny = y
    if y > b.maxy: b.maxy = y

cdef inline Rect _bb_to_rect(_BB* b, int fx, int fy):
    cdef Rect r = Rect.__new__(Rect)
    if b.maxx < b.minx:
        r.x = fx; r.y = fy; r.w = 0; r.h = 0
    else:
        r.x = b.minx
        r.y = b.miny
        r.w = b.maxx - b.minx + 1
        r.h = b.maxy - b.miny + 1
    return r


#  Прямоугольники (fill)

cdef inline void _fill_rect(CPUbackend s, int x, int y, int w, int h,
                            uint32_t color, _BB* bb) noexcept:
    if w <= 0 or h <= 0:
        return
    cdef int x0 = x if x > 0 else 0
    cdef int y0 = y if y > 0 else 0
    cdef int x1 = x + w
    cdef int y1 = y + h
    if x1 > s._w: x1 = s._w
    if y1 > s._h: y1 = s._h
    if x0 >= x1 or y0 >= y1:
        return
    cdef int i, j
    cdef uint32_t* row
    for j in range(y0, y1):
        row = s._px + j * s._pitch_u32
        for i in range(x0, x1):
            row[i] = color
    _bb_upd(bb, x0, y0)
    _bb_upd(bb, x1 - 1, y1 - 1)


cdef inline void _fill_rect_blend(CPUbackend s, int x, int y, int w, int h,
                                   uint32_t color, uint8_t alpha,
                                   _BB* bb) noexcept:
    if w <= 0 or h <= 0 or alpha == 0:
        return
    cdef int x0 = x if x > 0 else 0
    cdef int y0 = y if y > 0 else 0
    cdef int x1 = x + w
    cdef int y1 = y + h
    if x1 > s._w: x1 = s._w
    if y1 > s._h: y1 = s._h
    if x0 >= x1 or y0 >= y1:
        return
    cdef int i, j
    for j in range(y0, y1):
        for i in range(x0, x1):
            _blend_px_over(s, i, j, color, alpha)
    _bb_upd(bb, x0, y0)
    _bb_upd(bb, x1 - 1, y1 - 1)


cdef inline void _fill_rect_smart(CPUbackend s, int x, int y, int w, int h,
                                   uint32_t color, uint8_t alpha,
                                   bint use_blend, _BB* bb) noexcept:
    if use_blend:
        _fill_rect_blend(s, x, y, w, h, color, alpha, bb)
    else:
        _fill_rect(s, x, y, w, h, color, bb)


#  Линии

cdef void _draw_line_1px_full(CPUbackend s, int x0, int y0, int x1, int y1,
                               uint32_t color, uint8_t alpha,
                               bint use_blend, _BB* bb) noexcept:
    cdef int dx = abs(x1 - x0), sx = 1 if x0 < x1 else -1
    cdef int dy = -abs(y1 - y0), sy = 1 if y0 < y1 else -1
    cdef int err = dx + dy, e2
    while True:
        if 0 <= x0 < s._w and 0 <= y0 < s._h:
            if use_blend:
                _blend_px_over(s, x0, y0, color, alpha)
            else:
                s._px[y0 * s._pitch_u32 + x0] = color
            _bb_upd(bb, x0, y0)
        if x0 == x1 and y0 == y1:
            break
        e2 = 2 * err
        if e2 >= dy:
            err += dy; x0 += sx
        if e2 <= dx:
            err += dx; y0 += sy


cdef void _draw_thick_line_full(CPUbackend s, int x0, int y0, int x1, int y1,
                                 int width, uint32_t color, uint8_t alpha,
                                 bint use_blend, _BB* bb) noexcept:
    if width <= 0:
        return
    if width == 1:
        _draw_line_1px_full(s, x0, y0, x1, y1, color, alpha, use_blend, bb)
        return
    cdef int half = width // 2
    cdef bint steep = abs(y1 - y0) > abs(x1 - x0)
    cdef int i, ox, oy
    for i in range(-half, width - half):
        if steep:
            ox = i; oy = 0
        else:
            ox = 0; oy = i
        _draw_line_1px_full(s, x0 + ox, y0 + oy, x1 + ox, y1 + oy,
                            color, alpha, use_blend, bb)


cdef void _wu_line(CPUbackend s, uint32_t color, uint8_t alpha,
                   double x0, double y0, double x1, double y1,
                   _BB* bb) noexcept:
    cdef bint steep = fabs(y1 - y0) > fabs(x1 - x0)
    cdef double t
    if steep:
        t = x0; x0 = y0; y0 = t
        t = x1; x1 = y1; y1 = t
    if x0 > x1:
        t = x0; x0 = x1; x1 = t
        t = y0; y0 = y1; y1 = t
    cdef double dx = x1 - x0
    cdef double gradient = 1.0 if dx == 0 else (y1 - y0) / dx
    cdef double intery = y0 + gradient
    cdef int x, y, xi, yi
    cdef double frac
    cdef uint8_t c1, c2

    xi = <int>floor(x0)
    yi = <int>floor(y0)
    frac = y0 - yi
    c1 = <uint8_t>((1.0 - frac) * 255)
    c2 = <uint8_t>(frac * 255)
    if steep:
        _put_px_aa(s, yi, xi, color, alpha, c1, bb)
        _put_px_aa(s, yi + 1, xi, color, alpha, c2, bb)
    else:
        _put_px_aa(s, xi, yi, color, alpha, c1, bb)
        _put_px_aa(s, xi, yi + 1, color, alpha, c2, bb)

    x = xi + 1
    cdef int xend = <int>floor(x1)
    while x <= xend:
        yi = <int>floor(intery)
        frac = intery - yi
        c1 = <uint8_t>((1.0 - frac) * 255)
        c2 = <uint8_t>(frac * 255)
        if steep:
            _put_px_aa(s, yi, x, color, alpha, c1, bb)
            _put_px_aa(s, yi + 1, x, color, alpha, c2, bb)
        else:
            _put_px_aa(s, x, yi, color, alpha, c1, bb)
            _put_px_aa(s, x, yi + 1, color, alpha, c2, bb)
        intery += gradient
        x += 1


#  Окружности

cdef inline bint _quadrant_allowed(int dx, int dy,
                                    bint tl, bint tr, bint bl, bint br) noexcept:
    if dx < 0 and dy < 0:
        return tl
    if dx > 0 and dy < 0:
        return tr
    if dx < 0 and dy > 0:
        return bl
    if dx > 0 and dy > 0:
        return br
    if dx == 0 and dy < 0:
        return tl or tr
    if dx == 0 and dy > 0:
        return bl or br
    if dx < 0 and dy == 0:
        return tl or bl
    if dx > 0 and dy == 0:
        return tr or br
    return tl or tr or bl or br


cdef void _circle_outline_quadrants(CPUbackend s, int cx, int cy, int r, int width,
                                     uint32_t color, uint8_t alpha, bint use_blend,
                                     bint tl, bint tr, bint bl, bint br,
                                     _BB* bb) noexcept:
    cdef int x = r, y = 0, err = 0
    cdef int half = width // 2
    cdef int i, j, px, py
    cdef bint full = tl and tr and bl and br
    while x >= y:
        for i in range(-half, width - half):
            for j in range(-half, width - half):
                # (+x, -y) — top-right
                if full or tr:
                    px = cx + x + i; py = cy - y + j
                    _put_px_smart(s, px, py, color, alpha, use_blend); _bb_upd(bb, px, py)
                if full or tr:
                    px = cx + y + i; py = cy - x + j
                    _put_px_smart(s, px, py, color, alpha, use_blend); _bb_upd(bb, px, py)
                # (-x, -y) — top-left
                if full or tl:
                    px = cx - x + i; py = cy - y + j
                    _put_px_smart(s, px, py, color, alpha, use_blend); _bb_upd(bb, px, py)
                if full or tl:
                    px = cx - y + i; py = cy - x + j
                    _put_px_smart(s, px, py, color, alpha, use_blend); _bb_upd(bb, px, py)
                # (+x, +y) — bottom-right
                if full or br:
                    px = cx + x + i; py = cy + y + j
                    _put_px_smart(s, px, py, color, alpha, use_blend); _bb_upd(bb, px, py)
                if full or br:
                    px = cx + y + i; py = cy + x + j
                    _put_px_smart(s, px, py, color, alpha, use_blend); _bb_upd(bb, px, py)
                # (-x, +y) — bottom-left
                if full or bl:
                    px = cx - x + i; py = cy + y + j
                    _put_px_smart(s, px, py, color, alpha, use_blend); _bb_upd(bb, px, py)
                if full or bl:
                    px = cx - y + i; py = cy + x + j
                    _put_px_smart(s, px, py, color, alpha, use_blend); _bb_upd(bb, px, py)
        y += 1
        err += 1 + 2 * y
        if 2 * (err - x) + 1 > 0:
            x -= 1
            err += 1 - 2 * x


cdef void _fill_circle_quadrants(CPUbackend s, int cx, int cy, int r,
                                  uint32_t color, uint8_t alpha, bint use_blend,
                                  bint tl, bint tr, bint bl, bint br,
                                  _BB* bb) noexcept:
    cdef int dy, hw
    cdef long long r2 = <long long>r * r
    cdef long long dy2
    for dy in range(-r, r + 1):
        dy2 = <long long>dy * dy
        if dy2 > r2:
            continue
        hw = <int>sqrt(<double>(r2 - dy2))
        if dy < 0:
            if tl:
                _fill_rect_smart(s, cx - hw, cy + dy, hw + 1, 1,
                                  color, alpha, use_blend, bb)
            if tr:
                _fill_rect_smart(s, cx, cy + dy, hw + 1, 1,
                                  color, alpha, use_blend, bb)
        elif dy > 0:
            if bl:
                _fill_rect_smart(s, cx - hw, cy + dy, hw + 1, 1,
                                  color, alpha, use_blend, bb)
            if br:
                _fill_rect_smart(s, cx, cy + dy, hw + 1, 1,
                                  color, alpha, use_blend, bb)
        else:
            if tl or bl:
                _fill_rect_smart(s, cx - hw, cy, hw + 1, 1,
                                  color, alpha, use_blend, bb)
            if tr or br:
                _fill_rect_smart(s, cx, cy, hw + 1, 1,
                                  color, alpha, use_blend, bb)


cdef void _aa_circle_ring(CPUbackend s, int cx, int cy, double r,
                           uint32_t color, uint8_t alpha,
                           bint tl, bint tr, bint bl, bint br,
                           _BB* bb) noexcept:
    cdef int x0 = <int>floor(cx - r - 1)
    cdef int y0 = <int>floor(cy - r - 1)
    cdef int x1 = <int>ceil(cx + r + 1)
    cdef int y1 = <int>ceil(cy + r + 1)
    if x0 < 0: x0 = 0
    if y0 < 0: y0 = 0
    if x1 > s._w: x1 = s._w
    if y1 > s._h: y1 = s._h
    cdef int i, j
    cdef double dx, dy, dist, cov
    cdef bint full = tl and tr and bl and br
    for j in range(y0, y1):
        dy = j - cy
        for i in range(x0, x1):
            dx = i - cx
            if not full:
                if not _quadrant_allowed(<int>dx, <int>dy, tl, tr, bl, br):
                    continue
            dist = sqrt(dx * dx + dy * dy)
            cov = 1.0 - fabs(dist - r)
            if cov <= 0:
                continue
            if cov > 1.0:
                cov = 1.0
            _put_px_aa(s, i, j, color, alpha, <uint8_t>(cov * 255), bb)


cdef void _draw_circle_arc(CPUbackend s, int cx, int cy, int r,
                           double a0, double a1, int width,
                           uint32_t color, uint8_t alpha, bint use_blend,
                           _BB* bb) noexcept:
    if r <= 0 or width <= 0:
        return
    cdef double step = 1.0 / r
    if step > 0.1:
        step = 0.1
    cdef double a = a0 * M_PI / 180.0
    cdef double aend = a1 * M_PI / 180.0
    cdef int ri, px, py
    cdef double rv, ca, sa
    while a <= aend:
        ca = cos(a)
        sa = -sin(a)
        for ri in range(width):
            rv = r - ri
            if rv < 0:
                break
            px = <int>(cx + rv * ca)
            py = <int>(cy + rv * sa)
            _put_px_smart(s, px, py, color, alpha, use_blend)
            _bb_upd(bb, px, py)
        a += step


#  Публичный API

cpdef Rect line(CPUbackend surface, color, start_pos, end_pos, int width=1):
    """line(surface, color, start_pos, end_pos, width=1) -> Rect"""
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef _BB bb
    _bb_init(&bb)
    cdef int x0 = <int>start_pos[0], y0 = <int>start_pos[1]
    cdef int x1 = <int>end_pos[0], y1 = <int>end_pos[1]
    _draw_thick_line_full(surface, x0, y0, x1, y1, width, c, alpha, use_blend, &bb)
    return _bb_to_rect(&bb, x0, y0)


cpdef Rect lines(CPUbackend surface, color, closed, points, int width=1):
    """lines(surface, color, closed, points, width=1) -> Rect"""
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef _BB bb
    _bb_init(&bb)
    cdef int n = len(points)
    if n < 2:
        raise ValueError("len(points) < 2")
    cdef int i, x0, y0, x1, y1
    x0 = <int>points[0][0]; y0 = <int>points[0][1]
    for i in range(1, n):
        x1 = <int>points[i][0]; y1 = <int>points[i][1]
        _draw_thick_line_full(surface, x0, y0, x1, y1, width,
                              c, alpha, use_blend, &bb)
        x0 = x1; y0 = y1
    if closed and n > 1:
        x1 = <int>points[0][0]; y1 = <int>points[0][1]
        _draw_thick_line_full(surface, x0, y0, x1, y1, width,
                              c, alpha, use_blend, &bb)
    return _bb_to_rect(&bb, <int>points[0][0], <int>points[0][1])


cpdef Rect aaline(CPUbackend surface, color, start_pos, end_pos, int width=1):
    """aaline(surface, color, start_pos, end_pos, width=1) -> Rect"""
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef _BB bb
    _bb_init(&bb)
    cdef double x0 = <double>start_pos[0], y0 = <double>start_pos[1]
    cdef double x1 = <double>end_pos[0], y1 = <double>end_pos[1]
    cdef int w = <int>width

    cdef int half
    cdef int i, ox, oy
    cdef bint steep

    if w < 1:
        return _bb_to_rect(&bb, <int>x0, <int>y0)
    if w == 1:
        _wu_line(surface, c, alpha, x0, y0, x1, y1, &bb)
    else:
        half = w // 2
        steep = fabs(y1 - y0) > fabs(x1 - x0)
        for i in range(-half, w - half):
            if steep:
                ox = i; oy = 0
            else:
                ox = 0; oy = i
            _wu_line(surface, c, alpha, x0 + ox, y0 + oy,
                     x1 + ox, y1 + oy, &bb)
    return _bb_to_rect(&bb, <int>x0, <int>y0)


cpdef Rect aalines(CPUbackend surface, color, closed, points):
    """aalines(surface, color, closed, points) -> Rect"""
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef _BB bb
    _bb_init(&bb)
    cdef int n = len(points)
    if n < 2:
        raise ValueError("len(points) < 2")
    cdef int i
    cdef double x0, y0, x1, y1
    x0 = <double>points[0][0]; y0 = <double>points[0][1]
    for i in range(1, n):
        x1 = <double>points[i][0]; y1 = <double>points[i][1]
        _wu_line(surface, c, alpha, x0, y0, x1, y1, &bb)
        x0 = x1; y0 = y1
    if closed and n > 1:
        x1 = <double>points[0][0]; y1 = <double>points[0][1]
        _wu_line(surface, c, alpha, x0, y0, x1, y1, &bb)
    return _bb_to_rect(&bb, <int>points[0][0], <int>points[0][1])


cpdef Rect rect(CPUbackend surface, color, rect, int width=0,
         int border_radius=-1,
         int border_top_left_radius=-1,
         int border_top_right_radius=-1,
         int border_bottom_left_radius=-1,
         int border_bottom_right_radius=-1):
    """rect(surface, color, rect, width=0, border_radius=-1, ...) -> Rect"""
    cdef int rx, ry, rw, rh
    if isinstance(rect, (tuple, list)):
        rx = <int>rect[0]; ry = <int>rect[1]
        rw = <int>rect[2]; rh = <int>rect[3]
    else:
        rx = rect.x; ry = rect.y; rw = rect.w; rh = rect.h

    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)

    cdef _BB bb
    _bb_init(&bb)
    cdef int w = <int>width
    if w < 0 or rw <= 0 or rh <= 0:
        return _bb_to_rect(&bb, rx, ry)

    cdef int br = <int>border_radius
    cdef int tl = <int>border_top_left_radius
    cdef int tr = <int>border_top_right_radius
    cdef int bl = <int>border_bottom_left_radius
    cdef int brr = <int>border_bottom_right_radius
    if tl < 0: tl = br
    if tr < 0: tr = br
    if bl < 0: bl = br
    if brr < 0: brr = br

    cdef int tw, th, maxr, cx, cy, r, dx, dy

    # без скруглений
    if br < 1 and tl < 1 and tr < 1 and bl < 1 and brr < 1:
        if w == 0:
            _fill_rect_smart(surface, rx, ry, rw, rh,
                              c, alpha, use_blend, &bb)
        else:
            tw = w if w < rw else rw
            th = w if w < rh else rh
            _fill_rect_smart(surface, rx, ry, rw, th, c, alpha, use_blend, &bb)
            _fill_rect_smart(surface, rx, ry + rh - th, rw, th, c, alpha, use_blend, &bb)
            _fill_rect_smart(surface, rx, ry + th, tw, rh - 2*th, c, alpha, use_blend, &bb)
            _fill_rect_smart(surface, rx + rw - tw, ry + th, tw, rh - 2*th, c, alpha, use_blend, &bb)
        return _bb_to_rect(&bb, rx, ry)

    # скруглённый
    maxr = rw // 2
    if rh // 2 < maxr: maxr = rh // 2
    if tl  > maxr: tl  = maxr
    if tr  > maxr: tr  = maxr
    if bl  > maxr: bl  = maxr
    if brr > maxr: brr = maxr

    if w == 0:
        _fill_rect_smart(surface, rx + tl, ry, rw - tl - tr, rh,
                          c, alpha, use_blend, &bb)
        _fill_rect_smart(surface, rx, ry + tl, tl, rh - tl - bl,
                          c, alpha, use_blend, &bb)
        _fill_rect_smart(surface, rx + rw - tr, ry + tr, tr, rh - tr - brr,
                          c, alpha, use_blend, &bb)

        # TL
        r = tl; cx = rx + tl; cy = ry + tl
        for dy in range(-r, 0):
            for dx in range(-r, 0):
                if dx*dx + dy*dy <= r*r:
                    _put_px_smart(surface, cx + dx, cy + dy, c, alpha, use_blend)
                    _bb_upd(&bb, cx + dx, cy + dy)
        # TR
        r = tr; cx = rx + rw - tr; cy = ry + tr
        for dy in range(-r, 0):
            for dx in range(0, r):
                if dx*dx + dy*dy <= r*r:
                    _put_px_smart(surface, cx + dx, cy + dy, c, alpha, use_blend)
                    _bb_upd(&bb, cx + dx, cy + dy)
        # BL
        r = bl; cx = rx + bl; cy = ry + rh - bl
        for dy in range(0, r):
            for dx in range(-r, 0):
                if dx*dx + dy*dy <= r*r:
                    _put_px_smart(surface, cx + dx, cy + dy, c, alpha, use_blend)
                    _bb_upd(&bb, cx + dx, cy + dy)
        # BR
        r = brr; cx = rx + rw - brr; cy = ry + rh - brr
        for dy in range(0, r):
            for dx in range(0, r):
                if dx*dx + dy*dy <= r*r:
                    _put_px_smart(surface, cx + dx, cy + dy, c, alpha, use_blend)
                    _bb_upd(&bb, cx + dx, cy + dy)
    else:
        _fill_rect_smart(surface, rx + tl, ry, rw - tl - tr, w, c, alpha, use_blend, &bb)
        _fill_rect_smart(surface, rx + bl, ry + rh - w, rw - bl - brr, w, c, alpha, use_blend, &bb)
        _fill_rect_smart(surface, rx, ry + tl, w, rh - tl - bl, c, alpha, use_blend, &bb)
        _fill_rect_smart(surface, rx + rw - w, ry + tr, w, rh - tr - brr, c, alpha, use_blend, &bb)

        _draw_circle_arc(surface, rx + tl,         ry + tl,         tl,   90,  180, w, c, alpha, use_blend, &bb)
        _draw_circle_arc(surface, rx + rw - tr,    ry + tr,         tr,    0,   90, w, c, alpha, use_blend, &bb)
        _draw_circle_arc(surface, rx + bl,         ry + rh - bl,    bl,  180,  270, w, c, alpha, use_blend, &bb)
        _draw_circle_arc(surface, rx + rw - brr,   ry + rh - brr,   brr, 270,  360, w, c, alpha, use_blend, &bb)

    return _bb_to_rect(&bb, rx, ry)


cpdef Rect circle(CPUbackend surface, color, center, radius, int width=0,
           bint draw_top_right=False, bint draw_top_left=False,
           bint draw_bottom_left=False, bint draw_bottom_right=False):
    """circle(surface, color, center, radius, width=0, ...) -> Rect

    Quadrant flags: если все False — рисуется полная окружность (pygame-совместимо).
    Если хотя бы один True — рисуются только указанные квадранты.
    """
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef int cx = <int>center[0], cy = <int>center[1]
    cdef int r = <int>radius
    cdef _BB bb
    _bb_init(&bb)
    if r < 1:
        return _bb_to_rect(&bb, cx, cy)
    cdef int w = <int>width

    cdef bint tl = draw_top_left
    cdef bint tr = draw_top_right
    cdef bint bl = draw_bottom_left
    cdef bint br = draw_bottom_right
    if not (tl or tr or bl or br):
        tl = tr = bl = br = True

    if w == 0:
        _fill_circle_quadrants(surface, cx, cy, r, c, alpha, use_blend,
                               tl, tr, bl, br, &bb)
    else:
        _circle_outline_quadrants(surface, cx, cy, r, w, c, alpha, use_blend,
                                   tl, tr, bl, br, &bb)
    return _bb_to_rect(&bb, cx, cy)


cpdef Rect aacircle(CPUbackend surface, color, center, radius, int width=0,
             bint draw_top_right=False, bint draw_top_left=False,
             bint draw_bottom_left=False, bint draw_bottom_right=False):
    """aacircle(surface, color, center, radius, width=0, ...) -> Rect"""
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef int cx = <int>center[0], cy = <int>center[1]
    cdef double r = <double>radius
    cdef _BB bb
    _bb_init(&bb)
    if r < 1:
        return _bb_to_rect(&bb, cx, cy)

    cdef bint tl = draw_top_left
    cdef bint tr = draw_top_right
    cdef bint bl = draw_bottom_left
    cdef bint br = draw_bottom_right
    if not (tl or tr or bl or br):
        tl = tr = bl = br = True

    cdef int w = <int>width
    if w < 1:
        w = 1
    cdef int k
    cdef double rr
    for k in range(w):
        rr = r - k
        if rr < 1:
            break
        _aa_circle_ring(surface, cx, cy, rr, c, alpha, tl, tr, bl, br, &bb)
    return _bb_to_rect(&bb, cx, cy)


cpdef Rect ellipse(CPUbackend surface, color, rect, int width=0):
    """ellipse(surface, color, rect, width=0) -> Rect"""
    cdef int rx, ry, rw, rh
    if isinstance(rect, (tuple, list)):
        rx = <int>rect[0]; ry = <int>rect[1]
        rw = <int>rect[2]; rh = <int>rect[3]
    else:
        rx = rect.x; ry = rect.y; rw = rect.w; rh = rect.h
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef _BB bb
    _bb_init(&bb)
    cdef int w = <int>width
    if w < 0 or rw <= 0 or rh <= 0:
        return _bb_to_rect(&bb, rx, ry)
    cdef double cx = rx + rw * 0.5
    cdef double cy = ry + rh * 0.5
    cdef double ax = rw * 0.5
    cdef double ay = rh * 0.5
    cdef int steps = <int>(rw + rh)
    if steps < 64: steps = 64
    cdef int i, j, ix, iy, x1
    cdef double a, px, py, ca, sa, ax2, ay2

    if w == 0:
        # Filled ellipse: scanline
        for iy in range(ry, ry + rh):
            py = (iy + 0.5 - cy) / ay
            if py < -1.0 or py > 1.0: continue
            px = ax * sqrt(1.0 - py * py)
            ix = <int>floor(cx - px)
            x1 = <int>floor(cx + px)
            _fill_rect_smart(surface, ix, iy, x1 - ix, 1,
                              c, alpha, use_blend, &bb)
    else:
        # Outline: thick
        for i in range(steps):
            a = 2.0 * M_PI * i / steps
            ca = cos(a); sa = sin(a)
            for j in range(w):
                ax2 = ax - j
                ay2 = ay - j
                if ax2 <= 0 or ay2 <= 0: break
                ix = <int>(cx + ax2 * ca)
                iy = <int>(cy + ay2 * sa)
                _put_px_smart(surface, ix, iy, c, alpha, use_blend)
                _bb_upd(&bb, ix, iy)
    return _bb_to_rect(&bb, rx, ry)


cpdef Rect arc(CPUbackend surface, color, rect, start_angle, stop_angle, int width=1):
    """arc(surface, color, rect, start_angle, stop_angle, width=1) -> Rect"""
    cdef int rx, ry, rw, rh
    if isinstance(rect, (tuple, list)):
        rx = <int>rect[0]; ry = <int>rect[1]
        rw = <int>rect[2]; rh = <int>rect[3]
    else:
        rx = rect.x; ry = rect.y; rw = rect.w; rh = rect.h
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef _BB bb
    _bb_init(&bb)
    cdef int w = <int>width
    if w <= 0 or rw <= 0 or rh <= 0:
        return _bb_to_rect(&bb, rx, ry)
    cdef double cx = rx + rw * 0.5
    cdef double cy = ry + rh * 0.5
    cdef double ax = rw * 0.5
    cdef double ay = rh * 0.5
    cdef double a0 = <double>start_angle
    cdef double a1 = <double>stop_angle
    if a0 > a1:
        a1 += 2.0 * M_PI
    if a0 == a1:
        return _bb_to_rect(&bb, rx, ry)
    cdef int steps = <int>(rw + rh)
    if steps < 64: steps = 64
    cdef int i, j, ix, iy
    cdef double a, ca, sa, ax2, ay2
    for i in range(steps + 1):
        a = a0 + (a1 - a0) * i / steps
        ca = cos(a); sa = sin(a)
        for j in range(w):
            ax2 = ax - j
            ay2 = ay - j
            if ax2 <= 0 or ay2 <= 0: break
            ix = <int>(cx + ax2 * ca)
            iy = <int>(cy + ay2 * sa)
            _put_px_smart(surface, ix, iy, c, alpha, use_blend)
            _bb_upd(&bb, ix, iy)
    return _bb_to_rect(&bb, rx, ry)


cpdef Rect polygon(CPUbackend surface, color, points, int width=0):
    """polygon(surface, color, points, width=0) -> Rect"""
    cdef int n = len(points)
    if n < 3:
        raise ValueError("len(points) < 3")
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef _BB bb
    _bb_init(&bb)
    cdef int w = <int>width
    if w < 0:
        return _bb_to_rect(&bb, <int>points[0][0], <int>points[0][1])

    cdef int i, j, k, x0, y0, x1, y1
    cdef int miny = 0x7fffffff, maxy = -1
    cdef int y, cnt, xint
    cdef int* xs = NULL
    cdef int contour_w

    if w == 0:
        # Filled: scanline (без отдельного контура)
        for i in range(n):
            y0 = <int>points[i][1]
            if y0 < miny: miny = y0
            if y0 > maxy: maxy = y0
        if miny < 0: miny = 0
        if maxy >= surface._h: maxy = surface._h - 1
        xs = <int*>malloc(n * sizeof(int))
        if xs == NULL:
            return _bb_to_rect(&bb, <int>points[0][0], <int>points[0][1])
        for y in range(miny, maxy + 1):
            cnt = 0
            for i in range(n):
                x0 = <int>points[i][0]; y0 = <int>points[i][1]
                x1 = <int>points[(i + 1) % n][0]
                y1 = <int>points[(i + 1) % n][1]
                if (y0 <= y < y1) or (y1 <= y < y0):
                    xint = x0 + (y - y0) * (x1 - x0) // (y1 - y0)
                    xs[cnt] = xint; cnt += 1
            # сортировка вставками
            for k in range(1, cnt):
                xint = xs[k]
                j = k - 1
                while j >= 0 and xs[j] > xint:
                    xs[j + 1] = xs[j]; j -= 1
                xs[j + 1] = xint
            k = 0
            while k + 1 < cnt:
                _fill_rect_smart(surface, xs[k], y, xs[k + 1] - xs[k] + 1, 1,
                                  c, alpha, use_blend, &bb)
                k += 2
        free(xs)
    else:
        # Outline: thick
        contour_w = w
        x0 = <int>points[0][0]; y0 = <int>points[0][1]
        for i in range(1, n):
            x1 = <int>points[i][0]; y1 = <int>points[i][1]
            _draw_thick_line_full(surface, x0, y0, x1, y1, contour_w,
                                  c, alpha, use_blend, &bb)
            x0 = x1; y0 = y1
        x1 = <int>points[0][0]; y1 = <int>points[0][1]
        _draw_thick_line_full(surface, x0, y0, x1, y1, contour_w,
                              c, alpha, use_blend, &bb)

    return _bb_to_rect(&bb, <int>points[0][0], <int>points[0][1])


cpdef Rect flood_fill(CPUbackend surface, color, start_pos):
    """flood_fill(surface, color, start_pos) -> Rect

    Note: flood_fill пишет цвет напрямую (без блендинга) — как в pygame.
    Alpha из color сохраняется в пиксель, если у surface есть Amask.
    """
    cdef uint32_t c
    cdef uint8_t alpha
    cdef bint use_blend
    _get_color(surface, color, &c, &alpha, &use_blend)
    cdef int sx = <int>start_pos[0], sy = <int>start_pos[1]
    cdef _BB bb
    _bb_init(&bb)
    if not (0 <= sx < surface._w and 0 <= sy < surface._h):
        return _bb_to_rect(&bb, sx, sy)

    cdef uint32_t old = surface._px[sy * surface._pitch_u32 + sx]
    if old == c:
        return _bb_to_rect(&bb, sx, sy)

    cdef int w = surface._w
    cdef int h = surface._h
    cdef int pitch = surface._pitch_u32
    cdef uint32_t* px = surface._px

    cdef int cap = w * h
    if cap > (1 << 20): cap = 1 << 20
    cdef int* stack = <int*>malloc(cap * 2 * sizeof(int))
    if stack == NULL:
        return _bb_to_rect(&bb, sx, sy)
    cdef int sp = 0
    stack[0] = sx; stack[1] = sy; sp = 1

    cdef int x, y, xl, xr, i
    cdef int* newstack
    while sp > 0:
        sp -= 1
        x = stack[sp * 2]; y = stack[sp * 2 + 1]
        if px[y * pitch + x] != old:
            continue
        xl = x
        while xl > 0 and px[y * pitch + xl - 1] == old:
            xl -= 1
        xr = x
        while xr < w - 1 and px[y * pitch + xr + 1] == old:
            xr += 1
        for i in range(xl, xr + 1):
            px[y * pitch + i] = c
        _bb_upd(&bb, xl, y)
        _bb_upd(&bb, xr, y)
        if y > 0:
            for i in range(xl, xr + 1):
                if px[(y - 1) * pitch + i] == old:
                    if sp >= cap:
                        cap *= 2
                        newstack = <int*>realloc(stack, cap * 2 * sizeof(int))
                        if newstack == NULL:
                            free(stack)
                            return _bb_to_rect(&bb, sx, sy)
                        stack = newstack
                    stack[sp * 2] = i; stack[sp * 2 + 1] = y - 1; sp += 1
        if y < h - 1:
            for i in range(xl, xr + 1):
                if px[(y + 1) * pitch + i] == old:
                    if sp >= cap:
                        cap *= 2
                        newstack = <int*>realloc(stack, cap * 2 * sizeof(int))
                        if newstack == NULL:
                            free(stack)
                            return _bb_to_rect(&bb, sx, sy)
                        stack = newstack
                    stack[sp * 2] = i; stack[sp * 2 + 1] = y + 1; sp += 1

    free(stack)
    return _bb_to_rect(&bb, sx, sy)