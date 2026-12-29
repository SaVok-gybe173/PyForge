from libc.stdint cimport uint32_t, uint8_t
from libc.string cimport memcpy

from ..cpu.backend cimport CPUbackend

cdef inline int _mode_channels(str mode) except -1:
    """Сколько байт на пиксель в данном mode."""
    if mode == "RGBA" or mode == "BGRA":
        return 4
    if mode == "RGB" or mode == "BGR":
        return 3
    if mode == "L":
        return 1
    raise ValueError(f"unsupported mode {mode!r} (supported: RGBA, RGB, BGRA, BGR, L)")


cpdef Surface from_bytes(bytes data, tuple size, str mode="RGBA", bint flip_y=False):
    """Создать Surface из байтов в указанном формате.

    mode:
        "RGBA" — 4 байта (R, G, B, A) — как PIL Image.convert('RGBA').tobytes()
        "RGB"  — 3 байта (R, G, B)
        "BGRA" — 4 байта (B, G, R, A) — как OpenCV
        "BGR"  — 3 байта (B, G, R)   — как OpenCV
        "L"    — 1 байт (grayscale)

    size = (w, h). Возвращает Surface.
    """
    cdef CPUbackend cpu = CPUbackend(size)
    cdef int w = cpu._w
    cdef int h = cpu._h
    cdef int channels = _mode_channels(mode)
    cdef size_t row_bytes = <size_t>w * channels
    cdef size_t expected = row_bytes * h
    if len(data) != expected:
        raise ValueError(
            f"from_bytes: expected {expected} bytes for mode {mode!r} "
            f"size {size}, got {len(data)}"
        )

    cdef const char* src = data
    cdef int y0

    # Fast path: RGBA в памяти поверхности (SDL_PIXELFORMAT_RGBA32, LE)
    if (mode == "RGBA" and not flip_y
            and cpu._Rmask == 0x000000FF and cpu._Gmask == 0x0000FF00
            and cpu._Bmask == 0x00FF0000 and cpu._Amask == 0xFF000000):
        for y0 in range(h):
            memcpy(cpu._px + y0 * cpu._pitch_u32,
                   src + y0 * row_bytes, row_bytes)
        return Surface(cpu)

    cdef int x, y, sy
    cdef const char* srow
    cdef uint32_t* drow
    cdef uint8_t r, g, b, a, gray

    for y in range(h):
        sy = (h - 1 - y) if flip_y else y
        drow = cpu._px + y * cpu._pitch_u32
        srow = src + sy * row_bytes

        if mode == "RGBA":
            for x in range(w):
                r = <uint8_t>srow[x * 4 + 0]
                g = <uint8_t>srow[x * 4 + 1]
                b = <uint8_t>srow[x * 4 + 2]
                a = <uint8_t>srow[x * 4 + 3]
                drow[x] = ((<uint32_t>r << cpu._Rshift) & cpu._Rmask) | \
                          ((<uint32_t>g << cpu._Gshift) & cpu._Gmask) | \
                          ((<uint32_t>b << cpu._Bshift) & cpu._Bmask) | \
                          ((<uint32_t>a << cpu._Ashift) & cpu._Amask)
        elif mode == "RGB":
            for x in range(w):
                r = <uint8_t>srow[x * 3 + 0]
                g = <uint8_t>srow[x * 3 + 1]
                b = <uint8_t>srow[x * 3 + 2]
                drow[x] = ((<uint32_t>r << cpu._Rshift) & cpu._Rmask) | \
                          ((<uint32_t>g << cpu._Gshift) & cpu._Gmask) | \
                          ((<uint32_t>b << cpu._Bshift) & cpu._Bmask) | \
                          ((<uint32_t>255 << cpu._Ashift) & cpu._Amask)
        elif mode == "BGRA":
            for x in range(w):
                b = <uint8_t>srow[x * 4 + 0]
                g = <uint8_t>srow[x * 4 + 1]
                r = <uint8_t>srow[x * 4 + 2]
                a = <uint8_t>srow[x * 4 + 3]
                drow[x] = ((<uint32_t>r << cpu._Rshift) & cpu._Rmask) | \
                          ((<uint32_t>g << cpu._Gshift) & cpu._Gmask) | \
                          ((<uint32_t>b << cpu._Bshift) & cpu._Bmask) | \
                          ((<uint32_t>a << cpu._Ashift) & cpu._Amask)
        elif mode == "BGR":
            for x in range(w):
                b = <uint8_t>srow[x * 3 + 0]
                g = <uint8_t>srow[x * 3 + 1]
                r = <uint8_t>srow[x * 3 + 2]
                drow[x] = ((<uint32_t>r << cpu._Rshift) & cpu._Rmask) | \
                          ((<uint32_t>g << cpu._Gshift) & cpu._Gmask) | \
                          ((<uint32_t>b << cpu._Bshift) & cpu._Bmask) | \
                          ((<uint32_t>255 << cpu._Ashift) & cpu._Amask)
        elif mode == "L":
            for x in range(w):
                gray = <uint8_t>srow[x]
                drow[x] = ((<uint32_t>gray << cpu._Rshift) & cpu._Rmask) | \
                          ((<uint32_t>gray << cpu._Gshift) & cpu._Gmask) | \
                          ((<uint32_t>gray << cpu._Bshift) & cpu._Bmask) | \
                          ((<uint32_t>255 << cpu._Ashift) & cpu._Amask)

    return Surface(cpu)


