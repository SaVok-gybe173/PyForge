
from .video import SDL_Window
"""
# CategorySYSWM

Заголовочный файл для пользовательских хуков SDL, взаимодействующих с системным оконным менеджером. 

Вашему приложению доступен особый тип событий — SDL_SYSWMEVENT. Это событие содержит
информацию, специфичную для конкретного оконного менеджера, и генерируется всякий раз,
когда происходит оконное событие, не обработанное иным образом. По умолчанию такие
события игнорируются, но вы можете включить их получение с помощью функции SDL_EventState(). 

"""

class SDL_SysWMinfo:
    """Информация о низкоуровневом окне (HWND / X11 Window / NSWindow / ...).

    Создаётся через SDL_GetWindowWMInfo(window).
    Поля version/subsystem и платформо-специфичные аксессоры.
    """

    version: tuple[int, int, int]   # Версия SDL, для которой валидна эта информация: (major, minor, patch)
    subsystem: int  # SDL_SYSWM_TYPE: 1=WINDOWS, 2=X11, 4=COCOA, 5=UIKIT, 6=WAYLAND, ...

    # Windows
    win_window: int
    win_hdc: int
    win_hinstance: int

    # X11
    x11_display: int
    x11_window: int

    # Cocoa
    cocoa_window: int

    # UIKit (iOS)
    uikit_window: int
    uikit_framebuffer: int
    uikit_colorbuffer: int
    uikit_resolveFramebuffer: int

    # Wayland
    wl_display: int
    wl_surface: int
    wl_egl_window: int
    wl_xdg_surface: int
    wl_xdg_toplevel: int
    wl_xdg_popup: int

    # Android
    android_window: int

    # KMSDRM
    kmsdrm_dev_index: int
    kmsdrm_drm_fd: int
    kmsdrm_gbm_dev: int

    # Vivante
    vivante_display: int
    vivante_window: int

def SDL_GetWindowWMInfo(window: SDL_Window) -> SDL_SysWMinfo:
    """
    Возвращает SDL_SysWMinfo для окна.

    Бросает RuntimeError при ошибке (SDL_GetWindowWMInfo вернул false).
    """