from libc.stdint cimport (
    int8_t,  int16_t,  int32_t,  int64_t,
    uint8_t, uint16_t, uint32_t, uint64_t,
)

cpdef uint32_t SDL_Init(uint32_t flags = 0):
    """Инициализация подсистем SDL. Возвращает 0 при успехе."""
    return c_SDL_Init(flags)

cpdef uint32_t SDL_InitSubSystem(uint32_t flags = 0):
    """Инициализация конкретной подсистемы."""
    return c_SDL_InitSubSystem(flags)

cpdef void SDL_QuitSubSystem(uint32_t flags):
    """Завершение работы конкретной подсистемы."""
    c_SDL_QuitSubSystem(flags)

cpdef uint32_t SDL_WasInit(uint32_t flags = 0):
    """Проверка, какие подсистемы инициализированы."""
    return c_SDL_WasInit(flags)

cpdef void SDL_Quit():
    """Полное завершение работы SDL."""
    c_SDL_Quit()

