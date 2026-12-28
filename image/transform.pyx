from ..cpu.transform cimport (flip as cpu_flip,
                            scale as  cpu_scale,
                            scale_by as cpu_scale_by,
                            rotate as cpu_rotate,
                            rotozoom as cpu_rotozoom,
                            scale2x as cpu_scale2x,
                            chop as cpu_chop,
                            smoothscale as cpu_smoothscale,
                            average_surfaces as cpu_average_surfaces,
                            average_color as cpu_average_color,
                            threshold as cpu_threshold,
                            grayscale as cpu_grayscale,
                            invert as cpu_invert,
                            laplacian as cpu_laplacian,
                            get_smoothscale_backend as cpu_get_smoothscale_backend,
                            set_smoothscale_backend as cpu_set_smoothscale_backend)

from .surface cimport Surface, BACKEND_CPU

cpdef Surface flip(Surface surface, bint flip_x, bint flip_y):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return Surface(cpu_flip(surface.backend, flip_x, flip_y))
    raise
cpdef Surface scale(Surface surface, size, object dest_surface=None):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        if isinstance(dest_surface, Surface):
            dest_surface = dest_surface.backend
        return Surface(cpu_scale(surface.backend, size, dest_surface))
    raise
cpdef Surface scale_by(Surface surface, factor, object dest_surface=None):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        if isinstance(dest_surface, Surface):
            dest_surface = dest_surface.backend
        return Surface(cpu_scale_by(surface.backend, factor, dest_surface))
    raise
cpdef Surface rotate(Surface surface, double angle):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return Surface(cpu_rotate(surface.backend, angle))
    raise
cpdef Surface rotozoom(Surface surface, double angle, double scale):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return Surface(cpu_rotozoom(surface.backend, angle, scale))
    raise
cpdef Surface scale2x(Surface surface, object dest_surface=None):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        if isinstance(dest_surface, Surface):
            dest_surface = dest_surface.backend
        return Surface(cpu_scale2x(surface.backend, dest_surface))
    raise
cpdef Surface chop(Surface surface, object rect):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return Surface(cpu_chop(surface.backend, rect))
    raise
cpdef Surface smoothscale(Surface surface, size, object dest_surface=None):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        if isinstance(dest_surface, Surface):
            dest_surface = dest_surface.backend
        return Surface(cpu_smoothscale(surface.backend, size, dest_surface))
    raise
cpdef Surface average_surfaces(object surfaces, object dest_surface=None, bint palette_colors=False):
    cdef list backends = []
    cdef Surface s
    for s in surfaces:
        if not (s.backend_type & BACKEND_CPU == BACKEND_CPU):
            raise NotImplementedError("only CPU backend is supported")
        backends.append(s.backend)
    if isinstance(dest_surface, Surface):
        dest_surface = dest_surface.backend
    return Surface(cpu_average_surfaces(backends, dest_surface, palette_colors))
cpdef Surface average_color(Surface surface):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return Surface(cpu_average_color(surface.backend))
    raise
cpdef Surface threshold(Surface surface, object search_color, object set_color, int _threshold):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        return Surface(cpu_threshold(surface.backend, search_color, set_color, _threshold))
    raise
cpdef Surface grayscale(Surface surface, object dest_surface=None):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        if isinstance(dest_surface, Surface):
            dest_surface = dest_surface.backend
        return Surface(cpu_grayscale(surface.backend, dest_surface))
    raise
cpdef Surface invert(Surface surface, object dest_surface=None):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        if isinstance(dest_surface, Surface):
            dest_surface = dest_surface.backend
        return Surface(cpu_invert(surface.backend, dest_surface))
    raise
cpdef Surface laplacian(Surface surface, object dest_surface=None):
    if surface.backend_type & BACKEND_CPU == BACKEND_CPU:
        if isinstance(dest_surface, Surface):
            dest_surface = dest_surface.backend
        return Surface(cpu_laplacian(surface.backend, dest_surface))
    raise
cpdef object get_smoothscale_backend():
    return cpu_get_smoothscale_backend()
cpdef object set_smoothscale_backend(str backend):
    return cpu_set_smoothscale_backend(backend)