from libc.stdint cimport uint32_t


cpdef uint32_t SDL_SCANCODE_TO_KEYCODE(uint32_t x):
    return x | 0x40000000