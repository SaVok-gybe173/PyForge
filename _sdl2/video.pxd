from libc.stdint cimport uint32_t, uint16_t

from .rect cimport c_SDL_Rect, c_SDL_Point
from .surface cimport SDL_Surface

cdef extern from "SDL_stdinc.h":
    void c_SDL_free "SDL_free" (void *mem)

cdef extern from "SDL_surface.h":
    ctypedef struct c_SDL_Surface "SDL_Surface":
        pass

cdef extern from "SDL_video.h":

    ctypedef struct c_SDL_DisplayMode "SDL_DisplayMode":
        uint32_t format
        int      w
        int      h
        int      refresh_rate
        void     *driverdata

    ctypedef struct c_SDL_Window "SDL_Window":
        pass

    ctypedef void* c_SDL_GLContext "SDL_GLContext"

    #WINDOWPOS
    unsigned int c_SDL_WINDOWPOS_UNDEFINED_DISPLAY "SDL_WINDOWPOS_UNDEFINED_DISPLAY"(unsigned int x)
    unsigned int c_SDL_WINDOWPOS_CENTERED_DISPLAY  "SDL_WINDOWPOS_CENTERED_DISPLAY" (unsigned int x)
    int          c_SDL_WINDOWPOS_ISUNDEFINED       "SDL_WINDOWPOS_ISUNDEFINED"      (unsigned int x)
    int          c_SDL_WINDOWPOS_ISCENTERED        "SDL_WINDOWPOS_ISCENTERED"       (unsigned int x)

    # VIDEO SUBSYSTEM
    int         c_SDL_GetNumVideoDrivers     "SDL_GetNumVideoDrivers"     ()
    const char* c_SDL_GetVideoDriver         "SDL_GetVideoDriver"         (int index)
    int         c_SDL_VideoInit              "SDL_VideoInit"              (const char *driver_name)
    void        c_SDL_VideoQuit              "SDL_VideoQuit"              ()
    const char* c_SDL_GetCurrentVideoDriver  "SDL_GetCurrentVideoDriver"  ()
    int         c_SDL_GetNumVideoDisplays    "SDL_GetNumVideoDisplays"    ()

    #DISPLAYS
    const char* c_SDL_GetDisplayName          "SDL_GetDisplayName"          (int displayIndex)
    int         c_SDL_GetDisplayBounds        "SDL_GetDisplayBounds"        (int displayIndex, c_SDL_Rect *rect)
    int         c_SDL_GetDisplayUsableBounds  "SDL_GetDisplayUsableBounds"  (int displayIndex, c_SDL_Rect *rect)
    int         c_SDL_GetDisplayDPI           "SDL_GetDisplayDPI"           (int displayIndex, float *ddpi, float *hdpi, float *vdpi)
    int         c_SDL_GetDisplayOrientation   "SDL_GetDisplayOrientation"   (int displayIndex)

    int         c_SDL_GetNumDisplayModes      "SDL_GetNumDisplayModes"      (int displayIndex)
    int         c_SDL_GetDisplayMode          "SDL_GetDisplayMode"          (int displayIndex, int modeIndex, c_SDL_DisplayMode *mode)
    int         c_SDL_GetDesktopDisplayMode   "SDL_GetDesktopDisplayMode"   (int displayIndex, c_SDL_DisplayMode *mode)
    int         c_SDL_GetCurrentDisplayMode   "SDL_GetCurrentDisplayMode"   (int displayIndex, c_SDL_DisplayMode *mode)
    c_SDL_DisplayMode* c_SDL_GetClosestDisplayMode "SDL_GetClosestDisplayMode" (int displayIndex, const c_SDL_DisplayMode *mode, c_SDL_DisplayMode *closest)

    int c_SDL_GetPointDisplayIndex  "SDL_GetPointDisplayIndex"  (const c_SDL_Point *point)
    int c_SDL_GetRectDisplayIndex   "SDL_GetRectDisplayIndex"   (const c_SDL_Rect *rect)
    int c_SDL_GetWindowDisplayIndex "SDL_GetWindowDisplayIndex" (c_SDL_Window *window)

    int c_SDL_SetWindowDisplayMode "SDL_SetWindowDisplayMode" (c_SDL_Window *window, const c_SDL_DisplayMode *mode)
    int c_SDL_GetWindowDisplayMode "SDL_GetWindowDisplayMode" (c_SDL_Window *window, c_SDL_DisplayMode *mode)

    void*    c_SDL_GetWindowICCProfile   "SDL_GetWindowICCProfile"   (c_SDL_Window *window, size_t *size)
    uint32_t c_SDL_GetWindowPixelFormat  "SDL_GetWindowPixelFormat"  (c_SDL_Window *window)

    #WINDOW CREATION
    c_SDL_Window* c_SDL_CreateWindow       "SDL_CreateWindow"       (const char *title, int x, int y, int w, int h, uint32_t flags)
    c_SDL_Window* c_SDL_CreateWindowFrom   "SDL_CreateWindowFrom"   (const void *data)
    void          c_SDL_DestroyWindow      "SDL_DestroyWindow"      (c_SDL_Window *window)

    uint32_t      c_SDL_GetWindowID        "SDL_GetWindowID"        (c_SDL_Window *window)
    c_SDL_Window* c_SDL_GetWindowFromID    "SDL_GetWindowFromID"    (uint32_t id)
    uint32_t      c_SDL_GetWindowFlags     "SDL_GetWindowFlags"     (c_SDL_Window *window)

    void          c_SDL_SetWindowTitle     "SDL_SetWindowTitle"     (c_SDL_Window *window, const char *title)
    const char*   c_SDL_GetWindowTitle     "SDL_GetWindowTitle"     (c_SDL_Window *window)

    void          c_SDL_SetWindowIcon      "SDL_SetWindowIcon"      (c_SDL_Window *window, c_SDL_Surface *icon)

    void*         c_SDL_SetWindowData      "SDL_SetWindowData"      (c_SDL_Window *window, const char *name, void *userdata)
    void*         c_SDL_GetWindowData      "SDL_GetWindowData"      (c_SDL_Window *window, const char *name)

    void          c_SDL_SetWindowPosition  "SDL_SetWindowPosition"  (c_SDL_Window *window, int x, int y)
    void          c_SDL_GetWindowPosition  "SDL_GetWindowPosition"  (c_SDL_Window *window, int *x, int *y)

    void          c_SDL_SetWindowSize      "SDL_SetWindowSize"      (c_SDL_Window *window, int w, int h)
    void          c_SDL_GetWindowSize      "SDL_GetWindowSize"      (c_SDL_Window *window, int *w, int *h)
    int           c_SDL_GetWindowBordersSize "SDL_GetWindowBordersSize" (c_SDL_Window *window, int *top, int *left, int *bottom, int *right)
    void          c_SDL_GetWindowSizeInPixels "SDL_GetWindowSizeInPixels" (c_SDL_Window *window, int *w, int *h)
    void          c_SDL_SetWindowMinimumSize "SDL_SetWindowMinimumSize" (c_SDL_Window *window, int min_w, int min_h)
    void          c_SDL_GetWindowMinimumSize "SDL_GetWindowMinimumSize" (c_SDL_Window *window, int *w, int *h)
    void          c_SDL_SetWindowMaximumSize "SDL_SetWindowMaximumSize" (c_SDL_Window *window, int max_w, int max_h)
    void          c_SDL_GetWindowMaximumSize "SDL_GetWindowMaximumSize" (c_SDL_Window *window, int *w, int *h)

    void          c_SDL_SetWindowBordered    "SDL_SetWindowBordered"    (c_SDL_Window *window, int bordered)
    void          c_SDL_SetWindowResizable   "SDL_SetWindowResizable"   (c_SDL_Window *window, int resizable)
    void          c_SDL_SetWindowAlwaysOnTop "SDL_SetWindowAlwaysOnTop" (c_SDL_Window *window, int on_top)

    void          c_SDL_ShowWindow           "SDL_ShowWindow"           (c_SDL_Window *window)
    void          c_SDL_HideWindow           "SDL_HideWindow"           (c_SDL_Window *window)
    void          c_SDL_RaiseWindow          "SDL_RaiseWindow"          (c_SDL_Window *window)
    void          c_SDL_MaximizeWindow       "SDL_MaximizeWindow"       (c_SDL_Window *window)
    void          c_SDL_MinimizeWindow       "SDL_MinimizeWindow"       (c_SDL_Window *window)
    void          c_SDL_RestoreWindow        "SDL_RestoreWindow"        (c_SDL_Window *window)

    int           c_SDL_SetWindowFullscreen  "SDL_SetWindowFullscreen"  (c_SDL_Window *window, uint32_t flags)

    int           c_SDL_HasWindowSurface     "SDL_HasWindowSurface"     (c_SDL_Window *window)
    c_SDL_Surface* c_SDL_GetWindowSurface    "SDL_GetWindowSurface"    (c_SDL_Window *window)
    int           c_SDL_UpdateWindowSurface  "SDL_UpdateWindowSurface"  (c_SDL_Window *window)
    int           c_SDL_UpdateWindowSurfaceRects "SDL_UpdateWindowSurfaceRects" (c_SDL_Window *window, const c_SDL_Rect *rects, int numrects)
    int           c_SDL_DestroyWindowSurface "SDL_DestroyWindowSurface" (c_SDL_Window *window)

    void          c_SDL_SetWindowGrab         "SDL_SetWindowGrab"         (c_SDL_Window *window, int grabbed)
    void          c_SDL_SetWindowKeyboardGrab "SDL_SetWindowKeyboardGrab" (c_SDL_Window *window, int grabbed)
    void          c_SDL_SetWindowMouseGrab    "SDL_SetWindowMouseGrab"    (c_SDL_Window *window, int grabbed)
    int           c_SDL_GetWindowGrab         "SDL_GetWindowGrab"         (c_SDL_Window *window)
    int           c_SDL_GetWindowKeyboardGrab "SDL_GetWindowKeyboardGrab" (c_SDL_Window *window)
    int           c_SDL_GetWindowMouseGrab    "SDL_GetWindowMouseGrab"    (c_SDL_Window *window)
    c_SDL_Window* c_SDL_GetGrabbedWindow      "SDL_GetGrabbedWindow"      ()

    int           c_SDL_SetWindowMouseRect   "SDL_SetWindowMouseRect"   (c_SDL_Window *window, const c_SDL_Rect *rect)
    c_SDL_Rect*   c_SDL_GetWindowMouseRect   "SDL_GetWindowMouseRect"   (c_SDL_Window *window)
    int           c_SDL_SetWindowBrightness  "SDL_SetWindowBrightness"  (c_SDL_Window *window, float brightness)
    float         c_SDL_GetWindowBrightness  "SDL_GetWindowBrightness"  (c_SDL_Window *window)

    int           c_SDL_SetWindowOpacity     "SDL_SetWindowOpacity"     (c_SDL_Window *window, float opacity)
    int           c_SDL_GetWindowOpacity     "SDL_GetWindowOpacity"     (c_SDL_Window *window, float *out_opacity)

    int           c_SDL_SetWindowModalFor    "SDL_SetWindowModalFor"    (c_SDL_Window *modal_window, c_SDL_Window *parent_window)
    int           c_SDL_SetWindowInputFocus  "SDL_SetWindowInputFocus"  (c_SDL_Window *window)

    int           c_SDL_SetWindowGammaRamp   "SDL_SetWindowGammaRamp"   (c_SDL_Window *window, const uint16_t *red, const uint16_t *green, const uint16_t *blue)
    int           c_SDL_GetWindowGammaRamp   "SDL_GetWindowGammaRamp"   (c_SDL_Window *window, uint16_t *red, uint16_t *green, uint16_t *blue)

    int           c_SDL_FlashWindow          "SDL_FlashWindow"          (c_SDL_Window *window, int operation)

    int           c_SDL_IsScreenSaverEnabled  "SDL_IsScreenSaverEnabled"  ()
    void          c_SDL_EnableScreenSaver     "SDL_EnableScreenSaver"     ()
    void          c_SDL_DisableScreenSaver    "SDL_DisableScreenSaver"    ()

    #OPENGL
    int           c_SDL_GL_LoadLibrary        "SDL_GL_LoadLibrary"        (const char *path)
    void*         c_SDL_GL_GetProcAddress     "SDL_GL_GetProcAddress"     (const char *proc)
    void          c_SDL_GL_UnloadLibrary      "SDL_GL_UnloadLibrary"      ()
    int           c_SDL_GL_ExtensionSupported "SDL_GL_ExtensionSupported" (const char *extension)
    void          c_SDL_GL_ResetAttributes    "SDL_GL_ResetAttributes"    ()
    int           c_SDL_GL_SetAttribute       "SDL_GL_SetAttribute"       (int attr, int value)
    int           c_SDL_GL_GetAttribute       "SDL_GL_GetAttribute"       (int attr, int *value)
    c_SDL_GLContext c_SDL_GL_CreateContext    "SDL_GL_CreateContext"      (c_SDL_Window *window)
    int           c_SDL_GL_MakeCurrent        "SDL_GL_MakeCurrent"        (c_SDL_Window *window, c_SDL_GLContext context)
    c_SDL_Window* c_SDL_GL_GetCurrentWindow   "SDL_GL_GetCurrentWindow"   ()
    c_SDL_GLContext c_SDL_GL_GetCurrentContext "SDL_GL_GetCurrentContext" ()
    void          c_SDL_GL_GetDrawableSize    "SDL_GL_GetDrawableSize"    (c_SDL_Window *window, int *w, int *h)
    int           c_SDL_GL_SetSwapInterval    "SDL_GL_SetSwapInterval"    (int interval)
    int           c_SDL_GL_GetSwapInterval    "SDL_GL_GetSwapInterval"    ()
    void          c_SDL_GL_SwapWindow         "SDL_GL_SwapWindow"         (c_SDL_Window *window)
    void          c_SDL_GL_DeleteContext      "SDL_GL_DeleteContext"      (c_SDL_GLContext context)


