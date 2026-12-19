from libc.stdint cimport uint32_t
from .error cimport SDL_GetError
from .rect cimport SDL_Point

cdef class SDL_DisplayMode:

    def __cinit__(self, format=0, w=0, h=0, refresh_rate=0):
        self._mode.format       = <uint32_t>format
        self._mode.w            = w
        self._mode.h            = h
        self._mode.refresh_rate = refresh_rate
        self._mode.driverdata   = NULL

    @property
    def format(self):
        return self._mode.format
    @format.setter
    def format(self, value):
        self._mode.format = <uint32_t>value

    @property
    def w(self):
        return self._mode.w
    @w.setter
    def w(self, value):
        self._mode.w = value

    @property
    def h(self):
        return self._mode.h
    @h.setter
    def h(self, value):
        self._mode.h = value

    @property
    def refresh_rate(self):
        return self._mode.refresh_rate
    @refresh_rate.setter
    def refresh_rate(self, value):
        self._mode.refresh_rate = value

    def __repr__(self):
        return (f"SDL_DisplayMode(format=0x{self._mode.format:x}, "
                f"w={self._mode.w}, h={self._mode.h}, "
                f"refresh_rate={self._mode.refresh_rate})")

cpdef int SDL_GetNumDisplayModes(int display_index):
    return c_SDL_GetNumDisplayModes(display_index)


cpdef SDL_DisplayMode SDL_GetCurrentDisplayMode(int display_index):
    cdef SDL_DisplayMode result = SDL_DisplayMode()
    if c_SDL_GetCurrentDisplayMode(display_index, &result._mode) != 0:
        raise RuntimeError("SDL_GetCurrentDisplayMode: " + SDL_GetError())
    return result


cpdef SDL_DisplayMode SDL_GetDesktopDisplayMode(int display_index):
    cdef SDL_DisplayMode result = SDL_DisplayMode()
    if c_SDL_GetDesktopDisplayMode(display_index, &result._mode) != 0:
        raise RuntimeError("SDL_GetDesktopDisplayMode: " + SDL_GetError())
    return result


cdef class SDL_Window:

    def __cinit__(self, title, int x, int y, int w, int h, uint32_t flags = 0):
        if isinstance(title, str):
            title = title.encode('utf-8')
        self._ptr = c_SDL_CreateWindow(<const char*>title, x, y, w, h, flags)
        if self._ptr == NULL:
            raise RuntimeError("SDL_CreateWindow failed")

    def __dealloc__(self):
        if self._ptr != NULL:
            c_SDL_DestroyWindow(self._ptr)
            self._ptr = NULL

cpdef SDL_Window SDL_CreateWindow(title, int x, int y, int w, int h, uint32_t flags = 0):
    return SDL_Window(title, x, y, w, h, flags)

cpdef void SDL_DestroyWindow(SDL_Window window):
    window.__dealloc__()

cpdef unsigned int SDL_WINDOWPOS_UNDEFINED_DISPLAY(unsigned int x):
    return c_SDL_WINDOWPOS_UNDEFINED_DISPLAY(x)

cpdef unsigned int SDL_WINDOWPOS_CENTERED_DISPLAY(unsigned int x):
    return c_SDL_WINDOWPOS_CENTERED_DISPLAY(x)

cpdef bint SDL_WINDOWPOS_ISUNDEFINED(unsigned int x):
    return c_SDL_WINDOWPOS_ISUNDEFINED(x) != 0

cpdef bint SDL_WINDOWPOS_ISCENTERED(unsigned int x):
    return c_SDL_WINDOWPOS_ISCENTERED(x) != 0

cpdef int SDL_GetNumVideoDrivers():
    return c_SDL_GetNumVideoDrivers()

cpdef str SDL_GetVideoDriver(int index):
    cdef const char* name = c_SDL_GetVideoDriver(index)
    if name == NULL:
        return ""
    return name.decode('utf-8', 'replace')

cpdef int SDL_VideoInit(driver_name = None):
    if driver_name is None:
        return c_SDL_VideoInit(NULL)
    
    if isinstance(driver_name, str):
        driver_name = driver_name.encode('utf-8')
    return c_SDL_VideoInit(<const char*>driver_name)

cpdef void SDL_VideoQuit():
    c_SDL_VideoQuit()

cpdef str SDL_GetCurrentVideoDriver():
    cdef const char* name = c_SDL_GetCurrentVideoDriver()
    if name == NULL:
        return ""
    return name.decode('utf-8', 'replace')

cpdef int SDL_GetNumVideoDisplays():
    return c_SDL_GetNumVideoDisplays()

cpdef str SDL_GetDisplayName(int displayIndex):
    cdef const char* name = c_SDL_GetDisplayName(displayIndex)
    if name == NULL:
        return ""
    return name.decode('utf-8', 'replace')

#
cpdef size_t SDL_GetClosestDisplayModePtr(int display_index, SDL_DisplayMode mode):
    cdef SDL_DisplayMode closest = SDL_DisplayMode()
    cdef c_SDL_DisplayMode* result = c_SDL_GetClosestDisplayMode(
        display_index, &mode._mode, &closest._mode)
    if result == NULL:
        return 0
    return <size_t>result

cpdef int SDL_GetPointDisplayIndex(object point):
    cdef c_SDL_Point _p

    if isinstance(point, SDL_Point):
        _p.x = <int>(<SDL_Point>point)._point.x
        _p.y = <int>(<SDL_Point>point)._point.y
    elif isinstance(point, (tuple, list)):
        _p.x = <int>point[0]
        _p.y = <int>point[1]
    else:
        _p.x = <int>point.x
        _p.y = <int>point.y

    return c_SDL_GetPointDisplayIndex(&_p)

cpdef bytes SDL_GetWindowICCProfile(SDL_Window window):
    cdef size_t size = 0
    cdef void* ptr

    ptr = c_SDL_GetWindowICCProfile(window._ptr, &size)
    if ptr == NULL: return b''
    data = (<char*>ptr)[:size]
    c_SDL_free(ptr)
    return data