# cython: language_level=3
# cython: boundscheck=False
# cython: cdivision=True
# cython: initializedcheck=False
# cython: nonecheck=False

# This module was created using AI.

from libc.math cimport ceil
from .font cimport Font
from .table cimport glyph, cmap
from ...easel.surface cimport Surface
from ...easel.surface import SRCALPHA
from .emoji_bitmap cimport parse_cblc as _parse_cblc, lookup_rgba as _lookup_rgba

cdef list _quad_bezier(tuple p0, tuple p1, tuple p2, int steps=16):
    cdef list result = []
    cdef int s
    cdef double t, mt
    for s in range(1, steps + 1):
        t = s / <double>steps
        mt = 1.0 - t
        result.append(( mt * mt * p0[0] + 2 * mt * t * p1[0] + t * t * p2[0], mt * mt * p0[1] + 2 * mt * t * p1[1] + t * t * p2[1],))
    return result


cdef list _contour_to_polygon(list points, int steps=16):
    if not points: return []

    start_idx = next((i for i, (_, _, on) in enumerate(points) if on), None)
    if start_idx is None:
        px = (points[-1][0] + points[0][0]) / 2
        py = (points[-1][1] + points[0][1]) / 2
        pts = [(px, py, True)] + list(points)
        start_idx = 0
    else:
        pts = list(points)

    ordered = pts[start_idx:] + pts[:start_idx]
    ordered.append(ordered[0])

    expanded = [ordered[0]]
    cdef int i
    for i in range(1, len(ordered)):
        p, prev = ordered[i], expanded[-1]
        if not prev[2] and not p[2]:
            expanded.append((
                (prev[0] + p[0]) / 2,
                (prev[1] + p[1]) / 2,
                True,
            ))
        expanded.append(p)

    cdef list polygon = []
    i = 0
    while i < len(expanded) - 1:
        p0 = expanded[i]
        p1 = expanded[i + 1]

        if p1[2]:
            polygon.append((p0[0], p0[1]))
            i += 1
        elif i + 2 < len(expanded):
            p2 = expanded[i + 2]
            polygon.append((p0[0], p0[1]))
            polygon.extend(_quad_bezier(p0, p1, p2, steps))
            i += 2
        else:
            i += 1

    if len(polygon) >= 2 and polygon[-1] == polygon[0]:
        polygon.pop()
    return polygon


cdef list _split_contours(glyph g):
    if g.endPtsOfContours is None:
        print(f"[SC] WARNING: endPtsOfContours is None, "
              f"numberOfContours={g.numberOfContours}")
        return []
    if g.xCoordinates is None or g.yCoordinates is None or g.flags is None:
        print(f"[SC] WARNING: coords/flags is None")
        return []

    cdef list contours = []
    cdef int prev_end = -1
    cdef list pts
    cdef int i, end
    for end in g.endPtsOfContours:
        pts = []
        for i in range(prev_end + 1, end + 1):
            pts.append((
                g.xCoordinates[i],
                g.yCoordinates[i],
                bool(g.flags[i] & 0x01),
            ))
        contours.append(pts)
        prev_end = end
    return contours


cdef list _to_pixels(list polygons, double scale,
                     double offset_x, double offset_y):
    return [
        [
            (x * scale + offset_x, -y * scale + offset_y)
            for (x, y) in poly
        ]
        for poly in polygons
    ]


# supersampling

cdef bint _point_in_polygons(double px, double py, list polygons):
    cdef int winding = 0
    cdef int n, i
    cdef double x1, y1, x2, y2, xint
    for poly in polygons:
        n = len(poly)
        for i in range(n):
            x1, y1 = poly[i]
            x2, y2 = poly[(i + 1) % n]
            if y1 <= py < y2:               # ребро вверх
                xint = x1 + (py - y1) * (x2 - x1) / (y2 - y1)
                if px < xint:
                    winding += 1
            elif y2 <= py < y1:             # ребро вниз
                xint = x1 + (py - y1) * (x2 - x1) / (y2 - y1)
                if px < xint:
                    winding -= 1
    return winding != 0