cpdef enum:
    SDL_WINDOW_FULLSCREEN       = 0x00000001
    SDL_WINDOW_OPENGL           = 0x00000002
    SDL_WINDOW_SHOWN            = 0x00000004
    SDL_WINDOW_HIDDEN           = 0x00000008
    SDL_WINDOW_BORDERLESS       = 0x00000010
    SDL_WINDOW_RESIZABLE        = 0x00000020
    SDL_WINDOW_MINIMIZED        = 0x00000040
    SDL_WINDOW_MAXIMIZED        = 0x00000080
    SDL_WINDOW_MOUSE_GRABBED    = 0x00000100
    SDL_WINDOW_INPUT_FOCUS      = 0x00000200
    SDL_WINDOW_MOUSE_FOCUS      = 0x00000400
    SDL_WINDOW_FULLSCREEN_DESKTOP = 0x00000001 | 0x00001000
    SDL_WINDOW_FOREIGN          = 0x00000800
    SDL_WINDOW_ALLOW_HIGHDPI    = 0x00002000
    SDL_WINDOW_MOUSE_CAPTURE    = 0x00004000
    SDL_WINDOW_ALWAYS_ON_TOP    = 0x00008000
    SDL_WINDOW_SKIP_TASKBAR     = 0x00010000
    SDL_WINDOW_UTILITY          = 0x00020000
    SDL_WINDOW_TOOLTIP          = 0x00040000
    SDL_WINDOW_POPUP_MENU       = 0x00080000
    SDL_WINDOW_KEYBOARD_GRABBED = 0x00100000
    SDL_WINDOW_VULKAN           = 0x10000000
    SDL_WINDOW_METAL            = 0x20000000
    SDL_WINDOW_INPUT_GRABBED    = SDL_WINDOW_MOUSE_GRABBED

    SDL_WINDOWPOS_UNDEFINED_MASK = 0x1FFF0000
    SDL_WINDOWPOS_UNDEFINED      = 0x1FFF0000
    SDL_WINDOWPOS_CENTERED_MASK  = 0x2FFF0000
    SDL_WINDOWPOS_CENTERED       = 0x2FFF0000

    SDL_WINDOWEVENT_NONE            = 0
    SDL_WINDOWEVENT_SHOWN           = 1
    SDL_WINDOWEVENT_HIDDEN          = 2
    SDL_WINDOWEVENT_EXPOSED         = 3
    SDL_WINDOWEVENT_MOVED           = 4
    SDL_WINDOWEVENT_RESIZED         = 5
    SDL_WINDOWEVENT_SIZE_CHANGED    = 6
    SDL_WINDOWEVENT_MINIMIZED       = 7
    SDL_WINDOWEVENT_MAXIMIZED       = 8
    SDL_WINDOWEVENT_RESTORED        = 9
    SDL_WINDOWEVENT_ENTER           = 10
    SDL_WINDOWEVENT_LEAVE           = 11
    SDL_WINDOWEVENT_FOCUS_GAINED    = 12
    SDL_WINDOWEVENT_FOCUS_LOST      = 13
    SDL_WINDOWEVENT_CLOSE           = 14
    SDL_WINDOWEVENT_TAKE_FOCUS      = 15
    SDL_WINDOWEVENT_HIT_TEST        = 16
    SDL_WINDOWEVENT_ICCPROF_CHANGED = 17
    SDL_WINDOWEVENT_DISPLAY_CHANGED = 18

    SDL_DISPLAYEVENT_NONE           = 0
    SDL_DISPLAYEVENT_ORIENTATION    = 1
    SDL_DISPLAYEVENT_CONNECTED      = 2
    SDL_DISPLAYEVENT_DISCONNECTED   = 3
    SDL_DISPLAYEVENT_MOVED          = 4

    SDL_ORIENTATION_UNKNOWN          = 0
    SDL_ORIENTATION_LANDSCAPE        = 1
    SDL_ORIENTATION_LANDSCAPE_FLIPPED= 2
    SDL_ORIENTATION_PORTRAIT         = 3
    SDL_ORIENTATION_PORTRAIT_FLIPPED = 4

    SDL_FLASH_CANCEL        = 0
    SDL_FLASH_BRIEFLY       = 1
    SDL_FLASH_UNTIL_FOCUSED = 2

    SDL_GL_RED_SIZE                    = 0
    SDL_GL_GREEN_SIZE                  = 1
    SDL_GL_BLUE_SIZE                   = 2
    SDL_GL_ALPHA_SIZE                  = 3
    SDL_GL_BUFFER_SIZE                 = 4
    SDL_GL_DOUBLEBUFFER                = 5
    SDL_GL_DEPTH_SIZE                  = 6
    SDL_GL_STENCIL_SIZE                = 7
    SDL_GL_ACCUM_RED_SIZE              = 8
    SDL_GL_ACCUM_GREEN_SIZE            = 9
    SDL_GL_ACCUM_BLUE_SIZE             = 10
    SDL_GL_ACCUM_ALPHA_SIZE            = 11
    SDL_GL_STEREO                      = 12
    SDL_GL_MULTISAMPLEBUFFERS          = 13
    SDL_GL_MULTISAMPLESAMPLES          = 14
    SDL_GL_ACCELERATED_VISUAL          = 15
    SDL_GL_RETAINED_BACKING            = 16
    SDL_GL_CONTEXT_MAJOR_VERSION       = 17
    SDL_GL_CONTEXT_MINOR_VERSION       = 18
    SDL_GL_CONTEXT_EGL                 = 19
    SDL_GL_CONTEXT_FLAGS               = 20
    SDL_GL_CONTEXT_PROFILE_MASK        = 21
    SDL_GL_SHARE_WITH_CURRENT_CONTEXT  = 22
    SDL_GL_FRAMEBUFFER_SRGB_CAPABLE    = 23
    SDL_GL_CONTEXT_RELEASE_BEHAVIOR    = 24
    SDL_GL_CONTEXT_RESET_NOTIFICATION  = 25
    SDL_GL_CONTEXT_NO_ERROR            = 26
    SDL_GL_FLOATBUFFERS                = 27

    SDL_GL_CONTEXT_PROFILE_CORE          = 0x0001
    SDL_GL_CONTEXT_PROFILE_COMPATIBILITY = 0x0002
    SDL_GL_CONTEXT_PROFILE_ES            = 0x0004

    SDL_GL_CONTEXT_DEBUG_FLAG              = 0x0001
    SDL_GL_CONTEXT_FORWARD_COMPATIBLE_FLAG = 0x0002
    SDL_GL_CONTEXT_ROBUST_ACCESS_FLAG      = 0x0004
    SDL_GL_CONTEXT_RESET_ISOLATION_FLAG    = 0x0008

    SDL_GL_CONTEXT_RELEASE_BEHAVIOR_NONE  = 0x0000
    SDL_GL_CONTEXT_RELEASE_BEHAVIOR_FLUSH = 0x0001

    SDL_GL_CONTEXT_RESET_NO_NOTIFICATION = 0x0000
    SDL_GL_CONTEXT_RESET_LOSE_CONTEXT    = 0x0001

    SDL_HITTEST_NORMAL             = 0
    SDL_HITTEST_DRAGGABLE          = 1
    SDL_HITTEST_RESIZE_TOPLEFT     = 2
    SDL_HITTEST_RESIZE_TOP         = 3
    SDL_HITTEST_RESIZE_TOPRIGHT    = 4
    SDL_HITTEST_RESIZE_RIGHT       = 5
    SDL_HITTEST_RESIZE_BOTTOMRIGHT = 6
    SDL_HITTEST_RESIZE_BOTTOM      = 7
    SDL_HITTEST_RESIZE_BOTTOMLEFT  = 8
    SDL_HITTEST_RESIZE_LEFT        = 9


