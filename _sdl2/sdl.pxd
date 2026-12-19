from libc.stdint cimport (
    int8_t,  int16_t,  int32_t,  int64_t,
    uint8_t, uint16_t, uint32_t, uint64_t,
)

cdef extern from "SDL.h":

    uint32_t c_SDL_Init "SDL_Init"(uint32_t flags)
    uint32_t c_SDL_InitSubSystem "SDL_InitSubSystem"(uint32_t flags)
    void c_SDL_QuitSubSystem "SDL_QuitSubSystem"(uint32_t flags)
    uint32_t c_SDL_WasInit "SDL_WasInit"(uint32_t flags)
    void c_SDL_Quit "SDL_Quit"()

cpdef enum:
    SDL_INIT_TIMER          = 0x00000001
    SDL_INIT_AUDIO          = 0x00000010
    SDL_INIT_VIDEO          = 0x00000020
    SDL_INIT_JOYSTICK       = 0x00000200
    SDL_INIT_HAPTIC         = 0x00001000
    SDL_INIT_GAMECONTROLLER = 0x00002000
    SDL_INIT_EVENTS         = 0x00004000
    SDL_INIT_SENSOR         = 0x00008000
    SDL_INIT_NOPARACHUTE    = 0x00100000
    SDL_INIT_EVERYTHING     = (
        SDL_INIT_TIMER | SDL_INIT_AUDIO | SDL_INIT_VIDEO |
        SDL_INIT_EVENTS | SDL_INIT_JOYSTICK | SDL_INIT_HAPTIC |
        SDL_INIT_GAMECONTROLLER | SDL_INIT_SENSOR
    )

cpdef uint32_t SDL_Init(uint32_t flags = *)
cpdef uint32_t SDL_InitSubSystem(uint32_t flags = *)
cpdef void SDL_QuitSubSystem(uint32_t flags)
cpdef uint32_t SDL_WasInit(uint32_t flags = *)
cpdef void SDL_Quit()