cdef object _rasterize(list polygons, int width, int height,
                       tuple color, int ss=4):
    cdef object surf = Surface((width, height), flags=SRCALPHA)
    surf.fill((0, 0, 0, 0))

    cdef int r, g, b, base_a
    cdef int clen = len(color)
    if clen == 4:
        r = color[0]; g = color[1]; b = color[2]; base_a = color[3]
    elif clen == 3:
        r = color[0]; g = color[1]; b = color[2]; base_a = 255
    else:
        raise ValueError(f"color must be (r,g,b) or (r,g,b,a), got len={clen}")

    cdef double step = 1.0 / ss
    cdef int total = ss * ss
    cdef int py, px, sy, sx, hits, alpha
    cdef double fx, fy

    for py in range(height):
        for px in range(width):
            hits = 0
            for sy in range(ss):
                for sx in range(ss):
                    fx = px + (sx + 0.5) * step
                    fy = py + (sy + 0.5) * step
                    if _point_in_polygons(fx, fy, polygons):
                        hits += 1
            if hits:
                alpha = <int>(base_a * hits / total)
                surf.set_at((px, py), (r, g, b, alpha))

    return surf


# Низкоуровневый рендер одного глифа

cdef list _extract_all_contours(Font font, int glyph_id, list stack):
    if glyph_id < 0 or glyph_id >= len(font._glyf.glyphs):
        return []
    if glyph_id in stack:
        return []

    cdef glyph g = font._glyf.glyphs[glyph_id]
    if g is None:
        return []

    cdef list result = []
    cdef tuple comp
    cdef int comp_gid, a1, a2, flags
    cdef list matrix
    cdef double a, b, c, d, dx, dy
    cdef bint use_xy
    cdef list sub_contours
    cdef list sub
    cdef list new_contour
    cdef double x, y
    cdef tuple pt

    if g.numberOfContours < 0:
        if g.endPtsOfContours is None:
            return []

        stack.append(glyph_id)

        for comp in g.endPtsOfContours:
            comp_gid, flags, a1, a2, matrix = comp
            use_xy = bool(flags & 0x0002)
            if use_xy:
                dx = a1; dy = a2
            else:
                dx = 0.0; dy = 0.0

            a, b, c, d = matrix[0], matrix[1], matrix[2], matrix[3]
            sub_contours = _extract_all_contours(font, comp_gid, stack)
            for sub in sub_contours:
                new_contour = []
                for pt in sub:
                    x = pt[0]; y = pt[1]
                    new_contour.append((a * x + c * y + dx, b * x + d * y + dy, pt[2], ))
                result.append(new_contour)

        stack.pop()
        return result

    if (g.endPtsOfContours is None or g.xCoordinates is None or g.yCoordinates is None or g.flags is None):
        return []
    return _split_contours(g)

cdef tuple _render_glyph_uncached(Font font, int glyph_id, int size_px,
                                  tuple color, int ss):
    if font._glyf is None or font._loca is None:
        return ()
    if glyph_id < 0 or glyph_id >= len(font._glyf.glyphs):
        return ()

    cdef glyph g = font._glyf.glyphs[glyph_id]
    if g is None:
        return ()

    cdef list contours = _extract_all_contours(font, glyph_id, [])
    if not contours:
        return ()

    cdef list polygons = []
    cdef list poly
    cdef list c
    for c in contours:
        poly = _contour_to_polygon(c)
        if len(poly) >= 3:
            polygons.append(poly)
    if not polygons:
        return ()

    cdef float scale = <float>size_px / <float>font._head.unitsPerEm
    cdef int x_min = 0, x_max = 0, y_min = 0, y_max = 0
    cdef int j, xx, yy
    cdef bint first_pt = True
    cdef list cont
    cdef tuple pt
    for cont in contours:
        for pt in cont:
            xx = <int>pt[0]
            yy = <int>pt[1]
            if first_pt:
                x_min = x_max = xx
                y_min = y_max = yy
                first_pt = False
            else:
                if xx < x_min: x_min = xx
                if xx > x_max: x_max = xx
                if yy < y_min: y_min = yy
                if yy > y_max: y_max = yy
    if first_pt:
        return ()

    cdef int width  = <int>(ceil((x_max - x_min) * scale) + 2)
    cdef int height = <int>(ceil((y_max - y_min) * scale) + 2)

    cdef float offset_x = <float>(-x_min * scale + 1)
    cdef float offset_y = <float>(y_max * scale + 1)

    cdef list polygons_px = _to_pixels(polygons, scale, offset_x, offset_y)

    cdef object surface = _rasterize(polygons_px, width, height, color, ss)
    return (surface, offset_x, offset_y)


