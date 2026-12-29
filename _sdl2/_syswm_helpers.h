#ifndef PYFORGE_SYSWM_HELPERS_H
#define PYFORGE_SYSWM_HELPERS_H

#include <stdint.h>
#include "SDL_version.h"
#include "SDL_syswm.h"

static inline uint8_t PYF_SysWMmsg_ver_major(const struct SDL_SysWMmsg *m) { return m->version.major; }
static inline uint8_t PYF_SysWMmsg_ver_minor(const struct SDL_SysWMmsg *m) { return m->version.minor; }
static inline uint8_t PYF_SysWMmsg_ver_patch(const struct SDL_SysWMmsg *m) { return m->version.patch; }
static inline int     PYF_SysWMmsg_subsystem(const struct SDL_SysWMmsg *m) { return (int)m->subsystem; }

#ifdef SDL_VIDEO_DRIVER_WINDOWS
static inline void*        PYF_SysWMmsg_win_hwnd  (const struct SDL_SysWMmsg *m) { return (void*)m->msg.win.hwnd; }
static inline unsigned int PYF_SysWMmsg_win_msg   (const struct SDL_SysWMmsg *m) { return (unsigned int)m->msg.win.msg; }
static inline uintptr_t    PYF_SysWMmsg_win_wparam(const struct SDL_SysWMmsg *m) { return (uintptr_t)m->msg.win.wParam; }
static inline intptr_t     PYF_SysWMmsg_win_lparam(const struct SDL_SysWMmsg *m) { return (intptr_t)m->msg.win.lParam; }
#else
static inline void*        PYF_SysWMmsg_win_hwnd  (const struct SDL_SysWMmsg *m) { (void)m; return NULL; }
static inline unsigned int PYF_SysWMmsg_win_msg   (const struct SDL_SysWMmsg *m) { (void)m; return 0; }
static inline uintptr_t    PYF_SysWMmsg_win_wparam(const struct SDL_SysWMmsg *m) { (void)m; return 0; }
static inline intptr_t     PYF_SysWMmsg_win_lparam(const struct SDL_SysWMmsg *m) { (void)m; return 0; }
#endif

#ifdef SDL_VIDEO_DRIVER_X11
static inline void* PYF_SysWMmsg_x11_event_ptr(const struct SDL_SysWMmsg *m) { return (void*)&m->msg.x11.event; }
#else
static inline void* PYF_SysWMmsg_x11_event_ptr(const struct SDL_SysWMmsg *m) { (void)m; return NULL; }
#endif


/* Инициализирует version текущей версией SDL (аналог макроса SDL_VERSION). */
static inline void PYF_SysWMinfo_init_version(SDL_SysWMinfo *info) {
    SDL_VERSION(&info->version);
    info->subsystem = SDL_SYSWM_UNKNOWN;
    memset(&info->info, 0, sizeof(info->info));
}

static inline uint8_t PYF_SysWMinfo_ver_major(const SDL_SysWMinfo *info) { return info->version.major; }
static inline uint8_t PYF_SysWMinfo_ver_minor(const SDL_SysWMinfo *info) { return info->version.minor; }
static inline uint8_t PYF_SysWMinfo_ver_patch(const SDL_SysWMinfo *info) { return info->version.patch; }
static inline int     PYF_SysWMinfo_subsystem(const SDL_SysWMinfo *info) { return (int)info->subsystem; }

/*Windows*/
#ifdef SDL_VIDEO_DRIVER_WINDOWS
static inline void* PYF_SysWMinfo_win_window  (const SDL_SysWMinfo *info) { return (void*)info->info.win.window; }
static inline void* PYF_SysWMinfo_win_hdc     (const SDL_SysWMinfo *info) { return (void*)info->info.win.hdc; }
static inline void* PYF_SysWMinfo_win_hinstance(const SDL_SysWMinfo *info) { return (void*)info->info.win.hinstance; }
#else
static inline void* PYF_SysWMinfo_win_window  (const SDL_SysWMinfo *info) { (void)info; return NULL; }
static inline void* PYF_SysWMinfo_win_hdc     (const SDL_SysWMinfo *info) { (void)info; return NULL; }
static inline void* PYF_SysWMinfo_win_hinstance(const SDL_SysWMinfo *info) { (void)info; return NULL; }
#endif

/*X11*/
#ifdef SDL_VIDEO_DRIVER_X11
static inline void*         PYF_SysWMinfo_x11_display(const SDL_SysWMinfo *info) { return (void*)info->info.x11.display; }
static inline unsigned long PYF_SysWMinfo_x11_window (const SDL_SysWMinfo *info) { return (unsigned long)info->info.x11.window; }
#else
static inline void*         PYF_SysWMinfo_x11_display(const SDL_SysWMinfo *info) { (void)info; return NULL; }
static inline unsigned long PYF_SysWMinfo_x11_window (const SDL_SysWMinfo *info) { (void)info; return 0; }
#endif

/*macOS / Cocoa*/
#ifdef SDL_VIDEO_DRIVER_COCOA
static inline void* PYF_SysWMinfo_cocoa_window(const SDL_SysWMinfo *info) { return (void*)info->info.cocoa.window; }
#else
static inline void* PYF_SysWMinfo_cocoa_window(const SDL_SysWMinfo *info) { (void)info; return NULL; }
#endif

