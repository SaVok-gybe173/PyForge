# cython: language_level=3

from .font cimport Font
from .table cimport glyph

cdef list  _quad_bezier(tuple p0, tuple p1, tuple p2, int steps=*)
cdef list  _contour_to_polygon(list points, int steps=*)
cdef list  _split_contours(glyph g)
cdef list  _to_pixels(list polygons, double scale,
                      double offset_x, double offset_y)
cdef bint  _point_in_polygons(double px, double py, list polygons)
cdef object _rasterize(list polygons, int width, int height,
                       tuple color, int ss=*)
cdef tuple _render_glyph_uncached(Font font, int glyph_id,
                                  int size_px, tuple color, int ss)
cdef void  _trim_cache()
cdef int   _get_advance(Font font, int glyph_id, int size_px) except -1

cdef tuple _finalize(list placements)
cdef int   _measure_chars(Font font, str text, int size_px, int tracking)
cdef list  _hard_break(Font font, str word, int size_px,
                       int max_width, int tracking)
cdef list  _wrap_text(Font font, str text, int size_px,
                      int max_width, int tracking)
cdef bint  _is_emoji_cp(int cp)
cdef bint  _is_emoji_modifier(int cp)

# модульные переменные кеша
cdef dict _glyph_cache
cdef int  _glyph_cache_limit
cdef list _glyph_cache_lru


# публичный API
cpdef tuple render_glyph(Font font, int glyph_id, int size_px,
                         tuple color, int ss=*)

cpdef tuple render_text(Font font, str text, int size_px, tuple color,
                        int ss=*, int tracking=*)

cpdef tuple render_text_mono(Font font, str text, int size_px, tuple color,
                             int cell_width=*, int ss=*, int tracking=*)

cpdef tuple render_text_wrapped(Font font, str text, int size_px, tuple color,
                                int max_width, int ss=*, int tracking=*,
                                int line_height=*)

cpdef tuple render_text_emoji(Font font, Font emoji_font, str text, int size_px,
                              tuple color, int ss=*, int tracking=*)

cpdef tuple measure_text(Font font, str text, int size_px, int tracking=*)

cpdef tuple measure_text_mono(Font font, str text, int size_px,
                              int cell_width=*, int tracking=*)