cdef tuple _finalize(list placements):
    """placements: list[(Surface, gx, gy)] в абсолютных координатах."""
    cdef int min_x = 0, min_y = 0, max_x = 0, max_y = 0
    cdef bint first = True
    cdef object surf
    cdef int gx, gy, w, h

    for (surf, gx, gy) in placements:
        w = surf.width; h = surf.height
        if first:
            min_x, min_y, max_x, max_y = gx, gy, gx + w, gy + h
            first = False
        else:
            if gx < min_x:       min_x = gx
            if gy < min_y:       min_y = gy
            if gx + w > max_x:   max_x = gx + w
            if gy + h > max_y:   max_y = gy + h
    if first:
        return (None, 0)

    cdef int surf_w = max_x - min_x
    cdef int surf_h = max_y - min_y
    cdef object out = Surface((surf_w, surf_h), flags=SRCALPHA)
    out.fill((0, 0, 0, 0))

    cdef int px, py, gx_px, gy_px, s_w, s_h
    cdef tuple pix
    for (surf, gx, gy) in placements:
        gx_px = gx - min_x
        gy_px = gy - min_y
        s_w = surf.width; s_h = surf.height
        for py in range(s_h):
            for px in range(s_w):
                pix = surf.get_at((px, py))
                if pix[3]:
                    out.set_at((gx_px + px, gy_px + py), pix)
    return (out, -min_y)


cdef int _measure_chars(Font font, str text, int size_px, int tracking):
    cdef int w = 0, i, adv
    for i in range(len(text)):
        adv = _get_advance(font, font._cmap.lookup(ord(text[i])), size_px)
        w += adv
        if i > 0:
            w += tracking
    return w


cdef list _hard_break(Font font, str word, int size_px,
                      int max_width, int tracking):
    cdef list pieces = []
    cdef str cur = ""
    cdef int cur_w = 0, adv, i
    for i in range(len(word)):
        adv = _get_advance(font, font._cmap.lookup(ord(word[i])), size_px)
        if cur:
            adv += tracking
        if cur and cur_w + adv > max_width:
            pieces.append(cur)
            cur = word[i]
            cur_w = _get_advance(font, font._cmap.lookup(ord(word[i])), size_px)
        else:
            cur += word[i]
            cur_w += adv
    if cur:
        pieces.append(cur)
    if not pieces:
        pieces = [""]
    return pieces


cdef list _wrap_text(Font font, str text, int size_px,
                     int max_width, int tracking):
    if max_width <= 0:
        return [text]
    cdef list lines = []
    cdef list cur = []
    cdef int cur_w = 0, word_w, sep_w
    cdef int space_adv = _get_advance(font, font._cmap.lookup(0x20), size_px)
    cdef list pieces
    cdef str word, p
    for word in text.split(" "):
        word_w = _measure_chars(font, word, size_px, tracking)
        if not cur:
            if word_w > max_width:
                pieces = _hard_break(font, word, size_px, max_width, tracking)
                for p in pieces[:-1]:
                    lines.append(p)
                cur = [pieces[-1]]
                cur_w = _measure_chars(font, pieces[-1], size_px, tracking)
            else:
                cur = [word]; cur_w = word_w
        else:
            sep_w = space_adv + tracking
            if cur_w + sep_w + word_w <= max_width:
                cur.append(word); cur_w += sep_w + word_w
            else:
                lines.append(" ".join(cur))
                if word_w > max_width:
                    pieces = _hard_break(font, word, size_px, max_width, tracking)
                    for p in pieces[:-1]:
                        lines.append(p)
                    cur = [pieces[-1]]
                    cur_w = _measure_chars(font, pieces[-1], size_px, tracking)
                else:
                    cur = [word]; cur_w = word_w
    if cur:
        lines.append(" ".join(cur))
    if not lines:
        lines = [""]
    return lines


