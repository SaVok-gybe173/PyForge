from libc.stdint cimport uint8_t, uint32_t, uint16_t

from .pixels cimport (
    c_SDL_PixelFormat, c_SDL_Palette,
    SDL_PixelFormat, SDL_Palette,
)
from .rect cimport c_SDL_Rect, SDL_Rect


cdef extern from "SDL_rwops.h":
    ctypedef struct c_SDL_RWops "SDL_RWops":
        pass

    c_SDL_RWops* c_SDL_RWFromFile "SDL_RWFromFile" (const char *file, const char *mode)
    int          c_SDL_RWclose    "SDL_RWclose"    (c_SDL_RWops *context)


cdef extern from "SDL_surface.h":

    ctypedef struct c_SDL_Surface "SDL_Surface":
        uint32_t            flags
        c_SDL_PixelFormat  *format
        int                 w
        int                 h
        int                 pitch
        void               *pixels
        void               *userdata
        int                 locked
        void               *list_blitmap
        c_SDL_Rect          clip_rect
        void               *map           # SDL_BlitMap* (opaque)
        int                 refcount

    ctypedef struct c_SDL_BlitMap "SDL_BlitMap":
        pass

    # функции создание и уничтожение
    c_SDL_Surface* c_SDL_CreateRGBSurface "SDL_CreateRGBSurface" (
        uint32_t flags, int width, int height, int depth,
        uint32_t Rmask, uint32_t Gmask, uint32_t Bmask, uint32_t Amask)

    c_SDL_Surface* c_SDL_CreateRGBSurfaceWithFormat "SDL_CreateRGBSurfaceWithFormat" (
        uint32_t flags, int width, int height, int depth, uint32_t format)

    c_SDL_Surface* c_SDL_CreateRGBSurfaceFrom "SDL_CreateRGBSurfaceFrom" (
        void *pixels, int width, int height, int depth, int pitch,
        uint32_t Rmask, uint32_t Gmask, uint32_t Bmask, uint32_t Amask)

    c_SDL_Surface* c_SDL_CreateRGBSurfaceWithFormatFrom "SDL_CreateRGBSurfaceWithFormatFrom" (
        void *pixels, int width, int height, int depth, int pitch, uint32_t format)

    void c_SDL_FreeSurface "SDL_FreeSurface" (c_SDL_Surface *surface)

    int  c_SDL_SetSurfacePalette "SDL_SetSurfacePalette" (
        c_SDL_Surface *surface, c_SDL_Palette *palette)

    int  c_SDL_LockSurface   "SDL_LockSurface"   (c_SDL_Surface *surface)
    void c_SDL_UnlockSurface "SDL_UnlockSurface" (c_SDL_Surface *surface)

    c_SDL_Surface* c_SDL_LoadBMP_RW "SDL_LoadBMP_RW" (c_SDL_RWops *src, int freesrc)
    int            c_SDL_SaveBMP_RW "SDL_SaveBMP_RW" (
        c_SDL_Surface *surface, c_SDL_RWops *dst, int freedst)

    int  c_SDL_SetSurfaceRLE "SDL_SetSurfaceRLE" (c_SDL_Surface *surface, int flag)
    int  c_SDL_HasSurfaceRLE "SDL_HasSurfaceRLE" (c_SDL_Surface *surface)

    int  c_SDL_SetColorKey "SDL_SetColorKey" (
        c_SDL_Surface *surface, int flag, uint32_t key)
    int  c_SDL_HasColorKey "SDL_HasColorKey" (c_SDL_Surface *surface)
    int  c_SDL_GetColorKey "SDL_GetColorKey" (
        c_SDL_Surface *surface, uint32_t *key)

    int  c_SDL_SetSurfaceColorMod "SDL_SetSurfaceColorMod" (
        c_SDL_Surface *surface, uint8_t r, uint8_t g, uint8_t b)
    int  c_SDL_GetSurfaceColorMod "SDL_GetSurfaceColorMod" (
        c_SDL_Surface *surface, uint8_t *r, uint8_t *g, uint8_t *b)

    int  c_SDL_SetSurfaceAlphaMod "SDL_SetSurfaceAlphaMod" (
        c_SDL_Surface *surface, uint8_t alpha)
    int  c_SDL_GetSurfaceAlphaMod "SDL_GetSurfaceAlphaMod" (
        c_SDL_Surface *surface, uint8_t *alpha)

    int  c_SDL_SetSurfaceBlendMode "SDL_SetSurfaceBlendMode" (
        c_SDL_Surface *surface, int blendMode)
    int  c_SDL_GetSurfaceBlendMode "SDL_GetSurfaceBlendMode" (
        c_SDL_Surface *surface, int *blendMode)

    int  c_SDL_SetClipRect "SDL_SetClipRect" (
        c_SDL_Surface *surface, const c_SDL_Rect *rect)
    void c_SDL_GetClipRect "SDL_GetClipRect" (
        c_SDL_Surface *surface, c_SDL_Rect *rect)

    c_SDL_Surface* c_SDL_DuplicateSurface "SDL_DuplicateSurface" (c_SDL_Surface *surface)

    c_SDL_Surface* c_SDL_ConvertSurface "SDL_ConvertSurface" (
        c_SDL_Surface *src, const c_SDL_PixelFormat *fmt, uint32_t flags)
    c_SDL_Surface* c_SDL_ConvertSurfaceFormat "SDL_ConvertSurfaceFormat" (
        c_SDL_Surface *src, uint32_t pixel_format, uint32_t flags)

    int  c_SDL_ConvertPixels "SDL_ConvertPixels" (
        int width, int height, uint32_t src_format, const void *src, int src_pitch,
        uint32_t dst_format, void *dst, int dst_pitch)

    int  c_SDL_PremultiplyAlpha "SDL_PremultiplyAlpha" (
        int width, int height, uint32_t src_format, const void *src, int src_pitch,
        uint32_t dst_format, void *dst, int dst_pitch)

    int  c_SDL_FillRect "SDL_FillRect" (
        c_SDL_Surface *dst, const c_SDL_Rect *rect, uint32_t color)
    int  c_SDL_FillRects "SDL_FillRects" (
        c_SDL_Surface *dst, const c_SDL_Rect *rects, int count, uint32_t color)

    int  c_SDL_UpperBlit "SDL_UpperBlit" (
        c_SDL_Surface *src, const c_SDL_Rect *srcrect,
        c_SDL_Surface *dst, c_SDL_Rect *dstrect)
    int  c_SDL_LowerBlit "SDL_LowerBlit" (
        c_SDL_Surface *src, c_SDL_Rect *srcrect,
        c_SDL_Surface *dst, c_SDL_Rect *dstrect)

    int  c_SDL_SoftStretch "SDL_SoftStretch" (
        c_SDL_Surface *src, const c_SDL_Rect *srcrect,
        c_SDL_Surface *dst, const c_SDL_Rect *dstrect)
    int  c_SDL_SoftStretchLinear "SDL_SoftStretchLinear" (
        c_SDL_Surface *src, const c_SDL_Rect *srcrect,
        c_SDL_Surface *dst, const c_SDL_Rect *dstrect)

    int  c_SDL_UpperBlitScaled "SDL_UpperBlitScaled" (
        c_SDL_Surface *src, const c_SDL_Rect *srcrect,
        c_SDL_Surface *dst, c_SDL_Rect *dstrect)
    int  c_SDL_LowerBlitScaled "SDL_LowerBlitScaled" (
        c_SDL_Surface *src, c_SDL_Rect *srcrect,
        c_SDL_Surface *dst, c_SDL_Rect *dstrect)

    void c_SDL_SetYUVConversionMode "SDL_SetYUVConversionMode" (int mode)
    int  c_SDL_GetYUVConversionMode "SDL_GetYUVConversionMode" ()
    int  c_SDL_GetYUVConversionModeForResolution "SDL_GetYUVConversionModeForResolution" (
        int width, int height)


