from cython.cimports.cpython.mem import PyMem_Malloc, PyMem_Realloc, PyMem_Free
from libc.math cimport fabsf

cdef float SDL_FLT_EPSILON = 1.19209290e-07

cdef class SDL_Point:

    def __cinit__(self, x=0, y=0):
        self._point.x = <int>x
        self._point.y = <int>y

    @property
    def x(self):
        return self._point.x
    @x.setter
    def x(self, v):
        self._point.x = <int>v

    @property
    def y(self):
        return self._point.y
    @y.setter
    def y(self, v):
        self._point.y = <int>v

    def __repr__(self):
        return f"SDL_Point(x={self._point.x}, y={self._point.y})"

cdef class SDL_FPoint:

    def __cinit__(self, x=0.0, y=0.0):
        self._fpoint.x = <float>x
        self._fpoint.y = <float>y

    @property
    def x(self):
        return self._fpoint.x
    @x.setter
    def x(self, v):
        self._fpoint.x = <float>v

    @property
    def y(self):
        return self._fpoint.y
    @y.setter
    def y(self, v):
        self._fpoint.y = <float>v

    def __repr__(self):
        return f"SDL_FPoint(x={self._fpoint.x}, y={self._fpoint.y})"

cdef class SDL_Rect:

    def __cinit__(self, x=0, y=0, w=0, h=0):
        self._rect.x = <int>x
        self._rect.y = <int>y
        self._rect.w = <int>w
        self._rect.h = <int>h

    @property
    def x(self):
        return self._rect.x
    @x.setter
    def x(self, v):
        self._rect.x = <int>v

    @property
    def y(self):
        return self._rect.y
    @y.setter
    def y(self, v):
        self._rect.y = <int>v

    @property
    def w(self):
        return self._rect.w
    @w.setter
    def w(self, v):
        self._rect.w = <int>v

    @property
    def h(self):
        return self._rect.h
    @h.setter
    def h(self, v):
        self._rect.h = <int>v

    def __repr__(self):
        return f"SDL_Rect(x={self._rect.x}, y={self._rect.y}, w={self._rect.w}, h={self._rect.h})"

cdef class SDL_FRect:

    def __cinit__(self, x=0.0, y=0.0, w=0.0, h=0.0):
        self._frect.x = <float>x
        self._frect.y = <float>y
        self._frect.w = <float>w
        self._frect.h = <float>h

    @property
    def x(self):
        return self._frect.x
    @x.setter
    def x(self, v):
        self._frect.x = <float>v

    @property
    def y(self):
        return self._frect.y
    @y.setter
    def y(self, v):
        self._frect.y = <float>v

    @property
    def w(self):
        return self._frect.w
    @w.setter
    def w(self, v):
        self._frect.w = <float>v

    @property
    def h(self):
        return self._frect.h
    @h.setter
    def h(self, v):
        self._rect.h = <float>v

    def __repr__(self):
        return f"SDL_FRect(x={self._frect.x}, y={self._frect.y}, w={self._frect.w}, h={self._frect.h})"

cdef bint c_SDL_PointInRect(c_SDL_Point *p, c_SDL_Rect *r):

    return (p.x >= r.x) and (p.x < (r.x + r.w)) and \
           (p.y >= r.y) and (p.y < (r.y + r.h))

cpdef bint SDL_PointInRect(object p, object r):

    cdef int px, py, rx, ry, rw, rh

    if isinstance(p, SDL_Point):
        px = <int>(<SDL_Point>p)._point.x
        py = <int>(<SDL_Point>p)._point.y
    elif isinstance(p, (tuple, list)):
        px = <int>p[0]
        py = <int>p[1]
    else:
        px = p.x
        py = p.y

    if isinstance(r, SDL_Rect):
        rx = <int>(<SDL_Rect>r)._rect.x
        ry = <int>(<SDL_Rect>r)._rect.y
        rw = <int>(<SDL_Rect>r)._rect.w
        rh = <int>(<SDL_Rect>r)._rect.h
    else:
        rx = <int>r.x
        ry = <int>r.y
        rw = <int>r.w
        rh = <int>r.h

    return (px >= rx) and (px < rx + rw) and (py >= ry) and (py < ry + rh)