cdef bint _is_emoji_cp(int cp):
    return (
        (0x1F000 <= cp <= 0x1F02F) or (0x1F0A0 <= cp <= 0x1F0FF) or
        (0x1F300 <= cp <= 0x1F5FF) or (0x1F600 <= cp <= 0x1F64F) or
        (0x1F680 <= cp <= 0x1F6FF) or (0x1F700 <= cp <= 0x1F77F) or
        (0x1F780 <= cp <= 0x1F7FF) or (0x1F900 <= cp <= 0x1F9FF) or
        (0x1FA00 <= cp <= 0x1FA6F) or (0x1FA70 <= cp <= 0x1FAFF) or
        (0x2600  <= cp <= 0x27BF)  or (0x1F1E6 <= cp <= 0x1F1FF)
    )


cdef bint _is_emoji_modifier(int cp):
    return (
        (0x1F3FB <= cp <= 0x1F3FF) or (cp == 0x200D) or
        (cp == 0x20E3) or (0xFE00 <= cp <= 0xFE0F)
    )

cdef object _rgba_to_surface(int w, int h, bytes rgba):
    cdef object s = Surface((w, h), flags=SRCALPHA)
    s.fill((0, 0, 0, 0))
    cdef int x, y, idx
    for y in range(h):
        for x in range(w):
            idx = (y * w + x) * 4
            s.set_at((x, y), (rgba[idx], rgba[idx+1], rgba[idx+2], rgba[idx+3]))
    return s


cdef tuple _render_bitmap_glyph(Font font, int glyph_id, int size_px):
    """
    Рендер bitmap-глифа (CBDT/CBLC) без кеша.
    Возвращает (Surface, bearing_x, bearing_y) или ().
    """
    if font._cblc_bytes is None or font._cbdt_bytes is None:
        return ()

    cdef dict cblc = _parse_cblc(font._cblc_bytes)
    cdef tuple hit = _lookup_rgba(cblc, font._cbdt_bytes, glyph_id, size_px)

    # lookup_rgba возвращает () при промахе
    if len(hit) != 6:
        return ()

    cdef long long w_ll    = hit[0]
    cdef long long h_ll    = hit[1]
    cdef bytes   rgba      = hit[2]
    cdef long long bx_ll   = hit[3]
    cdef long long by_ll   = hit[4]
    cdef long long ppem_ll = hit[5]

    # валидация битого PNG
    if w_ll <= 0 or w_ll > 8192 or h_ll <= 0 or h_ll > 8192:
        return ()
    if len(rgba) != w_ll * h_ll * 4:
        return ()
    if ppem_ll <= 0 or ppem_ll > 1024:
        ppem_ll = size_px

    cdef int w    = <int>w_ll
    cdef int h    = <int>h_ll
    cdef int bx   = <int>bx_ll
    cdef int by   = <int>by_ll
    cdef int ppem = <int>ppem_ll
    cdef int nw, nh
    cdef int px, py
    cdef double sx, sy

    cdef object src = _rgba_to_surface(w, h, rgba)

    cdef object final = src
    if ppem != size_px and ppem > 0:
        nw = <int>(w * size_px / <double>ppem)
        nh = <int>(h * size_px / <double>ppem)
        if nw > 0 and nh > 0:
            final = Surface((nw, nh), flags=SRCALPHA)
            final.fill((0, 0, 0, 0))
            sx = w / <double>nw
            sy = h / <double>nh
            for py in range(nh):
                for px in range(nw):
                    final.set_at((px, py), src.get_at(
                        (<int>(px * sx), <int>(py * sy))
                    ))
            bx = <int>(bx * size_px / <double>ppem)
            by = <int>(by * size_px / <double>ppem)

    return (final, <float>bx, <float>by)

# LRU кеш отрендеренных глифов

cdef dict _glyph_cache = {}
cdef int  _glyph_cache_limit = 2048
cdef list _glyph_cache_lru = []


def clear_glyph_cache():
    """Полностью очистить кеш отрендеренных глифов."""
    _glyph_cache.clear()
    del _glyph_cache_lru[:]


def set_glyph_cache_limit(int limit):
    """Установить максимальное число кешируемых глифов."""
    global _glyph_cache_limit
    _glyph_cache_limit = limit if limit > 0 else 1
    _trim_cache()


cdef void _trim_cache():
    cdef int excess = len(_glyph_cache) - _glyph_cache_limit
    cdef tuple key
    while excess > 0 and _glyph_cache_lru:
        key = _glyph_cache_lru.pop(0)
        _glyph_cache.pop(key, None)
        excess -= 1



