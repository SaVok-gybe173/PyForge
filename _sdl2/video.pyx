from libc.stdint cimport uint32_t, uint16_t
from cpython.mem cimport PyMem_Malloc, PyMem_Free
from .error cimport SDL_GetError
from .rect cimport SDL_Point, SDL_Rect, c_SDL_Rect, c_SDL_Point, _fill_rect
from .surface cimport SDL_Surface, _wrap_surface

cdef class SDL_DisplayMode:
    def __cinit__(self, format=0, w=0, h=0, refresh_rate=0):
        self._mode.format = <uint32_t>format
        self._mode.w = w
        self._mode.h = h
        self._mode.refresh_rate = refresh_rate
        self._mode.driverdata = NULL

    @property
    def format(self): return self._mode.format
    @format.setter
    def format(self, v): self._mode.format = <uint32_t>v

    @property
    def w(self): return self._mode.w
    @w.setter
    def w(self, v): self._mode.w = v

    @property
    def h(self): return self._mode.h
    @h.setter
    def h(self, v): self._mode.h = v

    @property
    def refresh_rate(self): return self._mode.refresh_rate
    @refresh_rate.setter
    def refresh_rate(self, v): self._mode.refresh_rate = v

    def __repr__(self):
        return (f"SDL_DisplayMode(format=0x{self._mode.format:x}, "
                f"w={self._mode.w}, h={self._mode.h}, "
                f"refresh_rate={self._mode.refresh_rate})")


cdef class SDL_Window:
    def __cinit__(self, title=None, int x=0, int y=0, int w=0, int h=0, uint32_t flags=0):
        self._ptr = NULL
        self._owns_ptr = False
        if title is None:
            return
        if isinstance(title, str):
            title = title.encode('utf-8')
        self._ptr = c_SDL_CreateWindow(<const char*>title, x, y, w, h, flags)
        if self._ptr == NULL:
            raise RuntimeError("SDL_CreateWindow failed: " + SDL_GetError())
        self._owns_ptr = True

    def __dealloc__(self):
        if self._ptr != NULL and self._owns_ptr:
            c_SDL_DestroyWindow(self._ptr)
        self._ptr = NULL
        self._owns_ptr = False
        

cdef class SDL_GLContext:
    def __cinit__(self):
        self._ptr = NULL

    @staticmethod
    cdef SDL_GLContext _wrap(void* ptr):
        cdef SDL_GLContext c = SDL_GLContext()
        c._ptr = ptr
        return c

    def __bool__(self):
        return self._ptr != NULL

    def __repr__(self):
        return f"SDL_GLContext(0x{<size_t>self._ptr:x})"


# WINDOWPOS

cpdef unsigned int SDL_WINDOWPOS_UNDEFINED_DISPLAY(unsigned int x):
    return c_SDL_WINDOWPOS_UNDEFINED_DISPLAY(x)

cpdef unsigned int SDL_WINDOWPOS_CENTERED_DISPLAY(unsigned int x):
    return c_SDL_WINDOWPOS_CENTERED_DISPLAY(x)

cpdef bint SDL_WINDOWPOS_ISUNDEFINED(unsigned int x):
    return c_SDL_WINDOWPOS_ISUNDEFINED(x) != 0

cpdef bint SDL_WINDOWPOS_ISCENTERED(unsigned int x):
    return c_SDL_WINDOWPOS_ISCENTERED(x) != 0


# VIDEO SUBSYSTEM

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


# DISPLAYS

cpdef str SDL_GetDisplayName(int displayIndex):
    cdef const char* name = c_SDL_GetDisplayName(displayIndex)
    if name == NULL:
        return ""
    return name.decode('utf-8', 'replace')


cpdef object SDL_GetDisplayBounds(int displayIndex):
    cdef c_SDL_Rect r
    cdef int rc = c_SDL_GetDisplayBounds(displayIndex, &r)
    if rc != 0:
        raise RuntimeError("SDL_GetDisplayBounds: " + SDL_GetError())
    return SDL_Rect(r.x, r.y, r.w, r.h)


cpdef object SDL_GetDisplayUsableBounds(int displayIndex):
    cdef c_SDL_Rect r
    cdef int rc = c_SDL_GetDisplayUsableBounds(displayIndex, &r)
    if rc != 0:
        raise RuntimeError("SDL_GetDisplayUsableBounds: " + SDL_GetError())
    return SDL_Rect(r.x, r.y, r.w, r.h)


