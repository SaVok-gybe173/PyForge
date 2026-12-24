from .scancode cimport SDL_NUM_SCANCODES
from .rect cimport _fill_rect

cdef class SDL_Keysym:
    def __init__(self): raise TypeError("view: use SDL_Event().key.keysym")

    @property
    def scancode(self): return self._parent.scancode
    @property
    def sym(self): return self._parent.sym
    @property
    def mod(self): return self._parent.mod
    @property
    def unused(self): return self._parent.unused

    def __repr__(self):
        return (f"SDL_Keysym(scancode={self._parent.scancode}, "
                f"sym=0x{self._parent.sym:x}, mod=0x{self._parent.mod:x})")

cpdef object SDL_GetKeyboardFocus():
    cdef c_SDL_Window* ptr = c_SDL_GetKeyboardFocus()
    if ptr == NULL:
        return None
    cdef SDL_Window w = SDL_Window.__new__(SDL_Window)
    w._ptr = ptr
    return w

cpdef bytes SDL_GetKeyboardState():
    cdef int numkeys = 0
    cdef const uint8_t* ptr = c_SDL_GetKeyboardState(&numkeys)
    if ptr == NULL:
        return b''
    return (<const char*>ptr)[:numkeys]

cpdef void SDL_ResetKeyboard():
    c_SDL_ResetKeyboard()

cpdef int SDL_GetModState():
    return c_SDL_GetModState()

cpdef void SDL_SetModState(int modstate):
    c_SDL_SetModState(modstate)

cpdef int SDL_GetKeyFromScancode(int scancode):
    return c_SDL_GetKeyFromScancode(scancode)

cpdef int SDL_GetScancodeFromKey(int key):
    return c_SDL_GetScancodeFromKey(key)

cpdef str SDL_GetScancodeName(int scancode):
    cdef const char* name = c_SDL_GetScancodeName(scancode)
    if name == NULL:
        return ""
    return name.decode('utf-8', 'replace')

cpdef int SDL_GetScancodeFromName(str name):
    if name is None:
        return 0
    return c_SDL_GetScancodeFromName(name.encode('utf-8'))

cpdef str SDL_GetKeyName(int key):
    cdef const char* name = c_SDL_GetKeyName(key)
    if name == NULL:
        return ""
    return name.decode('utf-8', 'replace')

cpdef int SDL_GetKeyFromName(str name):
    if name is None:
        return 0
    return c_SDL_GetKeyFromName(name.encode('utf-8'))

cpdef void SDL_StartTextInput():
    c_SDL_StartTextInput()

cpdef bint SDL_IsTextInputActive():
    return c_SDL_IsTextInputActive() != 0

cpdef void SDL_StopTextInput():
    c_SDL_StopTextInput()

cpdef void SDL_ClearComposition():
    c_SDL_ClearComposition()

cpdef bint SDL_IsTextInputShown():
    return c_SDL_IsTextInputShown() != 0

cpdef void SDL_SetTextInputRect(object rect_obj):
    cdef c_SDL_Rect rc
    if rect_obj is None:
        c_SDL_SetTextInputRect(NULL)
        return
    _fill_rect(&rc, rect_obj)
    c_SDL_SetTextInputRect(&rc)

cpdef bint SDL_HasScreenKeyboardSupport():
    return c_SDL_HasScreenKeyboardSupport() != 0

cpdef bint SDL_IsScreenKeyboardShown(SDL_Window window):
    return c_SDL_IsScreenKeyboardShown(&window._ptr) != 0