cdef bint c_SDL_RectEmpty(c_SDL_Rect *r):
    return (r == NULL) or (r.w <= 0) or (r.h <= 0)
 
cpdef bint SDL_RectEmpty(object r):
    if r is None: return True
    cdef int rx, ry, rw, rh
    if isinstance(r, SDL_Rect):
        rw = <int>(<SDL_Rect>r)._rect.w
        rh = <int>(<SDL_Rect>r)._rect.h
    else:
        rw = <int>r.w
        rh = <int>r.h
    return (rw <= 0) or (rh <= 0)

cdef bint c_SDL_RectEquals(c_SDL_Rect *a, c_SDL_Rect *b):
    return (a != NULL) and (b != NULL) and (a.x == b.x) and (a.y == b.y) and (a.w == b.w) and (a.h == b.h)

cpdef bint SDL_RectEquals(object a, object b):
    if a is None or b is None:
        return False
    if a is b:
        return True
        
    cdef int bx, by, bw, bh
    cdef int ax, ay, aw, ah

    if isinstance(a, SDL_Rect):
        ax = <int>(<SDL_Rect>a)._rect.x
        ay = <int>(<SDL_Rect>a)._rect.y
        aw = <int>(<SDL_Rect>a)._rect.w
        ah = <int>(<SDL_Rect>a)._rect.h
    else:
        ax = <int>a.x
        ay = <int>a.y
        aw = <int>a.w
        ah = <int>a.h
    
    if isinstance(b, SDL_Rect):
        bx = <int>(<SDL_Rect>b)._rect.x
        by = <int>(<SDL_Rect>b)._rect.y
        bw = <int>(<SDL_Rect>b)._rect.w
        bh = <int>(<SDL_Rect>b)._rect.h
    else:
        bx = <int>b.x
        by = <int>b.y
        bw = <int>b.w
        bh = <int>b.h

    return (a != None) and (b != None) and (ax == bx) and (ay == by) and (aw == bw) and (ah == bh)

cpdef bint SDL_HasIntersection(object a, object b):
    cdef c_SDL_Rect _a, _b

    if isinstance(a, SDL_Rect):
        _a.x = (<SDL_Rect>a)._rect.x
        _a.y = (<SDL_Rect>a)._rect.y
        _a.w = (<SDL_Rect>a)._rect.w
        _a.h = (<SDL_Rect>a)._rect.h
    else:
        _a.x = a.x
        _a.y = a.y
        _a.w = a.w
        _a.h = a.h

    if isinstance(b, SDL_Rect):
        _b.x = (<SDL_Rect>b)._rect.x
        _b.y = (<SDL_Rect>b)._rect.y
        _b.w = (<SDL_Rect>b)._rect.w
        _b.h = (<SDL_Rect>b)._rect.h
    else:
        _b.x = b.x
        _b.y = b.y
        _b.w = b.w
        _b.h = b.h

    return c_SDL_HasIntersection(&_a, &_b) != 0

cpdef tuple SDL_IntersectRect(object a, object b):

    cdef c_SDL_Rect _a, _b, _res
    cdef SDL_Rect out_rect

    if isinstance(a, SDL_Rect):
        _a.x = (<SDL_Rect>a)._rect.x
        _a.y = (<SDL_Rect>a)._rect.y
        _a.w = (<SDL_Rect>a)._rect.w
        _a.h = (<SDL_Rect>a)._rect.h
    else:
        _a.x = a.x; _a.y = a.y; _a.w = a.w; _a.h = a.h

    if isinstance(b, SDL_Rect):
        _b.x = (<SDL_Rect>b)._rect.x
        _b.y = (<SDL_Rect>b)._rect.y
        _b.w = (<SDL_Rect>b)._rect.w
        _b.h = (<SDL_Rect>b)._rect.h
    else:
        _b.x = b.x; _b.y = b.y; _b.w = b.w; _b.h = b.h

    _res.x = 0; _res.y = 0; _res.w = 0; _res.h = 0

    cdef bint has = c_SDL_IntersectRect(&_a, &_b, &_res) != 0

    out_rect = SDL_Rect(_res.x, _res.y, _res.w, _res.h)
    return (has, out_rect)