cdef class SDL_Window:
    cdef c_SDL_Window* _ptr
    cdef bint _owns_ptr

cdef class SDL_DisplayMode:
    cdef c_SDL_DisplayMode _mode

cdef class SDL_GLContext:
    cdef void* _ptr
    @staticmethod
    cdef SDL_GLContext _wrap(void* ptr)


cpdef unsigned int SDL_WINDOWPOS_UNDEFINED_DISPLAY(unsigned int x)
cpdef unsigned int SDL_WINDOWPOS_CENTERED_DISPLAY(unsigned int x)
cpdef bint         SDL_WINDOWPOS_ISUNDEFINED(unsigned int x)
cpdef bint         SDL_WINDOWPOS_ISCENTERED(unsigned int x)

cpdef int  SDL_GetNumVideoDrivers()
cpdef str  SDL_GetVideoDriver(int index)
cpdef int  SDL_VideoInit(driver_name = *)
cpdef void SDL_VideoQuit()
cpdef str  SDL_GetCurrentVideoDriver()
cpdef int  SDL_GetNumVideoDisplays()

cpdef str         SDL_GetDisplayName(int displayIndex)
cpdef object      SDL_GetDisplayBounds(int displayIndex) 
cpdef object      SDL_GetDisplayUsableBounds(int displayIndex)
cpdef object      SDL_GetDisplayDPI(int displayIndex)
cpdef int         SDL_GetDisplayOrientation(int displayIndex)
cpdef int         SDL_GetNumDisplayModes(int displayIndex)
cpdef SDL_DisplayMode SDL_GetDisplayMode(int displayIndex, int mode_index)
cpdef SDL_DisplayMode SDL_GetCurrentDisplayMode(int displayIndex)
cpdef SDL_DisplayMode SDL_GetDesktopDisplayMode(int displayIndex)
cpdef object      SDL_GetClosestDisplayMode(int displayIndex, SDL_DisplayMode mode)
cpdef size_t      SDL_GetClosestDisplayModePtr(int displayIndex, SDL_DisplayMode mode)
cpdef int         SDL_GetPointDisplayIndex(object point)
cpdef int         SDL_GetRectDisplayIndex(object rect_obj)
cpdef int         SDL_GetWindowDisplayIndex(SDL_Window window)
cpdef void        SDL_SetWindowDisplayMode(SDL_Window window, SDL_DisplayMode mode)
cpdef SDL_DisplayMode SDL_GetWindowDisplayMode(SDL_Window window)