cpdef object SDL_GetDisplayDPI(int displayIndex):
    cdef float ddpi = 0.0, hdpi = 0.0, vdpi = 0.0
    cdef int rc = c_SDL_GetDisplayDPI(displayIndex, &ddpi, &hdpi, &vdpi)
    if rc != 0:
        raise RuntimeError("SDL_GetDisplayDPI: " + SDL_GetError())
    return (ddpi, hdpi, vdpi)


cpdef int SDL_GetDisplayOrientation(int displayIndex):
    return c_SDL_GetDisplayOrientation(displayIndex)


cpdef int SDL_GetNumDisplayModes(int displayIndex):
    return c_SDL_GetNumDisplayModes(displayIndex)


cpdef SDL_DisplayMode SDL_GetDisplayMode(int displayIndex, int mode_index):
    cdef SDL_DisplayMode result = SDL_DisplayMode()
    if c_SDL_GetDisplayMode(displayIndex, mode_index, &result._mode) != 0:
        raise RuntimeError("SDL_GetDisplayMode: " + SDL_GetError())
    return result


cpdef SDL_DisplayMode SDL_GetCurrentDisplayMode(int displayIndex):
    cdef SDL_DisplayMode result = SDL_DisplayMode()
    if c_SDL_GetCurrentDisplayMode(displayIndex, &result._mode) != 0:
        raise RuntimeError("SDL_GetCurrentDisplayMode: " + SDL_GetError())
    return result


cpdef SDL_DisplayMode SDL_GetDesktopDisplayMode(int displayIndex):
    cdef SDL_DisplayMode result = SDL_DisplayMode()
    if c_SDL_GetDesktopDisplayMode(displayIndex, &result._mode) != 0:
        raise RuntimeError("SDL_GetDesktopDisplayMode: " + SDL_GetError())
    return result


cpdef object SDL_GetClosestDisplayMode(int displayIndex, SDL_DisplayMode mode):
    cdef SDL_DisplayMode closest = SDL_DisplayMode()
    cdef c_SDL_DisplayMode* result = c_SDL_GetClosestDisplayMode(
        displayIndex, &mode._mode, &closest._mode)
    if result == NULL:
        return None
    return closest


cpdef size_t SDL_GetClosestDisplayModePtr(int displayIndex, SDL_DisplayMode mode):
    cdef SDL_DisplayMode closest = SDL_DisplayMode()
    cdef c_SDL_DisplayMode* result = c_SDL_GetClosestDisplayMode(
        displayIndex, &mode._mode, &closest._mode)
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


cpdef int SDL_GetRectDisplayIndex(object rect_obj):
    cdef c_SDL_Rect _r
    _fill_rect(&_r, rect_obj)
    return c_SDL_GetRectDisplayIndex(&_r)


cpdef int SDL_GetWindowDisplayIndex(SDL_Window window):
    return c_SDL_GetWindowDisplayIndex(window._ptr)


cpdef void SDL_SetWindowDisplayMode(SDL_Window window, SDL_DisplayMode mode):
    if c_SDL_SetWindowDisplayMode(window._ptr, &mode._mode) != 0:
        raise RuntimeError("SDL_SetWindowDisplayMode: " + SDL_GetError())


cpdef SDL_DisplayMode SDL_GetWindowDisplayMode(SDL_Window window):
    cdef SDL_DisplayMode result = SDL_DisplayMode()
    if c_SDL_GetWindowDisplayMode(window._ptr, &result._mode) != 0:
        raise RuntimeError("SDL_GetWindowDisplayMode: " + SDL_GetError())
    return result


cpdef bytes SDL_GetWindowICCProfile(SDL_Window window):
    cdef size_t size = 0
    cdef void* ptr = c_SDL_GetWindowICCProfile(window._ptr, &size)
    if ptr == NULL:
        return b''
    data = (<char*>ptr)[:size]
    c_SDL_free(ptr)
    return data


cpdef uint32_t SDL_GetWindowPixelFormat(SDL_Window window):
    return c_SDL_GetWindowPixelFormat(window._ptr)


# WINDOW CREATION & PROPERTIES

cpdef SDL_Window SDL_CreateWindow(title, int x, int y, int w, int h, uint32_t flags = 0):
    return SDL_Window(title, x, y, w, h, flags)


cpdef SDL_Window SDL_CreateWindowFrom(object data):
    """Создать окно из чужого native handle (например, HWND на Windows).

    data — целое число (адрес) или bytes-like, из которого берётся адрес.
    """
    cdef const void* ptr_data = NULL
    if data is None:
        ptr_data = NULL
    elif isinstance(data, int):
        ptr_data = <const void*><size_t>data
    else:
        ptr_data = <const void*>data

    cdef c_SDL_Window* ptr = c_SDL_CreateWindowFrom(ptr_data)
    if ptr == NULL:
        raise RuntimeError("SDL_CreateWindowFrom: " + SDL_GetError())

    cdef SDL_Window result = SDL_Window.__new__(SDL_Window)
    result._ptr = ptr
    return result


