from libc.stdint cimport uint32_t

cdef extern from "SDL_video.h":

    ctypedef struct c_SDL_DisplayMode "SDL_DisplayMode":
        uint32_t format
        int      w
        int      h
        int      refresh_rate
        void     *driverdata
        
    int c_SDL_GetNumDisplayModes "SDL_GetNumDisplayModes" (int displayIndex)
    int c_SDL_GetCurrentDisplayMode "SDL_GetCurrentDisplayMode" (int displayIndex, c_SDL_DisplayMode *mode)
    int c_SDL_GetDesktopDisplayMode "GetDesktopDisplayMode" (int displayIndex, c_SDL_DisplayMode *mode)

cdef class SDL_DisplayMode:
    cdef c_SDL_DisplayMode _mode

cpdef int SDL_GetNumDisplayModes(int display_index)

cpdef SDL_DisplayMode SDL_GetCurrentDisplayMode(int display_index)
cpdef SDL_DisplayMode SDL_GetDesktopDisplayMode(int display_index)