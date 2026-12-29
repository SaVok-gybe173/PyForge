cpdef str SDL_GetError():
    cdef const char* err = c_SDL_GetError()
    if err == NULL:
        return ""
    return err.decode('utf-8', 'replace')

cpdef str SDL_GetErrorMsg(int maxlen = 1024):
    cdef char buf[1024]
    if maxlen > 1024:
        maxlen = 1024
    if maxlen < 1:
        maxlen = 1
    c_SDL_GetErrorMsg(buf, maxlen)
    return buf[:maxlen].decode('utf-8', 'replace')

cpdef void SDL_ClearError():
    c_SDL_ClearError()

cpdef int  SDL_Error(int code):
    return c_SDL_Error(code)