cpdef bytes    SDL_GetWindowICCProfile(SDL_Window window)
cpdef uint32_t SDL_GetWindowPixelFormat(SDL_Window window)

cpdef SDL_Window SDL_CreateWindow(title, int x, int y, int w, int h, uint32_t flags = *)
cpdef SDL_Window SDL_CreateWindowFrom(object data)
cpdef void       SDL_DestroyWindow(SDL_Window window)

cpdef uint32_t   SDL_GetWindowID(SDL_Window window)
cpdef object     SDL_GetWindowFromID(uint32_t id)
cpdef uint32_t   SDL_GetWindowFlags(SDL_Window window)

cpdef void       SDL_SetWindowTitle(SDL_Window window, str title)
cpdef str        SDL_GetWindowTitle(SDL_Window window)
# 
cpdef void       SDL_SetWindowIcon(SDL_Window window, SDL_Surface icon)
cpdef bint       SDL_HasWindowSurface(SDL_Window window)
cpdef SDL_Surface SDL_GetWindowSurface(SDL_Window window)
cpdef int        SDL_UpdateWindowSurface(SDL_Window window)
cpdef int        SDL_UpdateWindowSurfaceRects(SDL_Window window, list rects)
cpdef int        SDL_DestroyWindowSurface(SDL_Window window)
#
cpdef void       SDL_SetWindowPosition(SDL_Window window, int x, int y)
cpdef object     SDL_GetWindowPosition(SDL_Window window)
cpdef void       SDL_SetWindowSize(SDL_Window window, int w, int h)
cpdef object     SDL_GetWindowSize(SDL_Window window)
cpdef object     SDL_GetWindowBordersSize(SDL_Window window)
cpdef object     SDL_GetWindowSizeInPixels(SDL_Window window)
cpdef void       SDL_SetWindowMinimumSize(SDL_Window window, int min_w, int min_h)
cpdef object     SDL_GetWindowMinimumSize(SDL_Window window)
cpdef void       SDL_SetWindowMaximumSize(SDL_Window window, int max_w, int max_h)
cpdef object     SDL_GetWindowMaximumSize(SDL_Window window)

