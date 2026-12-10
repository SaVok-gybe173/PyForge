# cython: language_level=3
# cython: boundscheck=False
# cython: wraparound=False

from .png_decode cimport decode as _png_decode


cdef inline int _be16(const unsigned char* p):
    return (p[0] << 8) | p[1]


cdef inline unsigned int _be32(const unsigned char* p):
    return (p[0] << 24) | (p[1] << 16) | (p[2] << 8) | p[3]


cpdef dict parse_cblc(bytes data):
    """Парсит CBLC → {"version": int, "sizes": [ {...}, ... ]}"""
    cdef Py_ssize_t n = len(data)
    if n < 8:
        raise ValueError("CBLC too short")

    cdef const unsigned char[::1] buf = data

    cdef unsigned int version  = _be32(&buf[0])
    cdef unsigned int numSizes = _be32(&buf[4])
    cdef list sizes = []

    cdef Py_ssize_t base, o, hdr, p
    cdef unsigned int ista_off, its_size, n_ist
    cdef int start_g, end_g, ppem_x, ppem_y, bit_depth
    cdef int first_g, last_g, idx_fmt, img_fmt
    cdef unsigned int add_off, img_data_off
    cdef int nn, i, j, k
    cdef list offsets, subtables
    cdef dict sz, st

    for i in range(<int>numSizes):
        base = 8 + i * 48
        if base + 48 > n:
            break

        ista_off  = _be32(&buf[base])
        its_size  = _be32(&buf[base + 4])
        n_ist     = _be32(&buf[base + 8])
        start_g   = _be16(&buf[base + 40])
        end_g     = _be16(&buf[base + 42])
        ppem_x    = buf[base + 44]
        ppem_y    = buf[base + 45]
        bit_depth = buf[base + 46]

        subtables = []
        for j in range(<int>n_ist):
            o = ista_off + j * 8
            if o + 8 > n:
                break
            first_g = _be16(&buf[o])
            last_g  = _be16(&buf[o + 2])
            add_off = _be32(&buf[o + 4])

            hdr = ista_off + add_off
            if hdr + 8 > n:
                continue

            idx_fmt      = _be16(&buf[hdr])
            img_fmt      = _be16(&buf[hdr + 2])
            img_data_off = _be32(&buf[hdr + 4])

            nn = last_g - first_g + 1
            offsets = []
            if idx_fmt == 1:
                for k in range(nn + 1):
                    p = hdr + 8 + k * 4
                    if p + 4 > n:
                        break
                    offsets.append(_be32(&buf[p]))
            elif idx_fmt == 3:
                for k in range(nn + 1):
                    p = hdr + 8 + k * 2
                    if p + 2 > n:
                        break
                    offsets.append(_be16(&buf[p]))
            else:
                continue

            st = {
                "first": first_g,
                "last":  last_g,
                "imageFormat":    img_fmt,
                "imageDataOffset": img_data_off,
                "offsets":        offsets,
            }
            subtables.append(st)

        sz = {
            "startGlyphIndex": start_g,
            "endGlyphIndex":   end_g,
            "ppemX":     ppem_x,
            "ppemY":     ppem_y,
            "bitDepth":  bit_depth,
            "subtables": subtables,
        }
        sizes.append(sz)

    return {"version": version, "sizes": sizes}


cpdef tuple lookup_rgba(dict cblc, bytes cbdt, int glyph_id, int target_ppem):
    """
    Возвращает (w, h, rgba_bytes, bearing_x, bearing_y, strike_ppem)
    или () если глиф не найден.
    """
    cdef list sizes = cblc["sizes"]
    cdef dict best_sz = None
    cdef int best_diff = 0x7FFFFFFF
    cdef dict sz
    cdef int s_start, s_end, ppem_c, diff

    for sz in sizes:
        s_start = sz["startGlyphIndex"]
        s_end   = sz["endGlyphIndex"]
        if s_start <= glyph_id <= s_end:
            ppem_c = sz["ppemX"]
            diff = abs(ppem_c - target_ppem)
            if diff < best_diff:
                best_diff = diff
                best_sz = sz

    if best_sz is None:
        return ()

    cdef list subtables = best_sz["subtables"]
    cdef dict st
    cdef int st_first, st_last, st_fmt, i, bx, by, ppem
    cdef long long img_data_off, off, ln, end_off
    cdef list offsets
    cdef Py_ssize_t cbdt_n = len(cbdt)
    cdef bytes raw, png
    cdef tuple png_result
    cdef int w, h
    cdef bytes rgba
    cdef int b0, b1
    cdef Py_ssize_t png_idx

    cdef bytes PNG_SIG = b'\x89PNG\r\n\x1a\n'

    for st in subtables:
        st_first = st["first"]
        st_last  = st["last"]
        if st_first <= glyph_id <= st_last:
            i = glyph_id - st_first
            offsets = st["offsets"]
            if i + 1 >= len(offsets):
                return ()
            img_data_off = st["imageDataOffset"]
            off = img_data_off + offsets[i]
            ln  = offsets[i + 1] - offsets[i]
            end_off = off + ln
            if end_off > cbdt_n:
                return ()
            raw = cbdt[off:end_off]
            st_fmt = st["imageFormat"]

            bx = 0
            by = 0

            if st_fmt in (17, 18):

                if len(raw) < 5:
                    return ()
                b0 = raw[2]
                b1 = raw[3]
                bx = b0 - 256 if b0 >= 128 else b0
                by = b1 - 256 if b1 >= 128 else b1

                png_idx = raw.find(PNG_SIG)
                if png_idx < 0:
                    return ()
                png = raw[png_idx:]

            elif st_fmt == 19:
                png = raw

            else:
                return ()

            try:
                png_result = _png_decode(png)
            except Exception:
                return ()

            w = <int>png_result[0]
            h = <int>png_result[1]
            rgba = <bytes>png_result[2]
            ppem = best_sz["ppemX"]

            return (w, h, rgba, bx, by, ppem)

    return ()