cpdef void SDL_DestroyWindow(SDL_Window window):
    if window._ptr != NULL:
        c_SDL_DestroyWindow(window._ptr)
        window._ptr = NULL


cpdef uint32_t SDL_GetWindowID(SDL_Window window):
    return c_SDL_GetWindowID(window._ptr)


cpdef object SDL_GetWindowFromID(uint32_t id):
    cdef c_SDL_Window* ptr = c_SDL_GetWindowFromID(id)
    if ptr == NULL:
        return None
    cdef SDL_Window w = SDL_Window.__new__(SDL_Window)
    w._ptr = ptr
    return w


cpdef uint32_t SDL_GetWindowFlags(SDL_Window window):
    return c_SDL_GetWindowFlags(window._ptr)


cpdef void SDL_SetWindowTitle(SDL_Window window, str title):
    c_SDL_SetWindowTitle(window._ptr, title.encode('utf-8'))


cpdef str SDL_GetWindowTitle(SDL_Window window):
    cdef const char* t = c_SDL_GetWindowTitle(window._ptr)
    if t == NULL:
        return ""
    return t.decode('utf-8', 'replace')

cpdef void SDL_SetWindowIcon(SDL_Window window, SDL_Surface icon):
    """Устанавливает иконку окна. icon должен жить, пока окно использует её."""
    if icon is None:
        raise ValueError("icon cannot be None")
    if window._ptr == NULL:
        raise RuntimeError("SDL_Window has been freed")
    if icon._ptr == NULL:
        raise RuntimeError("SDL_Surface has been freed")
    c_SDL_SetWindowIcon(window._ptr, icon._ptr)


cpdef bint SDL_HasWindowSurface(SDL_Window window):
    if window._ptr == NULL:
        raise RuntimeError("SDL_Window has been freed")
    return c_SDL_HasWindowSurface(window._ptr) != 0


cpdef SDL_Surface SDL_GetWindowSurface(SDL_Window window):
    """Возвращает surface окна (SDL-управляемый, НЕ освобождать вручную)."""
    if window._ptr == NULL:
        raise RuntimeError("SDL_Window has been freed")
    cdef c_SDL_Surface* ptr = c_SDL_GetWindowSurface(window._ptr)
    if ptr == NULL:
        raise RuntimeError("SDL_GetWindowSurface: " + SDL_GetError())
    return _wrap_surface(ptr, False)


cpdef int SDL_UpdateWindowSurface(SDL_Window window):
    if window._ptr == NULL:
        raise RuntimeError("SDL_Window has been freed")
    return c_SDL_UpdateWindowSurface(window._ptr)


cpdef int SDL_UpdateWindowSurfaceRects(SDL_Window window, list rects):
    if window._ptr == NULL:
        raise RuntimeError("SDL_Window has been freed")
    cdef int n = len(rects)
    if n == 0:
        return 0
    cdef c_SDL_Rect* arr = <c_SDL_Rect*>PyMem_Malloc(n * sizeof(c_SDL_Rect))
    if arr == NULL:
        raise MemoryError()
    cdef int i
    try:
        for i in range(n):
            r = rects[i]
            _fill_rect(&arr[i], r)
        return c_SDL_UpdateWindowSurfaceRects(window._ptr, arr, n)
    finally:
        PyMem_Free(arr)


cpdef int SDL_DestroyWindowSurface(SDL_Window window):
    if window._ptr == NULL:
        raise RuntimeError("SDL_Window has been freed")
    return c_SDL_DestroyWindowSurface(window._ptr)

cpdef void SDL_SetWindowPosition(SDL_Window window, int x, int y):
    c_SDL_SetWindowPosition(window._ptr, x, y)


cpdef object SDL_GetWindowPosition(SDL_Window window):
    cdef int x = 0, y = 0
    c_SDL_GetWindowPosition(window._ptr, &x, &y)
    return (x, y)


cpdef void SDL_SetWindowSize(SDL_Window window, int w, int h):
    c_SDL_SetWindowSize(window._ptr, w, h)


cpdef object SDL_GetWindowSize(SDL_Window window):
    cdef int w = 0, h = 0
    c_SDL_GetWindowSize(window._ptr, &w, &h)
    return (w, h)


