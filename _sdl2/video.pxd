from libc.stdint cimport uint32_t, uint16_t

from .rect cimport c_SDL_Rect, c_SDL_Point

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

    unsigned int c_SDL_WINDOWPOS_UNDEFINED_DISPLAY "SDL_WINDOWPOS_UNDEFINED_DISPLAY"(unsigned int x)
    unsigned int c_SDL_WINDOWPOS_CENTERED_DISPLAY  "SDL_WINDOWPOS_CENTERED_DISPLAY" (unsigned int x)
    int          c_SDL_WINDOWPOS_ISUNDEFINED       "SDL_WINDOWPOS_ISUNDEFINED"      (unsigned int x)
    int          c_SDL_WINDOWPOS_ISCENTERED        "SDL_WINDOWPOS_ISCENTERED"       (unsigned int x)

    int c_SDL_GetNumVideoDrivers "SDL_GetNumVideoDrivers"()
    const char* c_SDL_GetVideoDriver "SDL_GetVideoDriver"(int index)

    int c_SDL_VideoInit   "SDL_VideoInit"  (const char *driver_name)
    void c_SDL_VideoQuit  "SDL_VideoQuit"  ()

    const char* c_SDL_GetCurrentVideoDriver "SDL_GetCurrentVideoDriver"()
    int         c_SDL_GetNumVideoDisplays   "SDL_GetNumVideoDisplays"   ()

    const char* c_SDL_GetDisplayName        "SDL_GetDisplayName"        (int displayIndex)
    int         c_SDL_GetDisplayBounds      "SDL_GetDisplayBounds"      (int displayIndex, c_SDL_Rect * rect)
    int         c_SDL_GetDisplayUsableBounds"SDL_GetDisplayUsableBounds"(int displayIndex, c_SDL_Rect * rect)
    int         c_SDL_GetDisplayDPI         "SDL_GetDisplayDPI"(int displayIndex, float * ddpi, float * hdpi, float * vdpi)
    int         c_SDL_GetDisplayOrientation "SDL_GetDisplayOrientation" (int displayIndex)
    int         c_SDL_GetNumDisplayModes      "SDL_GetNumDisplayModes"    (int displayIndex)
    int         SDL_GetDisplayMode(int displayIndex, int modeIndex, c_SDL_DisplayMode * mode)

    int         c_SDL_GetDesktopDisplayMode   "SDL_GetDesktopDisplayMode" (int displayIndex, c_SDL_DisplayMode *mode)
    int         c_SDL_GetCurrentDisplayMode   "SDL_GetCurrentDisplayMode" (int displayIndex, c_SDL_DisplayMode *mode)
    c_SDL_DisplayMode* c_SDL_GetClosestDisplayMode "SDL_GetClosestDisplayMode" (int displayIndex, const c_SDL_DisplayMode *mode, c_SDL_DisplayMode *closest)

    int c_SDL_GetPointDisplayIndex "SDL_GetPointDisplayIndex"   (const c_SDL_Point *point)
    int c_SDL_GetRectDisplayIndex "SDL_GetRectDisplayIndex"     (const c_SDL_Rect * rect)
    int c_SDL_GetWindowDisplayIndex "SDL_GetWindowDisplayIndex" (c_SDL_Window * window)

    int c_SDL_SetWindowDisplayMode "SDL_SetWindowDisplayMode"   (c_SDL_Window * window, const c_SDL_DisplayMode * mode)
    int cSDL_GetWindowDisplayMode "SDL_GetWindowDisplayMode"    (c_SDL_Window * window, c_SDL_DisplayMode * mode)

    void*  c_SDL_GetWindowICCProfile "SDL_GetWindowICCProfile" (c_SDL_Window *window, size_t *size)
    
    uint32_t c_SDL_GetWindowPixelFormat "SDL_GetWindowPixelFormat"(c_SDL_Window * window)


    c_SDL_Window* c_SDL_CreateWindow "SDL_CreateWindow"         (const char *title, int x, int y, int w, int h, uint32_t flags)
    c_SDL_Window* c_SDL_CreateWindowFrom "SDL_CreateWindowFrom" (const void *data)

    uint32_t c_SDL_GetWindowID "SDL_GetWindowID"                (c_SDL_Window * window)
    c_SDL_Window* c_SDL_GetWindowFromID "SDL_GetWindowFromID"   (uint32_t id)

    uint32_t c_SDL_GetWindowFlags "SDL_GetWindowFlags"          (c_SDL_Window * window)

    void c_SDL_SetWindowTitle "SDL_SetWindowTitle"              (c_SDL_Window * window, const char *title)
    const char* c_SDL_GetWindowTitle "SDL_GetWindowTitle"       (c_SDL_Window * window)

    void c_SDL_SetWindowIcon "SDL_SetWindowIcon"                (c_SDL_Window * window, c_SDL_Surface * icon)

    void* c_SDL_SetWindowData "SDL_SetWindowData"               (c_SDL_Window * window, const char *name, void *userdata)
    void* c_SDL_GetWindowData "SDL_GetWindowData"               (c_SDL_Window * window, const char *name)

    void c_SDL_SetWindowPosition "SDL_SetWindowPosition"        (c_SDL_Window * window, int x, int y)
    void c_SDL_GetWindowPosition  "SDL_GetWindowPosition"       (c_SDL_Window * window, int *x, int *y)

    void c_SDL_SetWindowSize "SDL_SetWindowSize"                (c_SDL_Window * window, int w, int h)
    void c_SDL_GetWindowSize "SDL_GetWindowSize"                (c_SDL_Window * window, int *w, int *h)
    int c_SDL_GetWindowBordersSize "SDL_GetWindowBordersSize"   (c_SDL_Window * window, int *top, int *left, int *bottom, int *right)
    void c_SDL_GetWindowSizeInPixels "SDL_GetWindowSizeInPixels"(c_SDL_Window * window, int *w, int *h)
    void c_SDL_SetWindowMinimumSize "SDL_SetWindowMinimumSize"  (c_SDL_Window * window, int min_w, int min_h)
    void c_SDL_GetWindowMinimumSize "SDL_GetWindowMinimumSize"  (c_SDL_Window * window, int *w, int *h)
    void c_SDL_SetWindowMaximumSize "SDL_SetWindowMaximumSize"  (c_SDL_Window * window, int max_w, int max_h)
    void c_SDL_GetWindowMaximumSize "SDL_GetWindowMaximumSize"  (c_SDL_Window * window, int *w, int *h)

    void c_SDL_SetWindowBordered "SDL_SetWindowBordered"        (c_SDL_Window * window, int bordered)
    void c_SDL_SetWindowResizable "SDL_SetWindowResizable"      (c_SDL_Window * window, int resizable)
    void SDL_SetWindowAlwaysOnTop(c_SDL_Window * window, int on_top)

    void SDL_ShowWindow(c_SDL_Window * window)
    void SDL_HideWindow(c_SDL_Window * window)
    void SDL_RaiseWindow(c_SDL_Window * window)
    void SDL_MaximizeWindow(c_SDL_Window * window)
    void SDL_MinimizeWindow(c_SDL_Window * window)
    void SDL_RestoreWindow(c_SDL_Window * window)

    int SDL_SetWindowFullscreen(c_SDL_Window * window, uint32_t flags)

    int SDL_HasWindowSurface(c_SDL_Window *window)
    c_SDL_Surface* SDL_GetWindowSurface(c_SDL_Window * window)
    int SDL_UpdateWindowSurface(c_SDL_Window * window)
    int SDL_UpdateWindowSurfaceRects(c_SDL_Window * window, const c_SDL_Rect * rects, int numrects)
    int SDL_DestroyWindowSurface(c_SDL_Window *window)

    void SDL_SetWindowGrab(c_SDL_Window * window, int grabbed)
    void SDL_SetWindowKeyboardGrab(c_SDL_Window * window, int grabbed)
    void SDL_SetWindowMouseGrab(c_SDL_Window * window, int grabbed)
    int SDL_GetWindowGrab(c_SDL_Window * window)
    int SDL_GetWindowKeyboardGrab(c_SDL_Window * window)
    int SDL_GetWindowMouseGrab(c_SDL_Window * window)
    c_SDL_Window* SDL_GetGrabbedWindow()

    int SDL_SetWindowMouseRect(c_SDL_Window * window, const c_SDL_Rect * rect)
    c_SDL_Rect*  SDL_GetWindowMouseRect(c_SDL_Window * window)
    int SDL_SetWindowBrightness(c_SDL_Window * window, float brightness)
    float SDL_GetWindowBrightness(c_SDL_Window * window)

    int SDL_SetWindowOpacity(c_SDL_Window * window, float opacity)
    int SDL_GetWindowOpacity(c_SDL_Window * window, float * out_opacity)

    int SDL_SetWindowModalFor(c_SDL_Window * modal_window, c_SDL_Window * parent_window)
    int SDL_SetWindowInputFocus(c_SDL_Window * window)

    int SDL_SetWindowGammaRamp(SDL_Window * window, const uint16_t * red, const uint16_t * green, const uint16_t * blue)
    int SDL_GetWindowGammaRamp(SDL_Window * window, uint16_t * red, uint16_t * green, uint16_t * blue)

    int SDL_HitTest(c_SDL_Window *win, const c_SDL_Point *area, void *data)
    int SDL_SetWindowHitTest(c_SDL_Window * window, SDL_HitTest callback, void *callback_data)

    int SDL_FlashWindow(c_SDL_Window * window, int operation)
    void c_SDL_DestroyWindow "SDL_DestroyWindow" (c_SDL_Window *window)
    int SDL_IsScreenSaverEnabled()
    void SDL_EnableScreenSaver()
    void SDL_DisableScreenSaver()

    int SDL_GL_LoadLibrary(const char *path)
    void* SDL_GL_GetProcAddress(const char *proc)
    void SDL_GL_UnloadLibrary()
    int SDL_GL_ExtensionSupported(const char *extension)
    void SDL_GL_ResetAttributes()
    int SDL_GL_SetAttribute(int attr, int value)
    int SDL_GL_GetAttribute(int attr, int *value)
    SDL_GLContext SDL_GL_CreateContext(c_SDL_Window *window)
    int SDL_GL_MakeCurrent(c_SDL_Window * window, SDL_GLContext context)
    c_SDL_Window* SDL_GL_GetCurrentWindow()
    SDL_GLContext SDL_GL_GetCurrentContext()
    void SDL_GL_GetDrawableSize(c_SDL_Window * window, int *w, int *h)
    int SDL_GL_SetSwapInterval(int interval)
    int SDL_GL_GetSwapInterval()
    void SDL_GL_SwapWindow(c_SDL_Window * window)
    void SDL_GL_DeleteContext(SDL_GLContext context)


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

    # Используется, чтобы показать, что вам неважно, в каком положении находится окно.
    SDL_WINDOWPOS_UNDEFINED_MASK = 0x1FFF0000
    SDL_WINDOWPOS_UNDEFINED      = 0x1FFF0000
    # Используется для указания того, что окно должно быть расположено по центру.
    SDL_WINDOWPOS_CENTERED_MASK  = 0x2FFF0000
    SDL_WINDOWPOS_CENTERED       = 0x2FFF0000

    # Подтип события для событий окна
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

    # Подтип события для событий отображения
    SDL_DISPLAYEVENT_NONE           = 0
    SDL_DISPLAYEVENT_ORIENTATION    = 1
    SDL_DISPLAYEVENT_CONNECTED      = 2
    SDL_DISPLAYEVENT_DISCONNECTED   = 3
    SDL_DISPLAYEVENT_MOVED          = 4

    # Ориентация дисплея
    SDL_ORIENTATION_UNKNOWN         = 0
    SDL_ORIENTATION_LANDSCAPE       = 1
    SDL_ORIENTATION_LANDSCAPE_FLIPPED=2
    SDL_ORIENTATION_PORTRAIT        = 3
    SDL_ORIENTATION_PORTRAIT_FLIPPED= 4

    # Процесс установки оконных отливов

    SDL_FLASH_CANCEL                = 0
    SDL_FLASH_BRIEFLY               = 1
    SDL_FLASH_UNTIL_FOCUSED         = 2

    # SDL_GLattr
    SDL_GL_RED_SIZE                 = 0
    SDL_GL_GREEN_SIZE               = 1
    SDL_GL_BLUE_SIZE                = 2
    SDL_GL_ALPHA_SIZE               = 3
    SDL_GL_BUFFER_SIZE              = 4
    SDL_GL_DOUBLEBUFFER             = 5
    SDL_GL_DEPTH_SIZE               = 6
    SDL_GL_STENCIL_SIZE             = 7
    SDL_GL_ACCUM_RED_SIZE           = 8
    SDL_GL_ACCUM_GREEN_SIZE         = 9
    SDL_GL_ACCUM_BLUE_SIZE          = 10
    SDL_GL_ACCUM_ALPHA_SIZE         = 11
    SDL_GL_STEREO                   = 12
    SDL_GL_MULTISAMPLEBUFFERS       = 13
    SDL_GL_MULTISAMPLESAMPLES       = 14
    SDL_GL_ACCELERATED_VISUAL       = 15
    SDL_GL_RETAINED_BACKING         = 16
    SDL_GL_CONTEXT_MAJOR_VERSION    = 17
    SDL_GL_CONTEXT_MINOR_VERSION    = 18
    SDL_GL_CONTEXT_EGL              = 19
    SDL_GL_CONTEXT_FLAGS            = 20
    SDL_GL_CONTEXT_PROFILE_MASK     = 21
    SDL_GL_SHARE_WITH_CURRENT_CONTEXT = 22
    SDL_GL_FRAMEBUFFER_SRGB_CAPABLE   = 23
    SDL_GL_CONTEXT_RELEASE_BEHAVIOR   = 24
    SDL_GL_CONTEXT_RESET_NOTIFICATION = 25
    SDL_GL_CONTEXT_NO_ERROR           = 26
    SDL_GL_FLOATBUFFERS               = 27

    # SDL_GLprofile
    SDL_GL_CONTEXT_PROFILE_CORE           = 0x0001
    SDL_GL_CONTEXT_PROFILE_COMPATIBILITY  = 0x0002
    SDL_GL_CONTEXT_PROFILE_ES             = 0x0004
    
    # SDL_GLcontextFlag
    SDL_GL_CONTEXT_DEBUG_FLAG              = 0x0001
    SDL_GL_CONTEXT_FORWARD_COMPATIBLE_FLAG = 0x0002
    SDL_GL_CONTEXT_ROBUST_ACCESS_FLAG      = 0x0004
    SDL_GL_CONTEXT_RESET_ISOLATION_FLAG    = 0x0008

    # SDL_GLcontextReleaseFlag
    SDL_GL_CONTEXT_RELEASE_BEHAVIOR_NONE   = 0x0000
    SDL_GL_CONTEXT_RELEASE_BEHAVIOR_FLUSH  = 0x0001

    # SDL_GLContextResetNotification
    SDL_GL_CONTEXT_RESET_NO_NOTIFICATION = 0x0000
    SDL_GL_CONTEXT_RESET_LOSE_CONTEXT    = 0x0001

    # SDL_HitTestResult
    SDL_HITTEST_NORMAL                   = 0
    SDL_HITTEST_DRAGGABLE                = 1
    SDL_HITTEST_RESIZE_TOPLEFT           = 2
    SDL_HITTEST_RESIZE_TOP               = 3
    SDL_HITTEST_RESIZE_TOPRIGHT          = 4
    SDL_HITTEST_RESIZE_RIGHT             = 5
    SDL_HITTEST_RESIZE_BOTTOMRIGHT       = 6
    SDL_HITTEST_RESIZE_BOTTOM            = 7
    SDL_HITTEST_RESIZE_BOTTOMLEFT        = 8
    SDL_HITTEST_RESIZE_LEFT              = 9