cpdef void       SDL_SetWindowBordered(SDL_Window window, bint bordered)
cpdef void       SDL_SetWindowResizable(SDL_Window window, bint resizable)
cpdef void       SDL_SetWindowAlwaysOnTop(SDL_Window window, bint on_top)

cpdef void       SDL_ShowWindow(SDL_Window window)
cpdef void       SDL_HideWindow(SDL_Window window)
cpdef void       SDL_RaiseWindow(SDL_Window window)
cpdef void       SDL_MaximizeWindow(SDL_Window window)
cpdef void       SDL_MinimizeWindow(SDL_Window window)
cpdef void       SDL_RestoreWindow(SDL_Window window)

cpdef int        SDL_SetWindowFullscreen(SDL_Window window, uint32_t flags)

cpdef void       SDL_SetWindowGrab(SDL_Window window, bint grabbed)
cpdef void       SDL_SetWindowKeyboardGrab(SDL_Window window, bint grabbed)
cpdef void       SDL_SetWindowMouseGrab(SDL_Window window, bint grabbed)
cpdef bint       SDL_GetWindowGrab(SDL_Window window)
cpdef bint       SDL_GetWindowKeyboardGrab(SDL_Window window)
cpdef bint       SDL_GetWindowMouseGrab(SDL_Window window)
cpdef object     SDL_GetGrabbedWindow()

