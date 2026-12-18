cdef extern from "SDL_error.h":
    ctypedef int SDL_errorcode
    const char* c_SDL_GetError    "SDL_GetError"()
    char*       c_SDL_GetErrorMsg "SDL_GetErrorMsg"(char *errstr, int maxlen)
    void        c_SDL_ClearError  "SDL_ClearError"()

# Python-visible API
cpdef str  SDL_GetError()
cpdef str  SDL_GetErrorMsg(int maxlen = 1024)
cpdef void SDL_ClearError()
