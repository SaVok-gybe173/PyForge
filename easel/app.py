from .window import (Window, extract_tb, Scene)
from .._sdl2.video import (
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
)

from ..mods.mod import FrameMod
from ..base.logger import printError
from ..image.surface import Surface

import importlib.util as util
import os

class App(Window):
    
    mods_dir: str                       # Путь к папке с модами 
    mods_list: list[FrameMod] = []      # Объекты модов
    mod_info = dict()                   # Информация о моде
    mod_load = [".py", ".pyc", ".pyd"]  # Расширения которые нужно загрузить
    
    
    def __init__(self,
                caption: str | bytes = 'My Engine',
                point: tuple[int, int] | None = None,
                size: tuple[int, int] = (400, 300), 
                color: tuple[int, int, int] = (255, 255, 255), 
                scene: list | None = None, 
                *, 
                fps: int | float = 60, 
                mods_dir: str | None = None, 
                flags: int = 0
                ):
        """
        Инициализация главного класса управление окном
        
        Args:
            size (tuple[int, int]): размеры окна (width, height)
            color (tuple[int, int, int]): Цветовая палитра RGB заднего фона
            scene (list[T] | None): список классов сцен наследованные от главного класса (Scene)
            fps (int | float): кадры в секунду
            mod_dir (str | None): путь к папке с модами
            kwargs_set_mode (KwargsSetMode | None): параметры для создание окна (pg.display.set_mode)
        """
        self.mods_dir = mods_dir or os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mods')
        self._mod = not mods_dir is None
        super().__init__(caption, point, size, color, scene, fps=fps, flags=flags)

    def init(self, win: Surface) -> None:
        if self._mod:
            self.load_mods()
            for mod in self.mods_list:
                mod.start()
        
    def draw(self, win):
        super().draw(win)
        for i in self.mods_list:
            i.draw(win)
        
    def event(self, event):
        super().event(event)
        for i in self.mods_list:
            i.event(event)
        
    def close(self, common, quit):
        super().close( common, quit)
        for i in self.mods_list:
            i.close(common, quit)
        
    def load_mods(self):

        for filename in os.listdir(self.mods_dir):
            if max([filename.endswith(obf) for obf in self.mod_load]):
                spec = util.spec_from_file_location(f"{filename[:-3]}", os.path.join(self.mods_dir, filename))
                mod = util.module_from_spec(spec)
                spec.loader.exec_module(mod)
                if hasattr(mod, 'Main'):
                    try:
                        structure: FrameMod = mod.Main(self)
                        self.mods_list.append(structure)
                    except Exception as e:
                        for frame in extract_tb(e.__traceback__):
                            printError(f"[{mod.__name__}] [{frame.name}] {e}")
