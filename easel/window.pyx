"""
Модуль со структурой класса окна
"""
from threading import Thread
from traceback import extract_tb
from .scene import Scene, EVENTS_METHOD
#from ..gpu.locals import IS_IMPORT_GL, InitGl
IS_IMPORT_GL = False
from ..base.logger import printError, printInfo
from .event import EVENT_NAMES
from .platform import is_ios, is_android

from .._sdl2.video cimport (
    SDL_WINDOW_FULLSCREEN as WINDOW_FULLSCREEN,
    SDL_WINDOW_FULLSCREEN_DESKTOP as WINDOW_FULLSCREEN_DESKTOP,
    SDL_WINDOW_OPENGL as WINDOW_OPENGL,
    SDL_WINDOW_HIDDEN as WINDOW_HIDDEN,
    SDL_WINDOW_RESIZABLE as WINDOW_RESIZABLE,
    SDL_WINDOW_MAXIMIZED as WINDOW_MAXIMIZED,
    SDL_WINDOW_SHOWN as WINDOW_SHOWN,

    SDL_WINDOWPOS_CENTERED as WINDOWPOS_CENTERED,
    SDL_WINDOWPOS_CENTERED_MASK as WINDOWPOS_CENTERED_MASK,
    SDL_WINDOWPOS_CENTERED_DISPLAY as WINDOWPOS_CENTERED_DISPLAY,
    SDL_WINDOWPOS_ISCENTERED as WINDOWPOS_ISCENTERED,

    SDL_Window, SDL_DisplayMode
)

from .._sdl2.video cimport (SDL_GetNumVideoDisplays, 
                            SDL_DisplayMode, SDL_GetCurrentDisplayMode,
                            SDL_Window, SDL_CreateWindow,
                            SDL_GetWindowSize,
                            
                            SDL_Surface, SDL_GetWindowSurface,
                            SDL_GL_SwapWindow, SDL_UpdateWindowSurface,
                            SDL_DestroyWindow, SDL_SetWindowTitle
                            )

from .._sdl2.events cimport (SDL_Event, SDL_PeepEvents, SDL_PumpEvents,
                            SDL_GETEVENT, SDL_QUIT, SDL_WINDOWEVENT, SDL_WINDOWEVENT_SIZE_CHANGED,
                            SDL_QuitEvent, SDL_CommonEvent)


