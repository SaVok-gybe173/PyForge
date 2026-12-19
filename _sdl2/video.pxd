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

    c_SDL_Window* c_SDL_CreateWindow "SDL_CreateWindow"(const char *title, int x, int y, int w, int h, uint32_t flags)
    void          c_SDL_DestroyWindow "SDL_DestroyWindow" (c_SDL_Window *window)


    int c_SDL_GetNumDisplayModes "SDL_GetNumDisplayModes" (int displayIndex)
    int c_SDL_GetCurrentDisplayMode "SDL_GetCurrentDisplayMode" (int displayIndex, c_SDL_DisplayMode *mode)
    int c_SDL_GetDesktopDisplayMode "GetDesktopDisplayMode" (int displayIndex, c_SDL_DisplayMode *mode)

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

    SDL_WINDOWPOS_UNDEFINED_MASK = 0x1FFF0000
    SDL_WINDOWPOS_UNDEFINED      = 0x1FFF0000
    SDL_WINDOWPOS_CENTERED_MASK  = 0x2FFF0000
    SDL_WINDOWPOS_CENTERED       = 0x2FFF0000

# Объявление Python-класса (augmenting .pxd): поле _ptr объявлено здесь,
# чтобы другие .pyx могли видеть его через cimport.
cdef class SDL_Window:
    cdef c_SDL_Window* _ptr

cpdef unsigned int SDL_WINDOWPOS_UNDEFINED_DISPLAY(unsigned int x)
cpdef unsigned int SDL_WINDOWPOS_CENTERED_DISPLAY(unsigned int x)
cpdef bint         SDL_WINDOWPOS_ISUNDEFINED(unsigned int x)
cpdef bint         SDL_WINDOWPOS_ISCENTERED(unsigned int x)

cpdef SDL_Window SDL_CreateWindow(title, int x, int y, int w, int h, uint32_t flags = *)
cpdef void SDL_DestroyWindow(SDL_Window window)

cdef class SDL_DisplayMode:
    cdef c_SDL_DisplayMode _mode


cpdef int SDL_GetNumDisplayModes(int display_index)

cpdef SDL_DisplayMode SDL_GetCurrentDisplayMode(int display_index)
cpdef SDL_DisplayMode SDL_GetDesktopDisplayMode(int display_index)