cpdef object SDL_GetWindowBordersSize(SDL_Window window):
    cdef int top = 0, left = 0, bottom = 0, right = 0
    if c_SDL_GetWindowBordersSize(window._ptr, &top, &left, &bottom, &right) != 0:
        raise RuntimeError("SDL_GetWindowBordersSize: " + SDL_GetError())
    return (top, left, bottom, right)


cpdef object SDL_GetWindowSizeInPixels(SDL_Window window):
    cdef int w = 0, h = 0
    c_SDL_GetWindowSizeInPixels(window._ptr, &w, &h)
    return (w, h)


cpdef void SDL_SetWindowMinimumSize(SDL_Window window, int min_w, int min_h):
    c_SDL_SetWindowMinimumSize(window._ptr, min_w, min_h)


cpdef object SDL_GetWindowMinimumSize(SDL_Window window):
    cdef int w = 0, h = 0
    c_SDL_GetWindowMinimumSize(window._ptr, &w, &h)
    return (w, h)


cpdef void SDL_SetWindowMaximumSize(SDL_Window window, int max_w, int max_h):
    c_SDL_SetWindowMaximumSize(window._ptr, max_w, max_h)


cpdef object SDL_GetWindowMaximumSize(SDL_Window window):
    cdef int w = 0, h = 0
    c_SDL_GetWindowMaximumSize(window._ptr, &w, &h)
    return (w, h)


cpdef void SDL_SetWindowBordered(SDL_Window window, bint bordered):
    c_SDL_SetWindowBordered(window._ptr, 1 if bordered else 0)


cpdef void SDL_SetWindowResizable(SDL_Window window, bint resizable):
    c_SDL_SetWindowResizable(window._ptr, 1 if resizable else 0)


cpdef void SDL_SetWindowAlwaysOnTop(SDL_Window window, bint on_top):
    c_SDL_SetWindowAlwaysOnTop(window._ptr, 1 if on_top else 0)


cpdef void SDL_ShowWindow(SDL_Window window):
    c_SDL_ShowWindow(window._ptr)

cpdef void SDL_HideWindow(SDL_Window window):
    c_SDL_HideWindow(window._ptr)

cpdef void SDL_RaiseWindow(SDL_Window window):
    c_SDL_RaiseWindow(window._ptr)

cpdef void SDL_MaximizeWindow(SDL_Window window):
    c_SDL_MaximizeWindow(window._ptr)

cpdef void SDL_MinimizeWindow(SDL_Window window):
    c_SDL_MinimizeWindow(window._ptr)

cpdef void SDL_RestoreWindow(SDL_Window window):
    c_SDL_RestoreWindow(window._ptr)


cpdef int SDL_SetWindowFullscreen(SDL_Window window, uint32_t flags):
    return c_SDL_SetWindowFullscreen(window._ptr, flags)


cpdef void SDL_SetWindowGrab(SDL_Window window, bint grabbed):
    c_SDL_SetWindowGrab(window._ptr, 1 if grabbed else 0)

cpdef void SDL_SetWindowKeyboardGrab(SDL_Window window, bint grabbed):
    c_SDL_SetWindowKeyboardGrab(window._ptr, 1 if grabbed else 0)

cpdef void SDL_SetWindowMouseGrab(SDL_Window window, bint grabbed):
    c_SDL_SetWindowMouseGrab(window._ptr, 1 if grabbed else 0)

cpdef bint SDL_GetWindowGrab(SDL_Window window):
    return c_SDL_GetWindowGrab(window._ptr) != 0

cpdef bint SDL_GetWindowKeyboardGrab(SDL_Window window):
    return c_SDL_GetWindowKeyboardGrab(window._ptr) != 0

cpdef bint SDL_GetWindowMouseGrab(SDL_Window window):
    return c_SDL_GetWindowMouseGrab(window._ptr) != 0


cpdef object SDL_GetGrabbedWindow():
    cdef c_SDL_Window* ptr = c_SDL_GetGrabbedWindow()
    if ptr == NULL:
        return None
    cdef SDL_Window w = SDL_Window.__new__(SDL_Window)
    w._ptr = ptr
    return w


cpdef int SDL_SetWindowMouseRect(SDL_Window window, object rect_obj):
    cdef c_SDL_Rect r
    if rect_obj is None:
        return c_SDL_SetWindowMouseRect(window._ptr, NULL)
    _fill_rect(&r, rect_obj)
    return c_SDL_SetWindowMouseRect(window._ptr, &r)


cpdef object SDL_GetWindowMouseRect(SDL_Window window):
    cdef c_SDL_Rect* r = c_SDL_GetWindowMouseRect(window._ptr)
    if r == NULL:
        return None
    return SDL_Rect(r.x, r.y, r.w, r.h)