/*iOS / UIKit*/
#ifdef SDL_VIDEO_DRIVER_UIKIT
static inline void*        PYF_SysWMinfo_uikit_window       (const SDL_SysWMinfo *info) { return (void*)info->info.uikit.window; }
static inline unsigned int PYF_SysWMinfo_uikit_framebuffer  (const SDL_SysWMinfo *info) { return (unsigned int)info->info.uikit.framebuffer; }
static inline unsigned int PYF_SysWMinfo_uikit_colorbuffer  (const SDL_SysWMinfo *info) { return (unsigned int)info->info.uikit.colorbuffer; }
static inline unsigned int PYF_SysWMinfo_uikit_resolveFB    (const SDL_SysWMinfo *info) { return (unsigned int)info->info.uikit.resolveFramebuffer; }
#else
static inline void*        PYF_SysWMinfo_uikit_window       (const SDL_SysWMinfo *info) { (void)info; return NULL; }
static inline unsigned int PYF_SysWMinfo_uikit_framebuffer  (const SDL_SysWMinfo *info) { (void)info; return 0; }
static inline unsigned int PYF_SysWMinfo_uikit_colorbuffer  (const SDL_SysWMinfo *info) { (void)info; return 0; }
static inline unsigned int PYF_SysWMinfo_uikit_resolveFB    (const SDL_SysWMinfo *info) { (void)info; return 0; }
#endif

/*Wayland*/
#ifdef SDL_VIDEO_DRIVER_WAYLAND
static inline void* PYF_SysWMinfo_wl_display     (const SDL_SysWMinfo *info) { return (void*)info->info.wl.display; }
static inline void* PYF_SysWMinfo_wl_surface     (const SDL_SysWMinfo *info) { return (void*)info->info.wl.surface; }
static inline void* PYF_SysWMinfo_wl_egl_window  (const SDL_SysWMinfo *info) { return (void*)info->info.wl.egl_window; }
static inline void* PYF_SysWMinfo_wl_xdg_surface (const SDL_SysWMinfo *info) { return (void*)info->info.wl.xdg_surface; }
static inline void* PYF_SysWMinfo_wl_xdg_toplevel(const SDL_SysWMinfo *info) { return (void*)info->info.wl.xdg_toplevel; }
static inline void* PYF_SysWMinfo_wl_xdg_popup   (const SDL_SysWMinfo *info) { return (void*)info->info.wl.xdg_popup; }
#else
static inline void* PYF_SysWMinfo_wl_display     (const SDL_SysWMinfo *info) { (void)info; return NULL; }
static inline void* PYF_SysWMinfo_wl_surface     (const SDL_SysWMinfo *info) { (void)info; return NULL; }
static inline void* PYF_SysWMinfo_wl_egl_window  (const SDL_SysWMinfo *info) { (void)info; return NULL; }
static inline void* PYF_SysWMinfo_wl_xdg_surface (const SDL_SysWMinfo *info) { (void)info; return NULL; }
static inline void* PYF_SysWMinfo_wl_xdg_toplevel(const SDL_SysWMinfo *info) { (void)info; return NULL; }
static inline void* PYF_SysWMinfo_wl_xdg_popup   (const SDL_SysWMinfo *info) { (void)info; return NULL; }
#endif

/*Android*/
#ifdef SDL_VIDEO_DRIVER_ANDROID
static inline void* PYF_SysWMinfo_android_window(const SDL_SysWMinfo *info) { return (void*)info->info.android.window; }
#else
static inline void* PYF_SysWMinfo_android_window(const SDL_SysWMinfo *info) { (void)info; return NULL; }
#endif

/*KMSDRM*/
#ifdef SDL_VIDEO_DRIVER_KMSDRM
static inline int   PYF_SysWMinfo_kmsdrm_dev_index(const SDL_SysWMinfo *info) { return info->info.kmsdrm.dev_index; }
static inline int   PYF_SysWMinfo_kmsdrm_drm_fd   (const SDL_SysWMinfo *info) { return info->info.kmsdrm.drm_fd; }
static inline void* PYF_SysWMinfo_kmsdrm_gbm_dev  (const SDL_SysWMinfo *info) { return (void*)info->info.kmsdrm.gbm_dev; }
#else
static inline int   PYF_SysWMinfo_kmsdrm_dev_index(const SDL_SysWMinfo *info) { (void)info; return -1; }
static inline int   PYF_SysWMinfo_kmsdrm_drm_fd   (const SDL_SysWMinfo *info) { (void)info; return -1; }
static inline void* PYF_SysWMinfo_kmsdrm_gbm_dev  (const SDL_SysWMinfo *info) { (void)info; return NULL; }
#endif

/*Vivante*/
#ifdef SDL_VIDEO_DRIVER_VIVANTE
static inline intptr_t PYF_SysWMinfo_vivante_display(const SDL_SysWMinfo *info) { return (intptr_t)info->info.vivante.display; }
static inline intptr_t PYF_SysWMinfo_vivante_window (const SDL_SysWMinfo *info) { return (intptr_t)info->info.vivante.window; }
#else
static inline intptr_t PYF_SysWMinfo_vivante_display(const SDL_SysWMinfo *info) { (void)info; return 0; }
static inline intptr_t PYF_SysWMinfo_vivante_window (const SDL_SysWMinfo *info) { (void)info; return 0; }
#endif

#endif /* PYFORGE_SYSWM_HELPERS_H */