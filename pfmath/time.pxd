

cdef class Clock:
    cdef:
        double _last_time
        double _last_raw_time

        # кольцевые буферы на 10 элементов (аналог deque(maxlen=10))
        double _frame_times[10]
        int    _frame_count
        int    _frame_head

        double _fps_buffer[10]
        int    _fps_count
        int    _fps_head

    cdef int _update(self, double framerate, bint busy_loop) except -1

    cpdef int tick(self, double framerate=*)
    cpdef int tick_busy_loop(self, double framerate=*)
    cpdef int get_time(self)
    cpdef int get_rawtime(self)
    cpdef double get_fps(self)
    cpdef void reset(self)

cdef class StableClock(Clock):
    cdef double _accumulator
    cdef double _target_dt

    cpdef int tick(self, double framerate=*)