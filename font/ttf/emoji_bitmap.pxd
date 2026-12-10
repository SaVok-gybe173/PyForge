# cython: language_level=3

cpdef dict parse_cblc(bytes data)
cpdef tuple lookup_rgba(dict cblc, bytes cbdt, int glyph_id, int target_ppem)