cpdef int SDL_SetWindowBrightness(SDL_Window window, float brightness):
    return c_SDL_SetWindowBrightness(window._ptr, brightness)


cpdef float SDL_GetWindowBrightness(SDL_Window window):
    return c_SDL_GetWindowBrightness(window._ptr)


cpdef int SDL_SetWindowOpacity(SDL_Window window, float opacity):
    return c_SDL_SetWindowOpacity(window._ptr, opacity)


cpdef object SDL_GetWindowOpacity(SDL_Window window):
    cdef float op = 0.0
    cdef int rc = c_SDL_GetWindowOpacity(window._ptr, &op)
    if rc != 0:
        raise RuntimeError("SDL_GetWindowOpacity: " + SDL_GetError())
    return op


cpdef int SDL_SetWindowModalFor(SDL_Window modal_window, SDL_Window parent_window):
    return c_SDL_SetWindowModalFor(modal_window._ptr, parent_window._ptr)


cpdef int SDL_SetWindowInputFocus(SDL_Window window):
    return c_SDL_SetWindowInputFocus(window._ptr)


cpdef int SDL_FlashWindow(SDL_Window window, int operation):
    return c_SDL_FlashWindow(window._ptr, operation)


cpdef bint SDL_IsScreenSaverEnabled():
    return c_SDL_IsScreenSaverEnabled() != 0

cpdef void SDL_EnableScreenSaver():
    c_SDL_EnableScreenSaver()

cpdef void SDL_DisableScreenSaver():
    c_SDL_DisableScreenSaver()


# OpenGL

cpdef int SDL_GL_LoadLibrary(str path):
    if path is None:
        return c_SDL_GL_LoadLibrary(NULL)
    return c_SDL_GL_LoadLibrary(path.encode('utf-8'))


cpdef size_t SDL_GL_GetProcAddress(str proc):
    return <size_t>c_SDL_GL_GetProcAddress(proc.encode('utf-8'))


cpdef void SDL_GL_UnloadLibrary():
    c_SDL_GL_UnloadLibrary()


cpdef bint SDL_GL_ExtensionSupported(str extension):
    return c_SDL_GL_ExtensionSupported(extension.encode('utf-8')) != 0


cpdef void SDL_GL_ResetAttributes():
    c_SDL_GL_ResetAttributes()


cpdef int SDL_GL_SetAttribute(int attr, int value):
    return c_SDL_GL_SetAttribute(attr, value)


cpdef int SDL_GL_GetAttribute(int attr):
    cdef int value = 0
    if c_SDL_GL_GetAttribute(attr, &value) != 0:
        raise RuntimeError("SDL_GL_GetAttribute: " + SDL_GetError())
    return value


cpdef SDL_GLContext SDL_GL_CreateContext(SDL_Window window):
    cdef void* ptr = c_SDL_GL_CreateContext(window._ptr)
    if ptr == NULL:
        raise RuntimeError("SDL_GL_CreateContext: " + SDL_GetError())
    return SDL_GLContext._wrap(ptr)


cpdef int SDL_GL_MakeCurrent(SDL_Window window, SDL_GLContext context):
    return c_SDL_GL_MakeCurrent(window._ptr, context._ptr)


cpdef object SDL_GL_GetCurrentWindow():
    cdef c_SDL_Window* ptr = c_SDL_GL_GetCurrentWindow()
    if ptr == NULL:
        return None
    cdef SDL_Window w = SDL_Window.__new__(SDL_Window)
    w._ptr = ptr
    return w


cpdef object SDL_GL_GetCurrentContext():
    cdef void* ptr = c_SDL_GL_GetCurrentContext()
    if ptr == NULL:
        return None
    return SDL_GLContext._wrap(ptr)


cpdef object SDL_GL_GetDrawableSize(SDL_Window window):
    cdef int w = 0, h = 0
    c_SDL_GL_GetDrawableSize(window._ptr, &w, &h)
    return (w, h)


cpdef int SDL_GL_SetSwapInterval(int interval):
    return c_SDL_GL_SetSwapInterval(interval)


cpdef int SDL_GL_GetSwapInterval():
    return c_SDL_GL_GetSwapInterval()


cpdef void SDL_GL_SwapWindow(SDL_Window window):
    c_SDL_GL_SwapWindow(window._ptr)


cpdef void SDL_GL_DeleteContext(SDL_GLContext context):
    if context._ptr != NULL:
        c_SDL_GL_DeleteContext(context._ptr)
        context._ptr = NULL