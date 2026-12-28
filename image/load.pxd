from .surface cimport Surface

cdef inline int _mode_channels(str mode) except -1

cpdef Surface from_bytes(bytes data, tuple size, str mode=*, bint flip_y=*)
cpdef bytes tobytes(surf, str mode=*, bint flip_y=*)