cpdef SDL_Rect SDL_UnionRect(object a, object b):
    cdef c_SDL_Rect _a, _b, _res
    cdef SDL_Rect out_rect

    if isinstance(a, SDL_Rect):
        _a.x = (<SDL_Rect>a)._rect.x
        _a.y = (<SDL_Rect>a)._rect.y
        _a.w = (<SDL_Rect>a)._rect.w
        _a.h = (<SDL_Rect>a)._rect.h
    else:
        _a.x = a.x; _a.y = a.y; _a.w = a.w; _a.h = a.h

    if isinstance(b, SDL_Rect):
        _b.x = (<SDL_Rect>b)._rect.x
        _b.y = (<SDL_Rect>b)._rect.y
        _b.w = (<SDL_Rect>b)._rect.w
        _b.h = (<SDL_Rect>b)._rect.h
    else:
        _b.x = b.x; _b.y = b.y; _b.w = b.w; _b.h = b.h

    _res.x = 0; _res.y = 0; _res.w = 0; _res.h = 0

    c_SDL_UnionRect(&_a, &_b, &_res)   # void, без проверки

    return SDL_Rect(_res.x, _res.y, _res.w, _res.h)

cpdef tuple SDL_EnclosePoints(list points, object clip=None):
    """Находит минимальный прямоугольник, охватывающий все точки.

    points : список SDL_Point / объектов с .x/.y
    clip   : SDL_Rect / объект с .x/.y/.w/.h, или None (без обрезки)
    Возвращает (ok: bool, result: SDL_Rect).
    ok=False — точки не помещаются (например, все вне clip).
    """
    cdef int n = len(points)
    cdef c_SDL_Point *c_points = NULL
    cdef c_SDL_Rect _clip, _res
    cdef c_SDL_Rect *p_clip = NULL
    cdef int i
    cdef bint ok

    if n == 0:
        return (False, SDL_Rect())

    # массив C-структур
    c_points = <c_SDL_Point *>PyMem_Malloc(n * sizeof(c_SDL_Point))
    if c_points == NULL:
        raise MemoryError()

    try:
        for i in range(n):
            pt = points[i]
            if isinstance(pt, SDL_Point):
                c_points[i].x = <int>(<SDL_Point>pt)._point.x
                c_points[i].y = <int>(<SDL_Point>pt)._point.y
            elif isinstance(pt, (tuple, list)):
                c_points[i].x = <int>pt[0]
                c_points[i].y = <int>pt[1]
            else:
                c_points[i].x = <int>pt.x
                c_points[i].y = <int>pt.y

        # опциональный clip
        if clip is not None:
            if isinstance(clip, SDL_Rect):
                _clip.x = (<SDL_Rect>clip)._rect.x
                _clip.y = (<SDL_Rect>clip)._rect.y
                _clip.w = (<SDL_Rect>clip)._rect.w
                _clip.h = (<SDL_Rect>clip)._rect.h
            else:
                _clip.x = clip.x; _clip.y = clip.y
                _clip.w = clip.w; _clip.h = clip.h
            p_clip = &_clip

        _res.x = 0; _res.y = 0; _res.w = 0; _res.h = 0
        ok = c_SDL_EnclosePoints(c_points, n, p_clip, &_res) != 0

        return (ok, SDL_Rect(_res.x, _res.y, _res.w, _res.h))

    finally:
        PyMem_Free(c_points)

