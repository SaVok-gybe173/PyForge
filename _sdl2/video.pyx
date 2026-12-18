from libc.stdint cimport uint32_t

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
        raise RuntimeError(
            "SDL_GetCurrentDisplayMode: " #+
            #_sdl.SDL_GetError().decode('utf-8', 'replace')
        )
    return result


cpdef SDL_DisplayMode SDL_GetDesktopDisplayMode(int display_index):
    cdef SDL_DisplayMode result = SDL_DisplayMode()
    if c_SDL_GetDesktopDisplayMode(display_index, &result._mode) != 0:
        raise RuntimeError(
            "SDL_GetDesktopDisplayMode: " #+
            #_sdl.SDL_GetError().decode('utf-8', 'replace')
        )
    return result