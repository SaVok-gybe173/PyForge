"""
Модуль со структурой класса окна
"""
from typing import Type, TypeVar, TypedDict, NotRequired
from threading import Thread
from traceback import extract_tb
from .scene import Scene, EVENTS_METHOD
from ..gpu.locals import IS_IMPORT_GL, InitGl
from ..base.logger import printError, printInfo
from ..pfmath.time import Clock
from .event import EVENT_NAMES, CommonEvent, QuitEvent, get as getevent, Event
from .surface import Surface
from .platform import is_ios, is_android
from sdl2.video import (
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
    SDL_WINDOWPOS_ISCENTERED as WINDOWPOS_ISCENTERED
)

import sdl2
import ctypes
import sys



_T = TypeVar('Scene')
class Window:
    _scene: list[Scene]            # все сцены в приложении
    condition: int = 0          # номер сцены которая активна
    min_size: tuple[int, int] = (50, 50)    # минимальный размер
    button_state: int           # состояние кнопки мыши
    mouse_pos: tuple[int, int]   # ординаты мышки в окне

    def addScene(self, *scene: _T) -> None: # Добавляет в конец и инициализирует сцену
        for sc in scene:
            self._scene.append(sc(self.win))

    def initOpenGL(self) -> None: # Запуск инициализацию OpenGL в любых случаев
        self.opengl = InitGl() 

        if self.opengl and IS_IMPORT_GL:
            #glClearColor(self.color[0]/255, self.color[1]/255, self.color[2]/255, 1)
            self.opengl.initialization_fun()

    def __init__(self,
                caption: str | bytes = b'My Engine',
                point: tuple[int, int] | None = None,
                size: tuple[int, int] = (400, 300), 
                color: tuple[int, int, int] = (255, 255, 255), 
                scene: list[_T] | None = None, 
                *, 
                fps: int | float = 60, 
                flags: int = 0,
                display_index: int = 0
                ):
        printInfo(f"Начало инициализации класса {self}")
        
        self.__flags = flags
        self.__size = size
        self.__point = point
        self.__caption = caption if isinstance(caption, bytes) else caption.encode("utf-8")
        self.__display_index = display_index

        self.color = color
        self.fps = fps

        self.process = None
        self.running = True

        self._scene = []
        self.temporarily_scene = [Scene] if scene is None else scene
    
    def _ran_scene(self, index: int):
        printInfo(f"[START] {self.temporarily_scene[index].__name__}")
        try:
            self._scene[index] = self.temporarily_scene[index](self)
            printInfo(f"[FINISH] {self.temporarily_scene[index].__name__}")
        except Exception as e:
            self._scene[index] = Scene()
            for frame in extract_tb(e.__traceback__):
                printError(f"[{self.temporarily_scene[index].__name__}] [{frame.name}] {e}")
            raise e

    def _start_scenes(self) -> None:
        for _ in range(self.temporarily_scene.__len__()):
            self._scene.append(None)

        threads: list[Thread] = []
        for scene in range(self.temporarily_scene.__len__()):
            
            threads.append(Thread(target=self._ran_scene , args = (scene, ), daemon=True),)
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join()
        del self.temporarily_scene

    def run_window(self):
        """
        Главный цикл для работы
        """

        result = sdl2.SDL_Init(sdl2.SDL_INIT_VIDEO)

        if result != 0:
            printError(f"[Window] Не удалось создать окно (код ошибки {result})")
            return result

        # выбор дисплея
        if sdl2.SDL_GetNumVideoDisplays() < self.__display_index:
            self.__display_index = sdl2.SDL_GetNumVideoDisplays()
        elif self.__display_index < 0:
            self.__display_index = sdl2.SDL_GetNumVideoDisplays()-self.__display_index
        
        # информация о дисплее
        mode = sdl2.SDL_DisplayMode()
        result = sdl2.SDL_GetCurrentDisplayMode(self.__display_index, mode)
        if result == 0:
            if is_ios() or is_android():
                self.__point = (sdl2.SDL_WINDOWPOS_UNDEFINED, sdl2.SDL_WINDOWPOS_UNDEFINED)
                self.__size
                self.__flags = self.__flags | WINDOW_FULLSCREEN_DESKTOP
            else:
                self.__point = self.__point if not self.__point is None else (WINDOWPOS_CENTERED_DISPLAY(self.__display_index), WINDOWPOS_CENTERED_DISPLAY(self.__display_index))
        else:
            printError(f"[Window] Не удалось получить разрешение дисплея (код ошибки {result})")
        del result

        # главное окно
        self.win: sdl2.SDL_Window = sdl2.SDL_CreateWindow(
            self.__caption,
            self.__point[0], self.__point[1],
            self.__size[0], self.__size[1],
            self.__flags,
        )
        if not self.win:
            printError(sdl2.SDL_GetError().decode())

        # размеры
        w = ctypes.c_int()
        h = ctypes.c_int()

        sdl2.SDL_GetWindowSize(self.win, w, h)
        printInfo(f"[{self.win}] Размер окна: {w.value} x {h.value}")

        if is_ios() or is_android():
            self.__size = (w.value, h.value)

        # Инициализация подсистем
        self.initOpenGL()
        self._start_scenes()

        self.surface = Surface(self.holst, owned=False)
        self.clock_fps = Clock()

        # ссылка на координаты мышки на экране
        x = ctypes.c_int(0)
        y = ctypes.c_int(0)

        # изменение размеров (если платформа поменяла размер
        declared_size = (self.holst.contents.w, self.holst.contents.h)
        if declared_size != self.__size:
            scale = (
        self.__size[0] - declared_size[0],
        self.__size[1] - declared_size[1],
            )
            self.size_update(declared_size, self.__size, scale)
            self.__size = declared_size

        while self.running:
            use_gl = self.opengl and IS_IMPORT_GL
            dt = self.clock_fps.tick(self.fps) / 1000.0     # ограничение фпс и тпс

            if use_gl:
                self.opengl.clear()
            else:
                #self.surface._surface = self.holst
                # self.color должен быть кортежем (r,g,b) или sdl2.SDL_Color
                self.surface.fill(self.color)

            # текущая позиция мыши
            self.button_state = sdl2.mouse.SDL_GetMouseState(ctypes.byref(x), ctypes.byref(y))
            self.mouse_pos =  (x.value, y.value)

            # обновление активной сцены
            self.update(dt)

            for event in getevent():
                if event.type == sdl2.SDL_QUIT:
                    self.close(event.common, event.quit)
                    break
                elif event.type == sdl2.SDL_WINDOWEVENT and \
                 event.window.event == sdl2.SDL_WINDOWEVENT_SIZE_CHANGED:
                    new_w = event.window.data1
                    new_h = event.window.data2
                    old_w, old_h = self.__size
                    scale = (new_w-old_w, new_h-old_h)
                    self.size_update(self.__size, (new_w, new_h), scale)

                    if self.opengl and IS_IMPORT_GL:
                        # Обновляем viewport OpenGL
                        import OpenGL.GL as GL
                        GL.glViewport(0, 0, new_w, new_h)

                    # новые кординаты в событии, что бы получить стратве надо вызвать size
                    self.eventManager(event)
                    self.__size = (new_w, new_h)
                    self.surface.rebind(self.holst, True)
                    continue
                else:
                    self.event(event)
                self.eventManager(event)    # запуск методов с событием

            self.draw(self.surface)
            if use_gl:
                sdl2.SDL_GL_SwapWindow(self.win)
            else:
                sdl2.SDL_UpdateWindowSurface(self.win)
        sdl2.SDL_DestroyWindow(self.win)
        sys.exit()

    def eventManager(self, event: Event) -> None:
        name = EVENT_NAMES.get(event.type)
        if name and name in EVENTS_METHOD:
            EVENTS_METHOD[name](self._scene[self.condition], event)

    def size_update(self, old: tuple[int], new: tuple[int], scale: tuple[int, int]) -> None:
        for scene in self._scene:
            scene.size_update(old, new, scale)

    def event(self, event: Event) -> None:
        self._scene[self.condition].event(event)

    def draw(self, scene: Surface) -> None: # отрисовка активной сцены
        self._scene[self.condition].draw(scene)

    def close(self, common: CommonEvent, quit: QuitEvent) -> None:
        self.running = False
        for scene in self._scene:
            scene.quit(common, quit)

    def update(self, dt: float) -> None:
        self._scene[self.condition].update(dt)

    def start(self) -> None:
        self.run_window()

    def is_alive(self) -> bool:
        return self.running
    
    def join(self) -> None: ... # затычка

    def kill(self) -> None:
        self.close()

    def fill(self, color: tuple[int, int, int]) -> None:
        self.color = color

    def set_condition(self, condition: str | int) -> bool:
        if isinstance(condition, str):
            sceneName = [i.__class__.__name__ for i in self._scene]
            if condition in sceneName:
                index = sceneName.index(condition)
                printInfo(f"[SCENE] Сцена перешла на новую [{self._scene[self.condition].__class__.__name__}][{self.condition}] -> [{condition}][{index}] ")
                self.condition = index
                return True
        elif isinstance(condition, int):
            if len(self._scene) > condition:
                printInfo(f"[SCENE] Сцена перешла на новую  [{self._scene[self.condition].__class__.__name__}][{self.condition}] -> [{self._scene[condition].__class__.__name__}][{condition}] ")
                self.condition = condition
                return True
        return False
            

    # размеры
    @property
    def size(self) -> list[int, int]:
        return self.__size
    @size.setter 
    def size(self, size: list[int, int]):
        self.__size = size

    # поверхность
    @property
    def holst(self) -> sdl2.SDL_Surface:
        return sdl2.SDL_GetWindowSurface(self.win)

    # название
    @property
    def caption(self) -> str:
        """
        Возвращает текущий заголовок.
        """
        return self.__caption.decode("utf-8")

    @caption.setter
    def caption(self, caption: str | object | bytes) -> None:
        """
        Устанавливает новый заголовок окна.
        """
        if isinstance(caption, bytes):
            caption = bytes.decode(caption, "utf-8")
        elif not type(caption) is str:
            caption = str(caption)
        self.__caption = caption.encode("utf-8")
        sdl2.SDL_SetWindowTitle(self.win, self.__caption)
    