cpdef tuple SDL_IntersectRectAndLine(object rect, int x1, int y1, int x2, int y2):
    """Пересечение прямоугольника и отрезка (x1,y1)-(x2,y2).

    Возвращает (intersects: bool, (x1, y1, x2, y2)).
    Если пересечение есть — возвращённые координаты — это **обрезанный**
    до прямоугольника отрезок (SDL меняет X1/Y1/X2/Y2).
    """
    cdef c_SDL_Rect _r
    cdef int _x1 = x1
    cdef int _y1 = y1
    cdef int _x2 = x2
    cdef int _y2 = y2
    cdef bint ok

    if isinstance(rect, SDL_Rect):
        _r.x = (<SDL_Rect>rect)._rect.x
        _r.y = (<SDL_Rect>rect)._rect.y
        _r.w = (<SDL_Rect>rect)._rect.w
        _r.h = (<SDL_Rect>rect)._rect.h
    else:
        _r.x = rect.x; _r.y = rect.y; _r.w = rect.w; _r.h = rect.h

    ok = c_SDL_IntersectRectAndLine(&_r, &_x1, &_y1, &_x2, &_y2) != 0
    return (ok, (_x1, _y1, _x2, _y2))


cdef bint c_SDL_PointInFRect(c_SDL_FPoint *p, c_SDL_FRect *r):
    return ((p.x >= r.x) and (p.x < (r.x + r.w)) and
            (p.y >= r.y) and (p.y < (r.y + r.h)))


cdef bint c_SDL_FRectEmpty(c_SDL_FRect *r):
    return (r == NULL) or (r.w <= 0.0) or (r.h <= 0.0)


cdef bint c_SDL_FRectEqualsEpsilon(c_SDL_FRect *a, c_SDL_FRect *b, float epsilon):
    if a == NULL or b == NULL:
        return False
    if a == b:
        return True
    return ((fabsf(a.x - b.x) <= epsilon) and
            (fabsf(a.y - b.y) <= epsilon) and
            (fabsf(a.w - b.w) <= epsilon) and
            (fabsf(a.h - b.h) <= epsilon))


cdef bint c_SDL_FRectEquals(c_SDL_FRect *a, c_SDL_FRect *b):
    return c_SDL_FRectEqualsEpsilon(a, b, SDL_FLT_EPSILON)


cpdef bint SDL_PointInFRect(object p, object r):
    cdef float px, py, rx, ry, rw, rh
    if isinstance(p, SDL_FPoint):
        px = <float>(<SDL_FPoint>p)._fpoint.x; py = <float>(<SDL_FPoint>p)._fpoint.y
    elif isinstance(p, (tuple, list)):
        px =  <float>p[0]
        py =  <float>p[1]
    else:
        px =  <float>p.x
        py =  <float>p.y

    if isinstance(r, SDL_FRect):
        rx = <float>(<SDL_FRect>r)._frect.x; ry = <float>(<SDL_FRect>r)._frect.y
        rw = <float>(<SDL_FRect>r)._frect.w; rh = <float>(<SDL_FRect>r)._frect.h
    else:
        rx = <float>r.x; ry = <float>r.y; rw = <float>r.w; rh = <float>r.h
    return (px >= rx) and (px < rx + rw) and (py >= ry) and (py < ry + rh)


cpdef bint SDL_FRectEmpty(object r):
    if r is None: return True
    cdef float w, h
    if isinstance(r, SDL_FRect):
        w = <float>(<SDL_FRect>r)._frect.w; h = <float>(<SDL_FRect>r)._frect.h
    else:
        w = <float>r.w; h = <float>r.h
    return (w <= 0.0) or (h <= 0.0)


