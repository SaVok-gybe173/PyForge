from libc.stdint cimport (
    uint8_t, uint16_t, uint32_t, uint64_t,
    int16_t, int32_t, int64_t,
    intptr_t, uintptr_t,
)

from .video cimport c_SDL_Window, SDL_Window

cdef extern from "SDL_syswm.h":

    ctypedef struct c_SDL_SysWMmsg "struct SDL_SysWMmsg":
        pass

    ctypedef struct c_SDL_SysWMinfo "struct SDL_SysWMinfo":
        pass

    int c_SDL_GetWindowWMInfo "SDL_GetWindowWMInfo" (
        c_SDL_Window *window, c_SDL_SysWMinfo *info)

cdef extern from "_syswm_helpers.h":
    uint8_t      PYF_SysWMmsg_ver_major  (const c_SDL_SysWMmsg *m)
    uint8_t      PYF_SysWMmsg_ver_minor  (const c_SDL_SysWMmsg *m)
    uint8_t      PYF_SysWMmsg_ver_patch  (const c_SDL_SysWMmsg *m)
    int          PYF_SysWMmsg_subsystem  (const c_SDL_SysWMmsg *m)
    void*        PYF_SysWMmsg_win_hwnd   (const c_SDL_SysWMmsg *m)
    unsigned int PYF_SysWMmsg_win_msg    (const c_SDL_SysWMmsg *m)
    uintptr_t    PYF_SysWMmsg_win_wparam (const c_SDL_SysWMmsg *m)
    intptr_t     PYF_SysWMmsg_win_lparam (const c_SDL_SysWMmsg *m)
    void*        PYF_SysWMmsg_x11_event_ptr (const c_SDL_SysWMmsg *m)

    # init
    void         PYF_SysWMinfo_init_version     (c_SDL_SysWMinfo *info)
    uint8_t      PYF_SysWMinfo_ver_major        (const c_SDL_SysWMinfo *info)
    uint8_t      PYF_SysWMinfo_ver_minor        (const c_SDL_SysWMinfo *info)
    uint8_t      PYF_SysWMinfo_ver_patch        (const c_SDL_SysWMinfo *info)
    int          PYF_SysWMinfo_subsystem        (const c_SDL_SysWMinfo *info)

    # Windows
    void*        PYF_SysWMinfo_win_window       (const c_SDL_SysWMinfo *info)
    void*        PYF_SysWMinfo_win_hdc          (const c_SDL_SysWMinfo *info)
    void*        PYF_SysWMinfo_win_hinstance    (const c_SDL_SysWMinfo *info)

    # X11
    void*        PYF_SysWMinfo_x11_display      (const c_SDL_SysWMinfo *info)
    unsigned long PYF_SysWMinfo_x11_window      (const c_SDL_SysWMinfo *info)

    # Cocoa
    void*        PYF_SysWMinfo_cocoa_window     (const c_SDL_SysWMinfo *info)

    # UIKit
    void*        PYF_SysWMinfo_uikit_window     (const c_SDL_SysWMinfo *info)
    unsigned int PYF_SysWMinfo_uikit_framebuffer(const c_SDL_SysWMinfo *info)
    unsigned int PYF_SysWMinfo_uikit_colorbuffer(const c_SDL_SysWMinfo *info)
    unsigned int PYF_SysWMinfo_uikit_resolveFB  (const c_SDL_SysWMinfo *info)

    # Wayland
    void*        PYF_SysWMinfo_wl_display       (const c_SDL_SysWMinfo *info)
    void*        PYF_SysWMinfo_wl_surface       (const c_SDL_SysWMinfo *info)
    void*        PYF_SysWMinfo_wl_egl_window    (const c_SDL_SysWMinfo *info)
    void*        PYF_SysWMinfo_wl_xdg_surface   (const c_SDL_SysWMinfo *info)
    void*        PYF_SysWMinfo_wl_xdg_toplevel  (const c_SDL_SysWMinfo *info)
    void*        PYF_SysWMinfo_wl_xdg_popup     (const c_SDL_SysWMinfo *info)

    # Android
    void*        PYF_SysWMinfo_android_window   (const c_SDL_SysWMinfo *info)

    # KMSDRM
    int          PYF_SysWMinfo_kmsdrm_dev_index (const c_SDL_SysWMinfo *info)
    int          PYF_SysWMinfo_kmsdrm_drm_fd    (const c_SDL_SysWMinfo *info)
    void*        PYF_SysWMinfo_kmsdrm_gbm_dev   (const c_SDL_SysWMinfo *info)

    # Vivante
    intptr_t     PYF_SysWMinfo_vivante_display  (const c_SDL_SysWMinfo *info)
    intptr_t     PYF_SysWMinfo_vivante_window   (const c_SDL_SysWMinfo *info)


cpdef enum:
    SDL_SYSWM_UNKNOWN  = 0
    SDL_SYSWM_WINDOWS  = 1
    SDL_SYSWM_X11      = 2
    SDL_SYSWM_DIRECTFB = 3
    SDL_SYSWM_COCOA    = 4
    SDL_SYSWM_UIKIT    = 5
    SDL_SYSWM_WAYLAND  = 6
    SDL_SYSWM_MIR      = 7
    SDL_SYSWM_WINRT    = 8
    SDL_SYSWM_ANDROID  = 9
    SDL_SYSWM_VIVANTE  = 10
    SDL_SYSWM_OS2      = 11
    SDL_SYSWM_HAIKU    = 12
    SDL_SYSWM_KMSDRM   = 13
    SDL_SYSWM_RISCOS   = 14


cdef class SDL_SysWMmsg:
    cdef c_SDL_SysWMmsg* _parent
    cdef object _owner

cdef class SDL_SysWMinfo:
    cdef c_SDL_SysWMinfo _info


cpdef SDL_SysWMinfo SDL_GetWindowWMInfo(SDL_Window window)