cpdef enum:
    # Флаги surface
    SDL_SWSURFACE    = 0
    SDL_PREALLOC     = 0x00000001
    SDL_RLEACCEL     = 0x00000002
    SDL_DONTFREE     = 0x00000004
    SDL_SIMD_ALIGNED = 0x00000008

    # SDL_BlendMode
    SDL_BLENDMODE_NONE    = 0x00000000
    SDL_BLENDMODE_BLEND   = 0x00000001
    SDL_BLENDMODE_ADD     = 0x00000002
    SDL_BLENDMODE_MOD     = 0x00000004
    SDL_BLENDMODE_MUL     = 0x00000008
    SDL_BLENDMODE_INVALID = 0x7FFFFFFF

    # SDL_YUV_CONVERSION_MODE
    SDL_YUV_CONVERSION_JPEG      = 0
    SDL_YUV_CONVERSION_BT601     = 1
    SDL_YUV_CONVERSION_BT709     = 2
    SDL_YUV_CONVERSION_AUTOMATIC = 3


cdef class SDL_Surface:
    cdef c_SDL_Surface *_ptr
    cdef bint _owns_ptr


cdef SDL_Surface _wrap_surface(c_SDL_Surface* ptr, bint owns)

cpdef bint       SDL_MUSTLOCK(SDL_Surface surface)

