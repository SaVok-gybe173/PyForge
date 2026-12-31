from libc.stdint cimport uint32_t, uint8_t
from .._sdl2.video cimport (
    SDL_WINDOW_FULLSCREEN as WINDOW_FULLSCREEN,
    SDL_WINDOW_FULLSCREEN_DESKTOP as WINDOW_FULLSCREEN_DESKTOP,
    SDL_WINDOW_OPENGL as WINDOW_OPENGL,
    SDL_WINDOW_HIDDEN as WINDOW_HIDDEN,
    SDL_WINDOW_RESIZABLE as WINDOW_RESIZABLE,
    SDL_WINDOW_MAXIMIZED as WINDOW_MAXIMIZED,
    SDL_WINDOW_SHOWN as WINDOW_SHOWN,

    SDL_WINDOWPOS_CENTERED as WINDOWPOS_CENTERED,
    SDL_WINDOWPOS_CENTERED_MASK as WINDOWPOS_CENTERED_MASK,
    SDL_WINDOWPOS_CENTERED_DISPLAY as WINDOWPOS_CENTERED_DISPLAY,
    SDL_WINDOWPOS_ISCENTERED as WINDOWPOS_ISCENTERED,

    SDL_Window, SDL_DisplayMode
)

from ..image.surface cimport Surface
from ..pfmath.time cimport Clock
from .._sdl2.events cimport SDL_Event, SDL_QuitEvent, SDL_CommonEvent

cdef extern from "SDL_mouse.h":
    uint32_t c_SDL_GetMouseState "SDL_GetMouseState" (int *x, int *y)
    uint32_t c_SDL_GetRelativeMouseState "SDL_GetRelativeMouseState" (int *x, int *y)

cdef class Window:
    cdef public list _scene         # все сцены в приложении
    cdef public int condition       # номер сцены которая активна
    cdef public tuple min_size      # минимальный размер
    cdef public uint32_t button_state    # состояние кнопки мыши
    cdef public tuple mouse_pos     # ординаты мышки в окне
    cdef public tuple color
    cdef public uint32_t fps
    cdef public bint running
    cdef public bint opengl
    cdef bint use_gl
    cdef public SDL_Window win
    cdef public Surface surface
    cdef public Clock clock_fps

    cdef uint32_t __flags
    cdef tuple __size
    cdef object __point
    cdef str __caption
    cdef int __display_index

    cdef list temporarily_scene

    cpdef void initOpenGL(self)     # Запуск инициализацию OpenGL в любых случаев
    cpdef void run_window(self)
    cpdef void eventManager(self, SDL_Event event)
    cpdef void size_update(self, tuple old, tuple new, tuple scale)
    cpdef bint is_alive(self)
    cpdef void start(self)
    cpdef void join(self) # затычка
    cpdef void kill(self)
    cpdef void fill(self, tuple color)
    cpdef bint set_condition(self, object condition)

    cpdef void event(self, SDL_Event event)
    cpdef void draw(self, Surface sur)
    cpdef void update(self, double dt)
    cpdef void close(self, SDL_CommonEvent common, SDL_QuitEvent quit)

    cdef void _start_scenes(self)
    cdef void _ran_scene(self, int index)