cdef class Window:
    def addScene(self, *scene) -> None: # Добавляет в конец и инициализирует сцену
        for sc in scene:
            self._scene.append(sc(self.win))

    cpdef void initOpenGL(self): # Запуск инициализацию OpenGL в любых случаев
        pass

    def __cinit__(self, *args, **kwargs):
        self.min_size = (50, 50)
        self.button_state = 0
        self.mouse_pos = (0, 0)
        self._scene = []
        self.running = True
        self.opengl = False

    def __init__(self,
                str caption = 'My Engine',
                object point = None,
                tuple size = (400, 300), 
                tuple color = (255, 255, 255), 
                object scene = None, 
                uint32_t fps = 60, 
                uint32_t flags = 0,
                int display_index = 0
                ):
        printInfo(f"Начало инициализации класса {self}")
        
        self.__flags = flags
        self.__size = size
        self.__point = point
        self.__caption = caption
        self.__display_index = display_index

        self.color = color
        self.fps = fps

        self.temporarily_scene = [Scene] if scene is None else scene
    
    cdef void _ran_scene(self, int index):
        printInfo(f"[START] {self.temporarily_scene[index].__name__}")
        cdef object frame
        try:
            self._scene[index] = self.temporarily_scene[index](self)
            printInfo(f"[FINISH] {self.temporarily_scene[index].__name__}")
        except Exception as e:
            self._scene[index] = Scene(self)
            for frame in extract_tb(e.__traceback__):
                printError(f"[{self.temporarily_scene[index].__name__}] [{frame.name}] {e}")
            raise e

    cdef void _start_scenes(self):
        for _ in range(self.temporarily_scene.__len__()):
            self._scene.append(None)

        cdef list threads = []
        for scene in range(self.temporarily_scene.__len__()):
            
            threads.append(Thread(target=self._ran_scene , args = (scene, ), daemon=True),)
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join()
        self.temporarily_scene = None

    cpdef void run_window(self):
        """
        Главный цикл для работы
        """

        # выбор дисплея
        if SDL_GetNumVideoDisplays() < self.__display_index:
            self.__display_index = SDL_GetNumVideoDisplays()
        elif self.__display_index < 0:
            self.__display_index = SDL_GetNumVideoDisplays()-self.__display_index
        
        # информация о дисплее
        cdef SDL_DisplayMode mode
        try:
            mode = SDL_GetCurrentDisplayMode(self.__display_index)
            if is_ios() or is_android():
                self.__point = (0x1FFF0000, 0x1FFF0000)
                self.__size
                self.__flags = self.__flags | WINDOW_FULLSCREEN
            else:
                self.__point = self.__point if not self.__point is None else (WINDOWPOS_CENTERED_DISPLAY(self.__display_index), WINDOWPOS_CENTERED_DISPLAY(self.__display_index))
        except RuntimeError as e:
            printError(f"[Window] Не удалось получить разрешение дисплея ({e})")

        # главное окно
        try:
            self.win = SDL_CreateWindow(
                self.__caption,
                <int>self.__point[0], <int>self.__point[1],
                <int>self.__size[0], <int>self.__size[1],
                <uint32_t>self.__flags,
            )
        except RuntimeError as e:
            printError(f"[Window] Ошибка при создание окна {e}")

        self.__size = <tuple>SDL_GetWindowSize(self.win)
        printInfo(f"[{self.win}] Размер окна: {self.__size[0]} x {self.__size[1]}")

        # Инициализация подсистем
        self.initOpenGL()
        self._start_scenes()

        self.surface = Surface(self.holst, owned=False)
        self.clock_fps = Clock()

        # изменение размеров (если платформа поменяла размер
        cdef tuple declared_size = self.surface.get_size()
        cdef tuple scale
        if declared_size != self.__size:
            scale = (
                self.__size[0] - declared_size[0],
                self.__size[1] - declared_size[1],
            )
            self.size_update(declared_size, self.__size, scale)
            self.__size = declared_size

        cdef double dt
        cdef SDL_Event event
        cdef int new_w, new_h, old_w, old_h
        cdef int x = 0
        cdef int y = 0

        while self.running:
            self.use_gl = self.opengl and IS_IMPORT_GL
            dt = <double>self.clock_fps.tick(self.fps) / 1000.0     # ограничение фпс и тпс

            #if self.use_gl:
            #    self.opengl.clear()
            #else:
            #    self.surface.backend._surface = self.holst
                # self.color должен быть кортежем (r,g,b) или sdl2.SDL_Color
            self.surface.fill(self.color)

            # текущая позиция мыши
            self.button_state = c_SDL_GetMouseState(&x, &y)
            self.mouse_pos = (x, y)

            # обновление активной сцены
            self.update(dt)

            SDL_PumpEvents()
            for event in SDL_PeepEvents(64, SDL_GETEVENT, 0, 0xFFFFFFFF):
                if event.type == SDL_QUIT:
                    self.close(event.common, event.quit)
                    break
                elif event.type == SDL_WINDOWEVENT:
                    if event.window.event == SDL_WINDOWEVENT_SIZE_CHANGED:
                        new_w = <int>event.window.data1
                        new_h = <int>event.window.data2
                        old_w, old_h = <int>self.__size[0], <int>self.__size[0]
                        scale = (new_w-old_w, new_h-old_h)
                        self.size_update(self.__size, (new_w, new_h), scale)

                        #if self.opengl and IS_IMPORT_GL:
                            # Обновляем viewport OpenGL
                            #import OpenGL.GL as GL
                            #GL.glViewport(0, 0, new_w, new_h)

                        # новые кординаты в событии, что бы получить стратве надо вызвать size
                        self.eventManager(event)
                        self.__size = (new_w, new_h)
                        self.surface.rebind(self.holst, True)
                        continue
                else:
                    self.event(event)
                self.eventManager(event)    # запуск методов с событием

            self.draw(self.surface)
            if self.use_gl:
                SDL_GL_SwapWindow(self.win)
            else:
                SDL_UpdateWindowSurface(self.win)
        SDL_DestroyWindow(self.win)

    cpdef void eventManager(self, SDL_Event event):
        name = EVENT_NAMES.get(event.type)
        if name and name in EVENTS_METHOD:
            EVENTS_METHOD[name](self._scene[self.condition], event)

    cpdef void size_update(self, tuple old, tuple new, tuple scale):
        cdef object scene
        for scene in self._scene:
            scene.size_update(old, new, scale)

    cpdef void event(self, SDL_Event event):
        self._scene[self.condition].event(event)

    cpdef void draw(self, Surface sur): # отрисовка активной сцены
        self._scene[self.condition].draw(sur)

    cpdef void close(self, SDL_CommonEvent common, SDL_QuitEvent quit):
        self.running = False
        cdef object scene
        for scene in self._scene:
            scene.quit(common, quit)

    cpdef void update(self, double dt):
        self._scene[self.condition].update(dt)

    cpdef void start(self):
        self.run_window()

    cpdef bint is_alive(self):
        return self.running
    
    cpdef void join(self): ... # затычка

    cpdef void kill(self):
        #self.close()
        pass

    cpdef void fill(self, tuple color):
        self.color = color

    cpdef bint set_condition(self, object condition):
        cdef list sceneName
        cdef int int_condition
        cdef str str_condition
        if isinstance(condition, str):
            str_condition = <str>condition
            sceneName = [i.__class__.__name__ for i in self._scene]
            if str_condition in sceneName:
                int_condition = sceneName.index(str_condition)
                printInfo(f"[SCENE] Сцена перешла на новую [{self._scene[self.condition].__class__.__name__}][{self.condition}] -> [{str_condition}][{int_condition}] ")
                self.condition = int_condition
                return True
        elif isinstance(condition, int):
            int_condition = <int>condition
            if len(self._scene) > int_condition:
                printInfo(f"[SCENE] Сцена перешла на новую  [{self._scene[self.condition].__class__.__name__}][{self.condition}] -> [{self._scene[int_condition].__class__.__name__}][{int_condition}] ")
                self.condition = int_condition
                return True
        return False

    # размеры
    @property
    def size(self):
        return self.__size
    @size.setter 
    def size(self, object size):
        self.__size = (size[0], size[1])

    # поверхность
    @property
    def holst(self) -> SDL_Surface:
        return SDL_GetWindowSurface(self.win)

    # название
    @property
    def caption(self) -> str:
        """
        Возвращает текущий заголовок.
        """
        return self.__caption

    @caption.setter
    def caption(self, object caption) -> None:
        """
        Устанавливает новый заголовок окна.
        """
        cdef str titl
        if isinstance(caption, bytes):
            titl = (<bytes>caption).decode("utf-8")
        elif isinstance(caption, str):
            titl = <str>caption
        elif not type(caption) is str:
            titl = str(caption)
        if self.__caption == titl:
            return
        self.__caption = titl
        SDL_SetWindowTitle(self.win, titl)
    

