# cython: language_level=3
# cython: boundscheck=False
# cython: wraparound=False

import zlib


cdef inline unsigned int _be32(const unsigned char* p):
    return (p[0] << 24) | (p[1] << 16) | (p[2] << 8) | p[3]


cdef inline unsigned int _be16(const unsigned char* p):
    return (p[0] << 8) | p[1]


cpdef tuple decode(bytes data):
    """
    Декодирует PNG -> (width, height, rgba_bytes).
    rgba_bytes: w*h*4 (RGBA, построчно).
    Поддерживает color_type 0/2/3/4/6, bit_depth 8, tRNS.
    """
    cdef Py_ssize_t n = len(data)
    if n < 8 or data[:8] != b'\x89PNG\r\n\x1a\n':
        raise ValueError("not PNG")

    cdef const unsigned char[::1] buf = data

    cdef Py_ssize_t pos = 8
    cdef int width = 0, height = 0
    cdef int bit_depth = 8
    cdef int color_type = 6
    cdef list palette = None
    cdef bytes trns = None
    cdef list idat = []

    cdef unsigned int ln
    cdef Py_ssize_t p

    while pos + 12 <= n:
        ln = _be32(&buf[pos])
        # IHDR
        if buf[pos + 4] == 0x49 and buf[pos + 5] == 0x48 and \
           buf[pos + 6] == 0x44 and buf[pos + 7] == 0x52:
            if pos + 8 + 13 > n:
                raise ValueError("PNG IHDR truncated")
            width      = <int>_be32(&buf[pos + 8])
            height     = <int>_be32(&buf[pos + 12])
            bit_depth  = buf[pos + 16]
            color_type = buf[pos + 17]
        # PLTE
        elif buf[pos + 4] == 0x50 and buf[pos + 5] == 0x4C and \
             buf[pos + 6] == 0x54 and buf[pos + 7] == 0x45:
            palette = []
            p = pos + 8
            while p + 2 < pos + 8 + ln:
                palette.append((buf[p], buf[p + 1], buf[p + 2]))
                p += 3
        # tRNS
        elif buf[pos + 4] == 0x74 and buf[pos + 5] == 0x52 and \
             buf[pos + 6] == 0x4E and buf[pos + 7] == 0x53:
            trns = data[pos + 8 : pos + 8 + ln]
        # IDAT
        elif buf[pos + 4] == 0x49 and buf[pos + 5] == 0x44 and \
             buf[pos + 6] == 0x41 and buf[pos + 7] == 0x54:
            idat.append(data[pos + 8 : pos + 8 + ln])
        # IEND
        elif buf[pos + 4] == 0x49 and buf[pos + 5] == 0x45 and \
             buf[pos + 6] == 0x4E and buf[pos + 7] == 0x44:
            break

        pos += 12 + ln

    if bit_depth != 8:
        raise ValueError(f"unsupported bit_depth={bit_depth}")

    cdef bytes raw = zlib.decompress(b''.join(idat))
    cdef Py_ssize_t raw_n = len(raw)
    cdef const unsigned char[::1] rbuf = raw

    cdef int channels
    if   color_type == 0: channels = 1
    elif color_type == 2: channels = 3
    elif color_type == 3: channels = 1
    elif color_type == 4: channels = 2
    elif color_type == 6: channels = 4
    else:
        raise ValueError(f"unsupported color_type={color_type}")

    cdef int bpp = channels
    cdef int stride = width * channels
    cdef Py_ssize_t expected = <Py_ssize_t>height * (stride + 1)
    if raw_n < expected:
        raise ValueError(f"PNG raw data truncated: have {raw_n}, need {expected}")

    cdef bytearray out = bytearray(<Py_ssize_t>stride * height)
    cdef unsigned char[::1] out_buf = out

    cdef Py_ssize_t cur_start, prev_start
    cdef bint has_prev
    cdef int x, y, ft, idx
    cdef int left, up, upleft, pred, pp, pa, pb, pc

    for y in range(height):
        cur_start = <Py_ssize_t>y * stride
        prev_start = cur_start - stride
        has_prev = (y > 0)

        ft = rbuf[y * (stride + 1)]
        p = y * (stride + 1) + 1
        for x in range(stride):
            out_buf[cur_start + x] = rbuf[p + x]

        if ft == 0:
            pass
        elif ft == 1:
            for x in range(bpp, stride):
                out_buf[cur_start + x] = (
                    out_buf[cur_start + x] +
                    out_buf[cur_start + x - bpp]
                ) & 0xFF
        elif ft == 2:
            if has_prev:
                for x in range(stride):
                    out_buf[cur_start + x] = (
                        out_buf[cur_start + x] +
                        out_buf[prev_start + x]
                    ) & 0xFF
        elif ft == 3:
            for x in range(stride):
                left = out_buf[cur_start + x - bpp] if x >= bpp else 0
                up   = out_buf[prev_start + x] if has_prev else 0
                out_buf[cur_start + x] = (
                    out_buf[cur_start + x] + ((left + up) >> 1)
                ) & 0xFF
        elif ft == 4:
            for x in range(stride):
                left   = out_buf[cur_start + x - bpp] if x >= bpp else 0
                up     = out_buf[prev_start + x] if has_prev else 0
                upleft = (out_buf[prev_start + x - bpp]
                          if (has_prev and x >= bpp) else 0)
                pp = left + up - upleft
                pa = abs(pp - left)
                pb = abs(pp - up)
                pc = abs(pp - upleft)
                if pa <= pb and pa <= pc:
                    pred = left
                elif pb <= pc:
                    pred = up
                else:
                    pred = upleft
                out_buf[cur_start + x] = (out_buf[cur_start + x] + pred) & 0xFF

    cdef Py_ssize_t n_pix = <Py_ssize_t>width * height
    if color_type == 6:
        return (width, height, bytes(out))

    cdef bytearray rgba = bytearray(n_pix * 4)
    cdef unsigned char[::1] rgba_buf = rgba
    cdef int rr, gg, bb, aa
    cdef int trns_gray = -1
    cdef int trns_r = -1, trns_g = -1, trns_b = -1
    cdef bytes trns_alpha = None
    cdef Py_ssize_t trns_len

    if trns is not None:
        if color_type == 0:
            if len(trns) >= 2:
                trns_gray = (trns[0] << 8) | trns[1]
        elif color_type == 2:
            if len(trns) >= 6:
                trns_r = (trns[0] << 8) | trns[1]
                trns_g = (trns[2] << 8) | trns[3]
                trns_b = (trns[4] << 8) | trns[5]
        elif color_type == 3:
            trns_alpha = trns

    if color_type == 2:
        for idx in range(<int>n_pix):
            rr = out_buf[idx * 3]
            gg = out_buf[idx * 3 + 1]
            bb = out_buf[idx * 3 + 2]
            rgba_buf[idx * 4]     = <unsigned char>rr
            rgba_buf[idx * 4 + 1] = <unsigned char>gg
            rgba_buf[idx * 4 + 2] = <unsigned char>bb
            if trns_r >= 0 and rr == trns_r and gg == trns_g and bb == trns_b:
                rgba_buf[idx * 4 + 3] = 0
            else:
                rgba_buf[idx * 4 + 3] = 255

    elif color_type == 0:
        for idx in range(<int>n_pix):
            pred = out_buf[idx]
            rgba_buf[idx * 4]     = <unsigned char>pred
            rgba_buf[idx * 4 + 1] = <unsigned char>pred
            rgba_buf[idx * 4 + 2] = <unsigned char>pred
            if trns_gray >= 0 and pred == trns_gray:
                rgba_buf[idx * 4 + 3] = 0
            else:
                rgba_buf[idx * 4 + 3] = 255

    elif color_type == 3:
        if palette is None:
            raise ValueError("palette PNG without PLTE")
        trns_len = len(trns_alpha) if trns_alpha is not None else 0
        for idx in range(<int>n_pix):
            pp = out_buf[idx]
            if pp < len(palette):
                rr, gg, bb = palette[pp]
                rgba_buf[idx * 4]     = <unsigned char>rr
                rgba_buf[idx * 4 + 1] = <unsigned char>gg
                rgba_buf[idx * 4 + 2] = <unsigned char>bb
            else:
                rgba_buf[idx * 4]     = 0
                rgba_buf[idx * 4 + 1] = 0
                rgba_buf[idx * 4 + 2] = 0
            if pp < trns_len:
                rgba_buf[idx * 4 + 3] = trns_alpha[pp]
            else:
                rgba_buf[idx * 4 + 3] = 255

    elif color_type == 4:
        for idx in range(<int>n_pix):
            pred = out_buf[idx * 2]
            aa   = out_buf[idx * 2 + 1]
            rgba_buf[idx * 4]     = <unsigned char>pred
            rgba_buf[idx * 4 + 1] = <unsigned char>pred
            rgba_buf[idx * 4 + 2] = <unsigned char>pred
            rgba_buf[idx * 4 + 3] = <unsigned char>aa

    return (width, height, bytes(rgba))