cpdef int        SDL_SetWindowMouseRect(SDL_Window window, object rect_obj)
cpdef object     SDL_GetWindowMouseRect(SDL_Window window)

cpdef int        SDL_SetWindowBrightness(SDL_Window window, float brightness)
cpdef float      SDL_GetWindowBrightness(SDL_Window window)

cpdef int        SDL_SetWindowOpacity(SDL_Window window, float opacity)
cpdef object     SDL_GetWindowOpacity(SDL_Window window)

cpdef int        SDL_SetWindowModalFor(SDL_Window modal_window, SDL_Window parent_window)
cpdef int        SDL_SetWindowInputFocus(SDL_Window window)

cpdef int        SDL_FlashWindow(SDL_Window window, int operation)

cpdef bint       SDL_IsScreenSaverEnabled()
cpdef void       SDL_EnableScreenSaver()
cpdef void       SDL_DisableScreenSaver()

# OpenGL
cpdef int        SDL_GL_LoadLibrary(str path)
cpdef size_t     SDL_GL_GetProcAddress(str proc)
cpdef void       SDL_GL_UnloadLibrary()
cpdef bint       SDL_GL_ExtensionSupported(str extension)
cpdef void       SDL_GL_ResetAttributes()
cpdef int        SDL_GL_SetAttribute(int attr, int value)
cpdef int        SDL_GL_GetAttribute(int attr)
cpdef SDL_GLContext SDL_GL_CreateContext(SDL_Window window)
cpdef int        SDL_GL_MakeCurrent(SDL_Window window, SDL_GLContext context)
cpdef object     SDL_GL_GetCurrentWindow()
cpdef object     SDL_GL_GetCurrentContext()
cpdef object     SDL_GL_GetDrawableSize(SDL_Window window)
cpdef int        SDL_GL_SetSwapInterval(int interval)
cpdef int        SDL_GL_GetSwapInterval()
cpdef void       SDL_GL_SwapWindow(SDL_Window window)
cpdef void       SDL_GL_DeleteContext(SDL_GLContext context)