cpdef bint SDL_FRectEqualsEpsilon(object a, object b, float epsilon):
    if a is None or b is None:
        return False
    if a is b:
        return True
    cdef c_SDL_FRect _a = c_SDL_FRect()
    cdef c_SDL_FRect _b = c_SDL_FRect()
    if isinstance(a, SDL_FRect):
        _a.x = <float>(<SDL_FRect>a)._frect.x; _a.y = <float>(<SDL_FRect>a)._frect.y
        _a.w = <float>(<SDL_FRect>a)._frect.w; _a.h = <float>(<SDL_FRect>a)._frect.h
    else:
        _a.x = <float>a.x; _a.y = <float>a.y; _a.w = <float>a.w; _a.h = <float>a.h
    if isinstance(b, SDL_FRect):
        _b.x = <float>(<SDL_FRect>b)._frect.x; _b.y = <float>(<SDL_FRect>b)._frect.y
        _b.w = <float>(<SDL_FRect>b)._frect.w; _b.h = <float>(<SDL_FRect>b)._frect.h
    else:
        _b.x = <float>b.x; _b.y = <float>b.y; _b.w = <float>b.w; _b.h = <float>b.h
    return c_SDL_FRectEqualsEpsilon(&_a, &_b, epsilon)


cpdef bint SDL_FRectEquals(object a, object b):
    return SDL_FRectEqualsEpsilon(a, b, SDL_FLT_EPSILON)

cpdef bint SDL_HasIntersectionF(object a, object b):
    cdef c_SDL_FRect _a = c_SDL_FRect()
    cdef c_SDL_FRect _b = c_SDL_FRect()
    if isinstance(a, SDL_FRect):
        _a.x = <float>(<SDL_FRect>a)._frect.x; _a.y = <float>(<SDL_FRect>a)._frect.y
        _a.w = <float>(<SDL_FRect>a)._frect.w; _a.h = <float>(<SDL_FRect>a)._frect.h
    else:
        _a.x = <float>a.x; _a.y = <float>a.y; _a.w = <float>a.w; _a.h = <float>a.h
    if isinstance(b, SDL_FRect):
        _b.x = <float>(<SDL_FRect>b)._frect.x; _b.y = <float>(<SDL_FRect>b)._frect.y
        _b.w = <float>(<SDL_FRect>b)._frect.w; _b.h = <float>(<SDL_FRect>b)._frect.h
    else:
        _b.x = <float>b.x; _b.y = <float>b.y; _b.w = <float>b.w; _b.h = <float>b.h
    return c_SDL_HasIntersectionF(&_a, &_b) != 0


cpdef tuple SDL_IntersectFRect(object a, object b):
    cdef c_SDL_FRect _a = c_SDL_FRect()
    cdef c_SDL_FRect _b = c_SDL_FRect()
    cdef c_SDL_FRect _res = c_SDL_FRect()
    cdef bint ok
    if isinstance(a, SDL_FRect):
        _a.x = <float>(<SDL_FRect>a)._frect.x; _a.y = <float>(<SDL_FRect>a)._frect.y
        _a.w = <float>(<SDL_FRect>a)._frect.w; _a.h = <float>(<SDL_FRect>a)._frect.h
    else:
        _a.x = <float>a.x; _a.y = <float>a.y; _a.w = <float>a.w; _a.h = <float>a.h
    if isinstance(b, SDL_FRect):
        _b.x = <float>(<SDL_FRect>b)._frect.x; _b.y = <float>(<SDL_FRect>b)._frect.y
        _b.w = <float>(<SDL_FRect>b)._frect.w; _b.h = <float>(<SDL_FRect>b)._frect.h
    else:
        _b.x = <float>b.x; _b.y = <float>b.y; _b.w = <float>b.w; _b.h = <float>b.h
    _res.x = 0.0; _res.y = 0.0; _res.w = 0.0; _res.h = 0.0
    ok = c_SDL_IntersectFRect(&_a, &_b, &_res) != 0
    return (ok, SDL_FRect(_res.x, _res.y, _res.w, _res.h))