cpdef tuple render_glyph(Font font, int glyph_id, int size_px,
                         tuple color, int ss=4):
    """
    Отрендерить глиф с кешированием.
    Возвращает (Surface, offset_x, offset_y) или () для пустого глифа.
    """
    cdef tuple key = (id(font), glyph_id, size_px, color, ss)
    cdef tuple cached = _glyph_cache.get(key)

    if cached is not None:
        try:
            _glyph_cache_lru.remove(key)
        except ValueError:
            pass
        _glyph_cache_lru.append(key)
        return cached

    cdef tuple result = _render_glyph_uncached(font, glyph_id, size_px, color, ss)

    if len(_glyph_cache) >= _glyph_cache_limit:
        _trim_cache()

    _glyph_cache[key] = result
    _glyph_cache_lru.append(key)
    return result


# Метрики и рендер строки

cdef int _get_advance(Font font, int glyph_id, int size_px) except -1:
    cdef object hmtx = font._hmtx
    if hmtx is None:
        return 0
    if font._head is None:
        return 0
    if glyph_id < 0 or glyph_id >= len(hmtx.advanceWidth):
        return 0
    return <int>ceil(hmtx.advanceWidth[glyph_id] * size_px / font._head.unitsPerEm)


cpdef tuple render_text(Font font, str text, int size_px, tuple color,
                        int ss=4, int tracking=0):
    """
    Отрендерить строку в единую Surface.
    Возвращает (Surface, baseline_y) либо (None, 0).
    """
    cdef list glyphs = []
    cdef int x = 0
    cdef int min_x = 0, min_y = 0, max_x = 0, max_y = 0
    cdef int i, gid, adv, w, h, gx, gy
    cdef tuple rendered
    cdef object surf
    cdef bint first = True

    cdef cmap char_map = font._cmap

    for i in range(len(text)):
        code = <int>ord(text[i])
        try:
            gid = char_map.lookup(code)
        except Exception:
            gid = 0
        if gid == 0 and text[i] != ' ':
            adv = _get_advance(font, 0, size_px)
            glyphs.append((0, x, None))
            x += adv
            if i < len(text) - 1:
                x += tracking
            continue

        rendered = render_glyph(font, gid, size_px, color, ss)
        adv = _get_advance(font, gid, size_px)

        if rendered:
            surf = rendered[0]
            gx = int(x - rendered[1])
            gy = int(-rendered[2])
            w = surf.width
            h = surf.height
            if first:
                min_x, min_y, max_x, max_y = gx, gy, gx + w, gy + h
                first = False
            else:
                if gx < min_x:         min_x = gx
                if gy < min_y:         min_y = gy
                if gx + w > max_x:     max_x = gx + w
                if gy + h > max_y:     max_y = gy + h

        glyphs.append((gid, x, rendered))
        x += adv
        if i < len(text) - 1:
            x += tracking

    if first:
        return (None, 0)

    cdef int surf_w = max_x - min_x
    cdef int surf_h = max_y - min_y
    cdef object out = Surface((surf_w, surf_h), flags=SRCALPHA)
    out.fill((0, 0, 0, 0))

    cdef int px, py, gx_px, gy_px, s_w, s_h
    cdef tuple pix
    for (gid, x, rendered) in glyphs:
        if not rendered:
            continue
        surf = rendered[0]
        gx_px = int(x - rendered[1]) - min_x
        gy_px = int(-rendered[2]) - min_y
        s_w = surf.width
        s_h = surf.height
        for py in range(s_h):
            for px in range(s_w):
                pix = surf.get_at((px, py))
                if pix[3]:
                    out.set_at((gx_px + px, gy_px + py), pix)

    return (out, -min_y)


cpdef tuple render_text_mono(Font font, str text, int size_px, tuple color,
                             int cell_width=0, int ss=4, int tracking=0):
    cdef int i, gid, adv, max_adv = 0
    cdef list gids = []
    cdef list advances = []
    for i in range(len(text)):
        gid = font._cmap.lookup(ord(text[i]))
        adv = _get_advance(font, gid, size_px)
        gids.append(gid); advances.append(adv)
        if adv > max_adv: max_adv = adv
    cdef int cell_w = cell_width if cell_width > 0 else max_adv
    cdef list placements = []
    cdef int x = 0, off
    cdef tuple rendered
    cdef object surf
    for i in range(len(text)):
        gid = gids[i]; adv = advances[i]
        rendered = render_glyph(font, gid, size_px, color, ss)
        if rendered:
            surf = rendered[0]
            off = (cell_w - adv) // 2
            placements.append((surf, x + off + int(rendered[1]),
                               int(-rendered[2])))
        x += cell_w + tracking
    return _finalize(placements)


