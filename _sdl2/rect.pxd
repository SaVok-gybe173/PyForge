cdef extern from "SDL_rect.h":

    ctypedef struct c_SDL_Point "SDL_Point":
        int x
        int y
    
    ctypedef struct c_SDL_FPoint "SDL_FPoint":
        float x
        float y

    ctypedef struct c_SDL_Rect "SDL_Rect":
        int x, y
        int w, h

    ctypedef struct c_SDL_FRect "SDL_FRect":
        float x
        float y
        float w
        float h

    int c_SDL_HasIntersection "SDL_HasIntersection" (const c_SDL_Rect *A, const c_SDL_Rect *B)
    int c_SDL_IntersectRect "SDL_IntersectRect" (const c_SDL_Rect *A, const c_SDL_Rect *B, c_SDL_Rect *result)
    void c_SDL_UnionRect "SDL_UnionRect" (const c_SDL_Rect * A, const c_SDL_Rect * B, c_SDL_Rect * result)
    int c_SDL_EnclosePoints "SDL_EnclosePoints" (const c_SDL_Point *points, int count, const c_SDL_Rect *clip, c_SDL_Rect *result)
    int c_SDL_IntersectRectAndLine "SDL_IntersectRectAndLine" (const c_SDL_Rect *rect, int *X1, int *Y1, int *X2, int *Y2)
    int c_SDL_HasIntersectionF "SDL_HasIntersectionF" (const c_SDL_FRect *A, const c_SDL_FRect *B)
    int c_SDL_IntersectFRect "SDL_IntersectFRect" (const c_SDL_FRect *A, const c_SDL_FRect *B, c_SDL_FRect *result)
    void c_SDL_UnionFRect "SDL_UnionFRect" (const c_SDL_FRect *A, const c_SDL_FRect *B, c_SDL_FRect *result)
    int c_SDL_EncloseFPoints "SDL_EncloseFPoints" (const c_SDL_FPoint *points, int count, const c_SDL_FRect *clip, c_SDL_FRect *result)
    int c_SDL_IntersectFRectAndLine "SDL_IntersectFRectAndLine" (const c_SDL_FRect *rect, float *X1, float *Y1, float *X2, float *Y2)


cdef class SDL_Point:
    cdef c_SDL_Point _point

cdef class SDL_FPoint:
    cdef c_SDL_FPoint _fpoint

cdef class SDL_Rect:
    cdef c_SDL_Rect _rect

cdef class SDL_FRect:
    cdef c_SDL_FRect _frect

cdef void _fill_rect(c_SDL_Rect* dst, object src)
cdef void _fill_frect(c_SDL_FRect* dst, object src)
cdef void _fill_point(c_SDL_Point* dst, object src)
cdef void _fill_fpoint(c_SDL_FPoint* dst, object src)

cdef bint c_SDL_PointInRect(c_SDL_Point *p, c_SDL_Rect *r)
cdef bint c_SDL_RectEmpty(c_SDL_Rect *r)
cdef bint c_SDL_PointInFRect(c_SDL_FPoint *p, c_SDL_FRect *r)
cdef bint c_SDL_FRectEmpty(c_SDL_FRect *r)
cdef bint c_SDL_FRectEqualsEpsilon(c_SDL_FRect *a, c_SDL_FRect *b, float epsilon)
cdef bint c_SDL_FRectEquals(c_SDL_FRect *a, c_SDL_FRect *b)

cpdef bint SDL_PointInRect(object p, object r)
cpdef bint SDL_RectEmpty(object r)
cpdef bint SDL_HasIntersection(object a, object b)
cpdef tuple SDL_IntersectRect(object a, object b)
cpdef bint SDL_PointInFRect(object p, object r)
cpdef bint SDL_FRectEmpty(object r)
cpdef bint SDL_FRectEqualsEpsilon(object a, object b, float epsilon)
cpdef bint SDL_FRectEquals(object a, object b)
cpdef bint SDL_HasIntersectionF(object a, object b)
cpdef tuple SDL_IntersectFRect(object a, object b)
cpdef SDL_Rect SDL_UnionRect(object a, object b)
cpdef SDL_FRect SDL_UnionFRect(object a, object b)
cpdef tuple SDL_EncloseFPoints(list points, object clip=*)
cpdef tuple SDL_IntersectFRectAndLine(object rect, float x1, float y1, float x2, float y2)