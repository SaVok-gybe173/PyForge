# distutils: language = c
# cython: language_level=3, boundscheck=False, wraparound=False, cdivision=True

cdef class Rect:
    def __init__(self, *args):

        cdef object arg, pos, size
        cdef Py_ssize_t n = len(args)

        if n == 0:
            self.x = self.y = self.w = self.h = 0
            return

        if n == 1:
            arg = args[0]
            if isinstance(arg, Rect):
                self.x = (<Rect>arg).x
                self.y = (<Rect>arg).y
                self.w = (<Rect>arg).w
                self.h = (<Rect>arg).h
                return
            if isinstance(arg, (tuple, list)):
                if len(arg) == 4:
                    self.x = int(arg[0])
                    self.y = int(arg[1])
                    self.w = int(arg[2])
                    self.h = int(arg[3])
                    return
                if len(arg) == 2:
                    pos, size = arg[0], arg[1]
                    self.x = int(pos[0])
                    self.y = int(pos[1])
                    self.w = int(size[0])
                    self.h = int(size[1])
                    return
            if (hasattr(arg, "x") and hasattr(arg, "y")
                    and hasattr(arg, "w") and hasattr(arg, "h")):
                self.x = int(arg.x)
                self.y = int(arg.y)
                self.w = int(arg.w)
                self.h = int(arg.h)
                return
            raise TypeError(f"Cannot create Rect from {arg!r}")

        if n == 2:
            pos, size = args[0], args[1]
            self.x = int(pos[0])
            self.y = int(pos[1])
            self.w = int(size[0])
            self.h = int(size[1])
            return

        if n == 4:
            self.x = int(args[0])
            self.y = int(args[1])
            self.w = int(args[2])
            self.h = int(args[3])
            return

        raise TypeError(f"Cannot create Rect from {args!r}")

    # Магические методы
    def __repr__(self):
        return f"<Rect({self.x}, {self.y}, {self.w}, {self.h})>"

    def __iter__(self):
        yield self.x
        yield self.y
        yield self.w
        yield self.h

    def __len__(self):
        return 4

    def __getitem__(self, index):
        return (self.x, self.y, self.w, self.h)[index]

    def __eq__(self, other):
        cdef Rect r
        if isinstance(other, Rect):
            r = <Rect>other
            return (self.x == r.x and self.y == r.y
                    and self.w == r.w and self.h == r.h)
        if isinstance(other, (tuple, list)) and len(other) == 4:
            return (self.x, self.y, self.w, self.h) == tuple(other)
        return NotImplemented

    def __hash__(self):
        raise TypeError(f"unhashable type: '{type(self).__name__}'")

    # Виртуальные атрибуты
    @property
    def top(self) -> int:
        return self.y

    @top.setter
    def top(self, value):
        self.y = int(value)

    @property
    def left(self) -> int:
        return self.x

    @left.setter
    def left(self, value):
        self.x = int(value)

    @property
    def bottom(self) -> int:
        return self.y + self.h

    @bottom.setter
    def bottom(self, value):
        self.y = int(value) - self.h

    @property
    def right(self) -> int:
        return self.x + self.w

    @right.setter
    def right(self, value):
        self.x = int(value) - self.w

    @property
    def centerx(self) -> int:
        return self.x + (self.w >> 1)

    @centerx.setter
    def centerx(self, value):
        self.x = int(value) - (self.w >> 1)

    @property
    def centery(self) -> int:
        return self.y + (self.h >> 1)

    @centery.setter
    def centery(self, value):
        self.y = int(value) - (self.h >> 1)

    @property
    def center(self) -> tuple[int, int]:
        return (self.x + (self.w >> 1), self.y + (self.h >> 1))

    @center.setter
    def center(self, value):
        self.x = int(value[0]) - (self.w >> 1)
        self.y = int(value[1]) - (self.h >> 1)

    @property
    def topleft(self) -> tuple[int, int]:
        return (self.x, self.y)

    @topleft.setter
    def topleft(self, value):
        self.x = int(value[0])
        self.y = int(value[1])

    @property
    def topright(self) -> tuple[int, int]:
        return (self.x + self.w, self.y)

    @topright.setter
    def topright(self, value):
        self.x = int(value[0]) - self.w
        self.y = int(value[1])

    @property
    def bottomleft(self) -> tuple[int, int]:
        return (self.x, self.y + self.h)

    @bottomleft.setter
    def bottomleft(self, value):
        self.x = int(value[0])
        self.y = int(value[1]) - self.h

    @property
    def bottomright(self) -> tuple[int, int]:
        return (self.x + self.w, self.y + self.h)

    @bottomright.setter
    def bottomright(self, value):
        self.x = int(value[0]) - self.w
        self.y = int(value[1]) - self.h

    @property
    def midtop(self) -> tuple[int, int]:
        return (self.x + (self.w >> 1), self.y)

    @midtop.setter
    def midtop(self, value):
        self.x = int(value[0]) - (self.w >> 1)
        self.y = int(value[1])

    @property
    def midleft(self) -> tuple[int, int]:
        return (self.x, self.y + (self.h >> 1))

    @midleft.setter
    def midleft(self, value):
        self.x = int(value[0])
        self.y = int(value[1]) - (self.h >> 1)

    @property
    def midbottom(self) -> tuple[int, int]:
        return (self.x + (self.w >> 1), self.y + self.h)

    @midbottom.setter
    def midbottom(self, value):
        self.x = int(value[0]) - (self.w >> 1)
        self.y = int(value[1]) - self.h

    @property
    def midright(self) -> tuple[int, int]:
        return (self.x + self.w, self.y + (self.h >> 1))

    @midright.setter
    def midright(self, value):
        self.x = int(value[0]) - self.w
        self.y = int(value[1]) - (self.h >> 1)

    @property
    def size(self) -> tuple[int, int]:
        return (self.w, self.h)

    @size.setter
    def size(self, value):
        self.w = int(value[0])
        self.h = int(value[1])

    @property
    def width(self) -> int:
        return self.w

    @width.setter
    def width(self, value):
        self.w = int(value)

    @property
    def height(self) -> int:
        return self.h

    @height.setter
    def height(self, value):
        self.h = int(value)

    # Копирование
    def copy(self) -> Rect:
        return Rect(self.x, self.y, self.w, self.h)

    # Перемещение и изменение размера
    cpdef Rect move(self, int x, int y):
        return Rect(self.x + x, self.y + y, self.w, self.h)

    cpdef void move_ip(self, int x, int y):
        self.x += x
        self.y += y

    cpdef Rect inflate(self, int x, int y):
        return Rect(self.x - (x >> 1), self.y - (y >> 1), self.w + x, self.h + y)

    cpdef void inflate_ip(self, int x, int y):
        self.x -= (x >> 1)
        self.y -= (y >> 1)
        self.w += x
        self.h += y

    cpdef Rect clamp(self, other):
        cdef Rect result = Rect(self.x, self.y, self.w, self.h)
        result.clamp_ip(other)
        return result

    cpdef void clamp_ip(self, other):
        cdef Rect o
        if isinstance(other, Rect):
            o = <Rect>other
        else:
            o = Rect(other)

        if self.w >= o.w:
            self.x = o.x + ((o.w - self.w) >> 1)
        elif self.x < o.x:
            self.x = o.x
        elif self.x + self.w > o.x + o.w:
            self.x = o.x + o.w - self.w

        if self.h >= o.h:
            self.y = o.y + ((o.h - self.h) >> 1)
        elif self.y < o.y:
            self.y = o.y
        elif self.y + self.h > o.y + o.h:
            self.y = o.y + o.h - self.h

    cpdef Rect clip(self, other):
        cdef Rect o
        if isinstance(other, Rect):
            o = <Rect>other
        else:
            o = Rect(other)
        cdef int x1 = self.x if self.x > o.x else o.x
        cdef int y1 = self.y if self.y > o.y else o.y
        cdef int sx2 = self.x + self.w
        cdef int ox2 = o.x + o.w
        cdef int x2 = sx2 if sx2 < ox2 else ox2
        cdef int sy2 = self.y + self.h
        cdef int oy2 = o.y + o.h
        cdef int y2 = sy2 if sy2 < oy2 else oy2
        if x2 <= x1 or y2 <= y1:
            return Rect(self.x, self.y, 0, 0)
        return Rect(x1, y1, x2 - x1, y2 - y1)

    cpdef Rect fit(self, other):
        cdef Rect o
        if isinstance(other, Rect):
            o = <Rect>other
        else:
            o = Rect(other)
        if self.w <= 0 or self.h <= 0 or o.w <= 0 or o.h <= 0:
            return Rect(o.x, o.y, 0, 0)

        cdef double aspect_self = <double>self.w / <double>self.h
        cdef double aspect_other = <double>o.w / <double>o.h
        cdef int new_w, new_h

        if aspect_self > aspect_other:
            new_w = o.w
            new_h = <int>(o.w / aspect_self)
        else:
            new_h = o.h
            new_w = <int>(o.h * aspect_self)

        cdef int new_x = o.x + ((o.w - new_w) >> 1)
        cdef int new_y = o.y + ((o.h - new_h) >> 1)
        return Rect(new_x, new_y, new_w, new_h)

    cpdef void normalize(self):
        if self.w < 0:
            self.x += self.w
            self.w = -self.w
        if self.h < 0:
            self.y += self.h
            self.h = -self.h

    # Проверка коллизий
    cpdef bint colliderect(self, other):
        cdef Rect o
        if isinstance(other, Rect):
            o = <Rect>other
        else:
            o = Rect(other)
        if self.w <= 0 or self.h <= 0 or o.w <= 0 or o.h <= 0:
            return False
        return (self.x < o.x + o.w and o.x < self.x + self.w
                and self.y < o.y + o.h and o.y < self.y + self.h)

    cpdef bint collidepoint(self, int x, int y):
        return (self.x <= x < self.x + self.w
                and self.y <= y < self.y + self.h)

    cpdef bint contains(self, other):
        cdef Rect o
        if isinstance(other, Rect):
            o = <Rect>other
        else:
            o = Rect(other)
        return (self.x <= o.x and self.y <= o.y
                and o.x + o.w <= self.x + self.w
                and o.y + o.h <= self.y + self.h)

    cpdef int collidelist(self, other_list):
        cdef int i = 0
        for r in other_list:
            if self.colliderect(r):
                return i
            i += 1
        return -1

    cpdef object collidelistall(self, other_list):
        return [i for i, r in enumerate(other_list) if self.colliderect(r)]

    cpdef object collidedict(self, other_dict, int rects_values = 0):
        for key, value in other_dict.items():
            r = key if rects_values == 1 else value
            if self.colliderect(r):
                return (key, value)
        return None

    cpdef object collidedictall(self, other_dict, int rects_values = 0):
        return [(key, value) for key, value in other_dict.items()
                if self.colliderect(key if rects_values == 1 else value)]

    # Объединение и промежутки
    cpdef Rect union(self, other):
        cdef Rect result = Rect(self.x, self.y, self.w, self.h)
        result.union_ip(other)
        return result

    cpdef void union_ip(self, other):
        cdef Rect o
        if isinstance(other, Rect):
            o = <Rect>other
        else:
            o = Rect(other)
        cdef int x1 = self.x if self.x < o.x else o.x
        cdef int y1 = self.y if self.y < o.y else o.y
        cdef int sx2 = self.x + self.w
        cdef int ox2 = o.x + o.w
        cdef int x2 = sx2 if sx2 > ox2 else ox2
        cdef int sy2 = self.y + self.h
        cdef int oy2 = o.y + o.h
        cdef int y2 = sy2 if sy2 > oy2 else oy2
        self.x = x1
        self.y = y1
        self.w = x2 - x1
        self.h = y2 - y1

    cpdef Rect unionall(self, other_seq):
        cdef Rect result = Rect(self.x, self.y, self.w, self.h)
        result.unionall_ip(other_seq)
        return result

    cpdef void unionall_ip(self, other_seq):
        for r in other_seq:
            self.union_ip(r)

    cpdef Rect gap(self, other):
        cdef Rect o
        if isinstance(other, Rect):
            o = <Rect>other
        else:
            o = Rect(other)
        if self.colliderect(o):
            return Rect(self.x, self.y, 0, 0)

        cdef int gx, gw, gy, gh

        if self.x + self.w <= o.x:
            gx = self.x + self.w
            gw = o.x - gx
        elif o.x + o.w <= self.x:
            gx = o.x + o.w
            gw = self.x - gx
        else:
            gx = self.x
            gw = 0

        if self.y + self.h <= o.y:
            gy = self.y + self.h
            gh = o.y - gy
        elif o.y + o.h <= self.y:
            gy = o.y + o.h
            gh = self.y - gy
        else:
            gy = self.y
            gh = 0

        return Rect(gx, gy, gw, gh)

    # Мост в SDL2
    
    cdef c_SDL_Rect to_c_SDL_Rect(self):
        cdef c_SDL_Rect rect
        rect.x = <int>self.x
        rect.y = <int>self.y
        rect.w = <int>self.w
        rect.h = <int>self.h
        return rect

    cpdef SDL_Rect to_SDL_Rect(self):
        cdef SDL_Rect rect = SDL_Rect()
        rect.x = self.x
        rect.y = self.y
        rect.w = self.w
        rect.h = rect.h
        return rect