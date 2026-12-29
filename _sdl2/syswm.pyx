from libc.stddef cimport size_t
from libc.stdint cimport uint8_t, intptr_t
from libc.stddef cimport size_t

from .error cimport SDL_GetError

cdef class SDL_SysWMmsg:
    def __init__(self):
        raise TypeError("view only: use SDL_Event().syswm.msg")

    @property
    def ptr(self):
        return <size_t>self._parent

    @property
    def version(self):
        """Версия SDL: (major, minor, patch)."""
        return (
            PYF_SysWMmsg_ver_major(self._parent),
            PYF_SysWMmsg_ver_minor(self._parent),
            PYF_SysWMmsg_ver_patch(self._parent),
        )

    @property
    def subsystem(self):
        """SDL_SYSWM_TYPE: 1=WINDOWS, 2=X11, 4=COCOA, ..."""
        return PYF_SysWMmsg_subsystem(self._parent)

    @property
    def win_hwnd(self):
        if PYF_SysWMmsg_subsystem(self._parent) != SDL_SYSWM_WINDOWS:
            return None
        return <size_t>PYF_SysWMmsg_win_hwnd(self._parent)

    @property
    def win_msg(self):
        if PYF_SysWMmsg_subsystem(self._parent) != SDL_SYSWM_WINDOWS:
            return None
        return PYF_SysWMmsg_win_msg(self._parent)

    @property
    def win_wparam(self):
        if PYF_SysWMmsg_subsystem(self._parent) != SDL_SYSWM_WINDOWS:
            return None
        return PYF_SysWMmsg_win_wparam(self._parent)

    @property
    def win_lparam(self):
        if PYF_SysWMmsg_subsystem(self._parent) != SDL_SYSWM_WINDOWS:
            return None
        return PYF_SysWMmsg_win_lparam(self._parent)

    @property
    def x11_event_ptr(self):
        if PYF_SysWMmsg_subsystem(self._parent) != SDL_SYSWM_X11:
            return None
        return <size_t>PYF_SysWMmsg_x11_event_ptr(self._parent)

    def __repr__(self):
        return (f"SDL_SysWMmsg(subsystem={self.subsystem}, "
                f"version={self.version})")


cdef class SDL_SysWMinfo:
    def __cinit__(self):
        PYF_SysWMinfo_init_version(&self._info)

    @property
    def version(self):
        return (
            PYF_SysWMinfo_ver_major(&self._info),
            PYF_SysWMinfo_ver_minor(&self._info),
            PYF_SysWMinfo_ver_patch(&self._info),
        )

    @property
    def subsystem(self):
        return PYF_SysWMinfo_subsystem(&self._info)

    # Windows
    @property
    def win_window(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_WINDOWS: return None
        return <size_t>PYF_SysWMinfo_win_window(&self._info)

    @property
    def win_hdc(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_WINDOWS: return None
        return <size_t>PYF_SysWMinfo_win_hdc(&self._info)

    @property
    def win_hinstance(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_WINDOWS: return None
        return <size_t>PYF_SysWMinfo_win_hinstance(&self._info)

    # X11
    @property
    def x11_display(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_X11: return None
        return <size_t>PYF_SysWMinfo_x11_display(&self._info)

    @property
    def x11_window(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_X11: return None
        return PYF_SysWMinfo_x11_window(&self._info)

    # Cocoa
    @property
    def cocoa_window(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_COCOA: return None
        return <size_t>PYF_SysWMinfo_cocoa_window(&self._info)

    # UIKit (iOS)
    @property
    def uikit_window(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_UIKIT: return None
        return <size_t>PYF_SysWMinfo_uikit_window(&self._info)

    @property
    def uikit_framebuffer(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_UIKIT: return None
        return PYF_SysWMinfo_uikit_framebuffer(&self._info)

    @property
    def uikit_colorbuffer(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_UIKIT: return None
        return PYF_SysWMinfo_uikit_colorbuffer(&self._info)

    @property
    def uikit_resolveFramebuffer(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_UIKIT: return None
        return PYF_SysWMinfo_uikit_resolveFB(&self._info)

    # Wayland
    @property
    def wl_display(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_WAYLAND: return None
        return <size_t>PYF_SysWMinfo_wl_display(&self._info)

    @property
    def wl_surface(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_WAYLAND: return None
        return <size_t>PYF_SysWMinfo_wl_surface(&self._info)

    @property
    def wl_egl_window(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_WAYLAND: return None
        return <size_t>PYF_SysWMinfo_wl_egl_window(&self._info)

    @property
    def wl_xdg_surface(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_WAYLAND: return None
        return <size_t>PYF_SysWMinfo_wl_xdg_surface(&self._info)

    @property
    def wl_xdg_toplevel(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_WAYLAND: return None
        return <size_t>PYF_SysWMinfo_wl_xdg_toplevel(&self._info)

    @property
    def wl_xdg_popup(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_WAYLAND: return None
        return <size_t>PYF_SysWMinfo_wl_xdg_popup(&self._info)

    # Android
    @property
    def android_window(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_ANDROID: return None
        return <size_t>PYF_SysWMinfo_android_window(&self._info)

    # KMSDRM
    @property
    def kmsdrm_dev_index(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_KMSDRM: return None
        return PYF_SysWMinfo_kmsdrm_dev_index(&self._info)

    @property
    def kmsdrm_drm_fd(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_KMSDRM: return None
        return PYF_SysWMinfo_kmsdrm_drm_fd(&self._info)

    @property
    def kmsdrm_gbm_dev(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_KMSDRM: return None
        return <size_t>PYF_SysWMinfo_kmsdrm_gbm_dev(&self._info)

    # Vivante
    @property
    def vivante_display(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_VIVANTE: return None
        return PYF_SysWMinfo_vivante_display(&self._info)

    @property
    def vivante_window(self):
        if PYF_SysWMinfo_subsystem(&self._info) != SDL_SYSWM_VIVANTE: return None
        return PYF_SysWMinfo_vivante_window(&self._info)

    def __repr__(self):
        return (f"SDL_SysWMinfo(subsystem={self.subsystem}, "
                f"version={self.version})")


cpdef SDL_SysWMinfo SDL_GetWindowWMInfo(SDL_Window window):
    if window._ptr == NULL:
        raise RuntimeError("SDL_Window has been freed")
    cdef SDL_SysWMinfo info = SDL_SysWMinfo()
    cdef int rc = c_SDL_GetWindowWMInfo(window._ptr, &info._info)
    if rc == 0:
        raise RuntimeError("SDL_GetWindowWMInfo: " + SDL_GetError())
    return info