from libc.stdint cimport uint8_t, uint16_t, uint32_t, uint64_t, int16_t, int32_t, int64_t
from .video cimport c_SDL_Window, SDL_Window
from .rect cimport c_SDL_Rect, SDL_Rect
from .keycode cimport *

cdef extern from "SDL_keyboard.h":
    ctypedef struct c_SDL_Keysym "SDL_Keysym":
        int      scancode
        int32_t  sym
        uint16_t mod
        uint32_t unused

    c_SDL_Window* c_SDL_GetKeyboardFocus "SDL_GetKeyboardFocus" ()
    const uint8_t* c_SDL_GetKeyboardState "SDL_GetKeyboardState" (int *numkeys)
    void c_SDL_ResetKeyboard "SDL_ResetKeyboard" ()
    int c_SDL_GetModState "SDL_GetModState" ()
    void c_SDL_SetModState "SDL_SetModState" (int modstate)
    int c_SDL_GetKeyFromScancode "SDL_GetKeyFromScancode" (int scancode)
    int c_SDL_GetScancodeFromKey "SDL_GetScancodeFromKey" (int key)
    const char* c_SDL_GetScancodeName "SDL_GetScancodeName" (int scancode)
    int c_SDL_GetScancodeFromName "SDL_GetScancodeFromName" (const char *name)
    const char* c_SDL_GetKeyName "SDL_GetKeyName" (int key)
    int c_SDL_GetKeyFromName "SDL_GetKeyFromName" (const char *name)
    void c_SDL_StartTextInput "SDL_StartTextInput" ()
    int c_SDL_IsTextInputActive "SDL_IsTextInputActive" ()
    void c_SDL_StopTextInput "SDL_StopTextInput" ()
    void c_SDL_ClearComposition "SDL_ClearComposition" ()
    int c_SDL_IsTextInputShown "SDL_IsTextInputShown" ()
    void c_SDL_SetTextInputRect "SDL_SetTextInputRect" (const c_SDL_Rect *rect)
    int c_SDL_HasScreenKeyboardSupport "SDL_HasScreenKeyboardSupport" ()
    int c_SDL_IsScreenKeyboardShown "SDL_IsScreenKeyboardShown" (c_SDL_Window *window)


cdef class SDL_Keysym:
    cdef c_SDL_Keysym* _parent
    cdef object _owner

cpdef object SDL_GetKeyboardFocus()
cpdef bytes SDL_GetKeyboardState()
cpdef void SDL_ResetKeyboard()
cpdef int SDL_GetModState()
cpdef void SDL_SetModState(int modstate)
cpdef int SDL_GetKeyFromScancode(int scancode)
cpdef int SDL_GetScancodeFromKey(int key)
cpdef str SDL_GetScancodeName(int scancode)
cpdef int SDL_GetScancodeFromName(str name)
cpdef str SDL_GetKeyName(int key)
cpdef int SDL_GetKeyFromName(str name)
cpdef void SDL_StartTextInput()
cpdef bint SDL_IsTextInputActive()
cpdef void SDL_StopTextInput()
cpdef void SDL_ClearComposition()
cpdef bint SDL_IsTextInputShown()
cpdef void SDL_SetTextInputRect(object rect_obj)
cpdef bint SDL_HasScreenKeyboardSupport()
cpdef bint SDL_IsScreenKeyboardShown(SDL_Window window)