# Объявление Python-класса (augmenting .pxd): поле _ptr объявлено здесь,
# чтобы другие .pyx могли видеть его через cimport.
cdef class SDL_Window:
    cdef c_SDL_Window* _ptr

cdef class SDL_DisplayMode:
    cdef c_SDL_DisplayMode _mode

cpdef unsigned int SDL_WINDOWPOS_UNDEFINED_DISPLAY(unsigned int x)
cpdef unsigned int SDL_WINDOWPOS_CENTERED_DISPLAY(unsigned int x)
cpdef bint         SDL_WINDOWPOS_ISUNDEFINED(unsigned int x)
cpdef bint         SDL_WINDOWPOS_ISCENTERED(unsigned int x)

cdef class SDL_GLContext:
    cdef void* _ptr

cpdef int SDL_GetNumVideoDrivers()
cpdef str SDL_GetVideoDriver(int index)

cpdef int SDL_VideoInit(driver_name = *)
cpdef void SDL_VideoQuit()

cpdef str SDL_GetCurrentVideoDriver()

cpdef int SDL_GetNumVideoDisplays()
cpdef str SDL_GetDisplayName(int displayIndex)

cpdef SDL_Window SDL_CreateWindow(title, int x, int y, int w, int h, uint32_t flags = *)
cpdef void SDL_DestroyWindow(SDL_Window window)

cpdef int SDL_GetNumDisplayModes(int display_index)

cpdef SDL_DisplayMode SDL_GetCurrentDisplayMode(int display_index)
cpdef SDL_DisplayMode SDL_GetDesktopDisplayMode(int display_index)

cpdef size_t SDL_GetClosestDisplayModePtr(int display_index, SDL_DisplayMode mode)
cpdef int SDL_GetPointDisplayIndex(object point)

cpdef bytes SDL_GetWindowICCProfile(SDL_Window window)