cpdef SDL_Surface SDL_CreateRGBSurface(uint32_t flags, int width, int height, int depth,
                                        uint32_t Rmask, uint32_t Gmask, uint32_t Bmask, uint32_t Amask)
cpdef SDL_Surface SDL_CreateRGBSurfaceWithFormat(uint32_t flags, int width, int height,
                                                  int depth, uint32_t format)
cpdef SDL_Surface SDL_CreateRGBSurfaceFrom(object pixels_data, int width, int height,
                                            int depth, int pitch,
                                            uint32_t Rmask, uint32_t Gmask, uint32_t Bmask, uint32_t Amask)
cpdef SDL_Surface SDL_CreateRGBSurfaceWithFormatFrom(object pixels_data, int width, int height,
                                                      int depth, int pitch, uint32_t format)
cpdef void SDL_FreeSurface(SDL_Surface surface)

cpdef int SDL_SetSurfacePalette(SDL_Surface surface, SDL_Palette palette)
cpdef int SDL_LockSurface(SDL_Surface surface)
cpdef void SDL_UnlockSurface(SDL_Surface surface)

cpdef SDL_Surface SDL_LoadBMP(str file)
cpdef int         SDL_SaveBMP(SDL_Surface surface, str file)

cpdef int SDL_SetSurfaceRLE(SDL_Surface surface, bint flag)
cpdef bint SDL_HasSurfaceRLE(SDL_Surface surface)

cpdef int SDL_SetColorKey(SDL_Surface surface, bint flag, uint32_t key)
cpdef bint SDL_HasColorKey(SDL_Surface surface)
cpdef object SDL_GetColorKey(SDL_Surface surface)

cpdef int SDL_SetSurfaceColorMod(SDL_Surface surface, int r, int g, int b)
cpdef tuple SDL_GetSurfaceColorMod(SDL_Surface surface)
cpdef int SDL_SetSurfaceAlphaMod(SDL_Surface surface, int alpha)
cpdef int SDL_GetSurfaceAlphaMod(SDL_Surface surface)

cpdef int SDL_SetSurfaceBlendMode(SDL_Surface surface, int blendMode)
cpdef int SDL_GetSurfaceBlendMode(SDL_Surface surface)

cpdef bint SDL_SetClipRect(SDL_Surface surface, object rect_obj)
cpdef SDL_Rect SDL_GetClipRect(SDL_Surface surface)

cpdef SDL_Surface SDL_DuplicateSurface(SDL_Surface surface)
cpdef SDL_Surface SDL_ConvertSurface(SDL_Surface src, SDL_PixelFormat fmt, uint32_t flags=*)
cpdef SDL_Surface SDL_ConvertSurfaceFormat(SDL_Surface src, uint32_t pixel_format, uint32_t flags=*)

cpdef int SDL_FillRect(SDL_Surface dst, object rect_obj, uint32_t color)
cpdef int SDL_FillRects(SDL_Surface dst, list rects, uint32_t color)

cpdef int SDL_UpperBlit(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect)
cpdef int SDL_LowerBlit(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect)
cpdef int SDL_SoftStretch(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect)
cpdef int SDL_SoftStretchLinear(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect)
cpdef int SDL_UpperBlitScaled(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect)
cpdef int SDL_LowerBlitScaled(SDL_Surface src, object srcrect, SDL_Surface dst, object dstrect)

cpdef void SDL_SetYUVConversionMode(int mode)
cpdef int SDL_GetYUVConversionMode()
cpdef int SDL_GetYUVConversionModeForResolution(int width, int height)