cpdef SDL_FRect SDL_UnionFRect(object a, object b):
    cdef c_SDL_FRect _a = c_SDL_FRect()
    cdef c_SDL_FRect _b = c_SDL_FRect()
    cdef c_SDL_FRect _res = c_SDL_FRect()

    if isinstance(a, SDL_FRect):
        _a.x = <float>(<SDL_FRect>a)._frect.x; _a.y = <float>(<SDL_FRect>a)._frect.y
        _a.w = <float>(<SDL_FRect>a)._frect.w; _a.h = <float>(<SDL_FRect>a)._frect.h
    else:
        _a.x = <float>a.x; _a.y = <float>a.y; _a.w = <float>a.w; _a.h = <float>a.h
    if isinstance(b, SDL_FRect):
        _b.x = <float>(<SDL_FRect>b)._frect.x; _b.y = <float>(<SDL_FRect>b)._frect.y
        _b.w = <float>(<SDL_FRect>b)._frect.w; _b.h = <float>(<SDL_FRect>b)._frect.h
    else:
        _b.x = <float>b.x; _b.y = <float>b.y; _b.w = <float>b.w; _b.h = <float>b.h
    _res.x = 0.0; _res.y = 0.0; _res.w = 0.0; _res.h = 0.0
    c_SDL_UnionFRect(&_a, &_b, &_res)
    return SDL_FRect(_res.x, _res.y, _res.w, _res.h)


cpdef tuple SDL_EncloseFPoints(list points, object clip=None):
    cdef int n = len(points)
    cdef c_SDL_FPoint *c_points = NULL
    cdef c_SDL_FRect _clip, _res
    cdef c_SDL_FRect *p_clip = NULL
    cdef int i
    cdef bint ok
    if n == 0:
        return (False, SDL_FRect())
    c_points = <c_SDL_FPoint *>PyMem_Malloc(n * sizeof(c_SDL_FPoint))
    if c_points == NULL:
        raise MemoryError()
    try:
        for i in range(n):
            pt = points[i]
            if isinstance(pt, SDL_FPoint):
                c_points[i].x = <float>(<SDL_FPoint>pt)._fpoint.x
                c_points[i].y = <float>(<SDL_FPoint>pt)._fpoint.y
            elif isinstance(pt, (tuple, list)):
                c_points[i].x = <float>pt[0]
                c_points[i].y = <float>pt[1]
            else:
                c_points[i].x = <float>pt.x
                c_points[i].y = <float>pt.y
        if clip is not None:
            if isinstance(clip, SDL_FRect):
                _clip.x = <float>(<SDL_FRect>clip)._frect.x
                _clip.y = <float>(<SDL_FRect>clip)._frect.y
                _clip.w = <float>(<SDL_FRect>clip)._frect.w
                _clip.h = <float>(<SDL_FRect>clip)._frect.h
            else:
                _clip.x = <float>clip.x; _clip.y = <float>clip.y
                _clip.w = <float>clip.w; _clip.h = <float>clip.h
            p_clip = &_clip
        _res.x = 0.0; _res.y = 0.0; _res.w = 0.0; _res.h = 0.0
        ok = c_SDL_EncloseFPoints(c_points, n, p_clip, &_res) != 0
        return (ok, SDL_FRect(_res.x, _res.y, _res.w, _res.h))
    finally:
        PyMem_Free(c_points)


cpdef tuple SDL_IntersectFRectAndLine(object rect, float x1, float y1, float x2, float y2):
    cdef c_SDL_FRect _r
    cdef float _x1 = x1, _y1 = y1, _x2 = x2, _y2 = y2
    cdef bint ok
    if isinstance(rect, SDL_FRect):
        _r.x = <float>(<SDL_FRect>rect)._frect.x; _r.y = <float>(<SDL_FRect>rect)._frect.y
        _r.w = <float>(<SDL_FRect>rect)._frect.w; _r.h = <float>(<SDL_FRect>rect)._frect.h
    else:
        _r.x = <float>rect.x; _r.y = <float>rect.y; _r.w = <float>rect.w; _r.h = <float>rect.h
    ok = c_SDL_IntersectFRectAndLine(&_r, &_x1, &_y1, &_x2, &_y2) != 0
    return (ok, (_x1, _y1, _x2, _y2))
