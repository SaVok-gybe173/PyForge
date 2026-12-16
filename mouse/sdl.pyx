from sdl2 import ( SDL_Cursor as Cursor, SDL_Surface,
                    SDL_ENABLE as ENABLE, SDL_DISABLE as DISABLE, SDL_QUERY as QUERY, SDL_ShowCursor as ShowCursor,
                    SDL_GetMouseState as GetMouseState, SDL_GetGlobalMouseState as GetGlobalMouseState, SDL_GetRelativeMouseState as GetRelativeMouseState,
                    
                    SDL_BUTTON_LMASK as BUTTON_LMASK,
                    SDL_BUTTON_RMASK as BUTTON_RMASK,
                    SDL_BUTTON_MMASK as BUTTON_MMASK,

                    SDL_SYSTEM_CURSOR_ARROW as SYSTEM_CURSOR_ARROW, SDL_SYSTEM_CURSOR_IBEAM as SYSTEM_CURSOR_IBEAM,
                    SDL_SYSTEM_CURSOR_WAIT as SYSTEM_CURSOR_WAIT, SDL_SYSTEM_CURSOR_CROSSHAIR as SYSTEM_CURSOR_CROSSHAIR,
                    SDL_SYSTEM_CURSOR_WAITARROW as SYSTEM_CURSOR_WAITARROW, SDL_SYSTEM_CURSOR_SIZENWSE as SYSTEM_CURSOR_SIZENWSE,
                    SDL_SYSTEM_CURSOR_SIZENESW as SYSTEM_CURSOR_SIZENESW, SDL_SYSTEM_CURSOR_SIZEWE as SYSTEM_CURSOR_SIZEWE,
                    SDL_SYSTEM_CURSOR_SIZENS as SYSTEM_CURSOR_SIZENS, SDL_SYSTEM_CURSOR_SIZEALL as SYSTEM_CURSOR_SIZEALL,
                    SDL_SYSTEM_CURSOR_NO as SYSTEM_CURSOR_NO, SDL_SYSTEM_CURSOR_HAND as SYSTEM_CURSOR_HAND,

                    SDL_CreateSystemCursor as CreateSystemCursor, SDL_CreateColorCursor as _CreateColorCursor,
                    SDL_CreateCursor as CreateCursor, SDL_SetCursor as SetCursor,
                    SDL_GetCursor as GetCursor, SDL_GetDefaultCursor as GetDefaultCursor,
                    SDL_WarpMouseInWindow as WarpMouseInWindow, SDL_WarpMouseGlobal as WarpMouseGlobal,
                    SDL_FreeCursor as FreeCursor

                    )

from ..easel.surface cimport Surface

cpdef object CreateColorCursor(object surface, int hot_x, int hot_y):
    if isinstance(surface, Surface):
        return _CreateColorCursor(surface._surface, hot_x, hot_y)
    elif isinstance(surface, SDL_Surface):
        return _CreateColorCursor(surface, hot_x, hot_y)
    raise TypeError