cpdef tuple render_text_wrapped(Font font, str text, int size_px, tuple color,
                                int max_width, int ss=4, int tracking=0,
                                int line_height=0):
    cdef list lines = _wrap_text(font, text, size_px, max_width, tracking)
    cdef int lh = line_height
    if lh <= 0:
        lh = <int>ceil((font._hhea.ascender - font._hhea.descender)
                       * size_px / font._head.unitsPerEm)
        if lh <= 0: lh = size_px
    cdef list placements = []
    cdef int line_y = 0, i, j, gid, adv, x
    cdef tuple rendered
    cdef object surf
    cdef str line
    for i in range(len(lines)):
        line = lines[i]; x = 0
        for j in range(len(line)):
            gid = font._cmap.lookup(ord(line[j]))
            adv = _get_advance(font, gid, size_px)
            rendered = render_glyph(font, gid, size_px, color, ss)
            if rendered:
                surf = rendered[0]
                placements.append((surf, x + int(rendered[1]),
                                   line_y + int(-rendered[2])))
            x += adv + tracking
        line_y += lh
    cdef tuple res = _finalize(placements)
    return (res[0], res[1], lines)


cpdef tuple render_text_emoji(Font font, Font emoji_font, str text, int size_px,
                              tuple color, int ss=4, int tracking=0):
    cdef list placements = []
    cdef int i, cp, gid, x = 0, adv
    cdef Font src
    cdef tuple rendered, bitmap
    cdef object surf

    for i in range(len(text)):
        cp = ord(text[i])
        if _is_emoji_modifier(cp): continue

        rendered = ()
        adv = 0

        if emoji_font is not None and emoji_font._cblc_bytes is not None:
            gid = emoji_font._cmap.lookup(cp)
            if gid != 0:
                bitmap = _render_bitmap_glyph(emoji_font, gid, size_px)
                if bitmap:
                    surf = bitmap[0]
                    placements.append((
                        surf,
                        x + <int>bitmap[1],
                        <int>(-bitmap[2]),
                    ))
                    adv = _get_advance(emoji_font, gid, size_px)
                    x += adv + tracking
                    continue

        src = font
        gid = 0

        if emoji_font is not None:
            gid_e = emoji_font._cmap.lookup(cp)
            if gid_e != 0 and emoji_font._glyf is not None:
                src = emoji_font
                gid = gid_e

        if gid == 0:
            gid = font._cmap.lookup(cp)

        adv = _get_advance(src, gid, size_px)
        rendered = render_glyph(src, gid, size_px, color, ss)
        if rendered:
            surf = rendered[0]
            placements.append((
                surf,
                x + <int>rendered[1],
                <int>(-rendered[2]),
            ))
        x += adv + tracking

    return _finalize(placements)


cpdef tuple measure_text(Font font, str text, int size_px, int tracking=0):
    cdef int w = _measure_chars(font, text, size_px, tracking)
    cdef double scale = <double>size_px / font._head.unitsPerEm
    cdef int ascent  = <int>ceil( font._hhea.ascender * scale)
    cdef int descent = <int>ceil(-font._hhea.descender * scale)
    return (w, ascent + descent, ascent)


cpdef tuple measure_text_mono(Font font, str text, int size_px,
                              int cell_width=0, int tracking=0):
    cdef int i, gid, adv, max_adv = 0
    if cell_width <= 0:
        for i in range(len(text)):
            gid = font._cmap.lookup(ord(text[i]))
            adv = _get_advance(font, gid, size_px)
            if adv > max_adv: max_adv = adv
        cell_width = max_adv
    cdef int n = len(text)
    cdef int total_w = (cell_width * n + tracking * (n - 1)) if n > 0 else 0
    cdef double scale = <double>size_px / font._head.unitsPerEm
    cdef int ascent  = <int>ceil( font._hhea.ascender * scale)
    cdef int descent = <int>ceil(-font._hhea.descender * scale)
    return (total_w, ascent + descent, ascent)