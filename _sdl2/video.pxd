from libc.stdint cimport uint32_t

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

    int c_SDL_GetNumVideoDrivers "SDL_GetNumVideoDrivers"()
    const char* c_SDL_GetVideoDriver "SDL_GetVideoDriver"(int index)

    int c_SDL_VideoInit   "SDL_VideoInit"  (const char *driver_name)
    void c_SDL_VideoQuit  "SDL_VideoQuit"  ()

    const char* c_SDL_GetCurrentVideoDriver "SDL_GetCurrentVideoDriver"()


    c_SDL_Window* c_SDL_CreateWindow "SDL_CreateWindow"(const char *title, int x, int y, int w, int h, uint32_t flags)
    void          c_SDL_DestroyWindow "SDL_DestroyWindow" (c_SDL_Window *window)


    int         c_SDL_GetNumDisplayModes      "SDL_GetNumDisplayModes"    (int displayIndex)
    int         c_SDL_GetCurrentDisplayMode   "SDL_GetCurrentDisplayMode" (int displayIndex, c_SDL_DisplayMode *mode)
    int         c_SDL_GetDesktopDisplayMode   "SDL_GetDesktopDisplayMode" (int displayIndex, c_SDL_DisplayMode *mode)
    const char* c_SDL_GetDisplayName          "SDL_GetDisplayName"        (int displayIndex)
    int         c_SDL_GetNumVideoDisplays     "SDL_GetNumVideoDisplays"   ()

    unsigned int c_SDL_WINDOWPOS_UNDEFINED_DISPLAY "SDL_WINDOWPOS_UNDEFINED_DISPLAY"(unsigned int x)
    unsigned int c_SDL_WINDOWPOS_CENTERED_DISPLAY  "SDL_WINDOWPOS_CENTERED_DISPLAY" (unsigned int x)
    int          c_SDL_WINDOWPOS_ISUNDEFINED       "SDL_WINDOWPOS_ISUNDEFINED"      (unsigned int x)
    int          c_SDL_WINDOWPOS_ISCENTERED        "SDL_WINDOWPOS_ISCENTERED"       (unsigned int x)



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
