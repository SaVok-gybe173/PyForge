cdef extern from "SDL_error.h":
    ctypedef int SDL_errorcode
    const char* c_SDL_GetError    "SDL_GetError"()
    char*       c_SDL_GetErrorMsg "SDL_GetErrorMsg"(char *errstr, int maxlen)
    void        c_SDL_ClearError  "SDL_ClearError"()
    int         c_SDL_Error       "SDL_Error"(SDL_errorcode code)

cpdef str  SDL_GetError()
cpdef str  SDL_GetErrorMsg(int maxlen = *)
cpdef void SDL_ClearError()
cpdef int  SDL_Error(int code)