cpdef bytes tobytes(surf, str mode="RGBA", bint flip_y=False):
    """Пиксели Surface как bytes в указанном формате.

    mode:
        "RGBA" — 4 байта (R, G, B, A) — совместимо с PIL.Image.frombytes
        "RGB"  — 3 байта (R, G, B)
        "BGRA" — 4 байта (B, G, R, A) — для OpenCV
        "BGR"  — 3 байта (B, G, R)
        "L"    — 1 байт (grayscale, формула ITU-R BT.601)

    Принимает Surface (или CPUbackend).
    """
    cdef CPUbackend cpu
    if isinstance(surf, Surface):
        cpu = (<Surface>surf)._cpu
    elif isinstance(surf, CPUbackend):
        cpu = <CPUbackend>surf
    else:
        raise TypeError(
            f"tobytes: expected Surface or CPUbackend, got {type(surf).__name__}"
        )
    cpu._check()

    cdef int w = cpu._w
    cdef int h = cpu._h
    cdef int channels = _mode_channels(mode)
    cdef size_t row_bytes = <size_t>w * channels
    cdef bytearray buf = bytearray(row_bytes * h)
    cdef char* dst = buf

    cdef int x, y, dy
    cdef uint32_t* srow
    cdef char* drow
    cdef uint32_t p
    cdef uint8_t r, g, b, a, gray

    for y in range(h):
        dy = (h - 1 - y) if flip_y else y
        drow = dst + dy * row_bytes
        srow = cpu._px + y * cpu._pitch_u32

        if mode == "RGBA":
            for x in range(w):
                p = srow[x]
                r = <uint8_t>((p & cpu._Rmask) >> cpu._Rshift)
                g = <uint8_t>((p & cpu._Gmask) >> cpu._Gshift)
                b = <uint8_t>((p & cpu._Bmask) >> cpu._Bshift)
                a = <uint8_t>((p & cpu._Amask) >> cpu._Ashift) if cpu._Amask else 255
                drow[x * 4 + 0] = r
                drow[x * 4 + 1] = g
                drow[x * 4 + 2] = b
                drow[x * 4 + 3] = a
        elif mode == "RGB":
            for x in range(w):
                p = srow[x]
                r = <uint8_t>((p & cpu._Rmask) >> cpu._Rshift)
                g = <uint8_t>((p & cpu._Gmask) >> cpu._Gshift)
                b = <uint8_t>((p & cpu._Bmask) >> cpu._Bshift)
                drow[x * 3 + 0] = r
                drow[x * 3 + 1] = g
                drow[x * 3 + 2] = b
        elif mode == "BGRA":
            for x in range(w):
                p = srow[x]
                r = <uint8_t>((p & cpu._Rmask) >> cpu._Rshift)
                g = <uint8_t>((p & cpu._Gmask) >> cpu._Gshift)
                b = <uint8_t>((p & cpu._Bmask) >> cpu._Bshift)
                a = <uint8_t>((p & cpu._Amask) >> cpu._Ashift) if cpu._Amask else 255
                drow[x * 4 + 0] = b
                drow[x * 4 + 1] = g
                drow[x * 4 + 2] = r
                drow[x * 4 + 3] = a
        elif mode == "BGR":
            for x in range(w):
                p = srow[x]
                r = <uint8_t>((p & cpu._Rmask) >> cpu._Rshift)
                g = <uint8_t>((p & cpu._Gmask) >> cpu._Gshift)
                b = <uint8_t>((p & cpu._Bmask) >> cpu._Bshift)
                drow[x * 3 + 0] = b
                drow[x * 3 + 1] = g
                drow[x * 3 + 2] = r
        elif mode == "L":
            for x in range(w):
                p = srow[x]
                r = <uint8_t>((p & cpu._Rmask) >> cpu._Rshift)
                g = <uint8_t>((p & cpu._Gmask) >> cpu._Gshift)
                b = <uint8_t>((p & cpu._Bmask) >> cpu._Bshift)
                gray = <uint8_t>(0.299 * r + 0.587 * g + 0.114 * b)
                drow[x] = gray

    return bytes(buf)