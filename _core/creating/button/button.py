from copy import copy
from typing import Callable
from .animation import FrameAnimationButton
from ....easel import Point, PfObjectIMG, Surface
from ....easel.event import Event, CommonEvent, MouseMotionEvent, MouseButtonEvent, MOUSEBUTTONDOWN, MouseWheelEvent
from ....mouse import SYSTEM_CURSOR_HAND, SYSTEM_CURSOR_ARROW, CreateSystemCursor, SetCursor
from ....mouse.custom import Switch

BUTTON_CLICK_LCM = 3
BUTTON_CLICK_PCM = 1
BUTTON_CLICK_NO_CLICK = 0
BUTTON_CLICK_SCR = 2
BUTTON_CLICK_FORWARD = 4
BUTTON_CLICK_BACK = 5
    
class _Button(PfObjectIMG):
    is_click: Callable[[int], None]

    def __init__(self, page, left_top: Point | tuple[int, int], image: Surface, *, is_click: Callable[[int], None] | None = None):
        """
        Кнопка может работать в ручном режиме и также в автоматическом.
        
        Аргументы:
            page - ссылка на главное окно
            left_top: list[int, int] - координаты
            image: Surface - изображение (размеры)
            is_click: Callable[[int], None] - ссылка на функцию, которая принимает тип клика ButtonClick
        """
        super().__init__(page, left_top, image)
        self.is_click = (lambda _: None) if is_click is None else is_click
        self.mouse = Switch(SYSTEM_CURSOR_HAND, SYSTEM_CURSOR_ARROW)

    def mousemotion(self, common: CommonEvent, motion: MouseMotionEvent):
        self.mouse.mousemotion(self.rect, motion)

    def mousebuttondown(self, common: CommonEvent, button: MouseButtonEvent):
        if self.rect.collidepoint(button.x, button.y):
            self.is_click(button)

    def click(self,event: Event, i: int) -> bool:
        if event.type == MOUSEBUTTONDOWN:
            if event.button == i and self.rect.collidepoint(event.button.x, event.button.y):
                return True
        return False
    

    # Функции для отслеживания разных нажатий
    def lcm(self, event: Event) -> bool: return self.click(event, BUTTON_CLICK_PCM)
    def pcm(self, event: Event) -> bool: return self.click(event, BUTTON_CLICK_LCM)
    def scm(self, event: Event) -> bool: return self.click(event, BUTTON_CLICK_SCR)
    def forward(self, event: Event) -> bool: return self.click(event, BUTTON_CLICK_FORWARD)
    def back(self, event: Event) -> bool: return self.click(event, BUTTON_CLICK_BACK)
    
    def copy(self):
        cop = copy(self)
        return cop

    def setIsClick(self, fun: Callable[[int], None]) -> Callable[[int], None]:
        """
        Функция которая принимает другую функцию что бы вызвать ее во время нажатия. 
        Эта функция принимает int флаг в BUTTON_CLICK_*.
        """
        self._IsActiveSystemCursor = fun
        return fun

    def measure(self, avail_w, avail_h):
        if self.width <= 0 or self.height <= 0: return 0, 0
        a = min(avail_w / self.width, avail_h / self.height)
        return self.width * a, self.height * a

    def stop(self) -> None:
        "Сменяет тип мыши на self.cursor_arrow."
        return self.mouse.stop()

    def start(self) -> None:
        "Сменяет тип мыши на self.cursor_hand."
        return self.mouse.start()
    
    @property
    def cursor_hand(self) -> int:
        return self.mouse.cursor_hand

    @cursor_hand.setter
    def cursor_hand(self, cursor_hand: int) -> None:
        self.mouse.cursor_hand = cursor_hand

    @property
    def cursor_arrow(self) -> int:
        return self.mouse.cursor_arrow

    @cursor_arrow.setter
    def cursor_arrow(self, cursor_arrow: int) -> None:
        self.mouse.cursor_arrow = cursor_arrow

    @property
    def IsActiveSystemCursor(self) -> bool:
        return self.mouse.IsActiveSystemCursor

    @IsActiveSystemCursor.setter
    def IsActiveSystemCursor(self, IsActiveSystemCursor: bool) -> None:
        self.mouse.IsActiveSystemCursor = IsActiveSystemCursor


class _AnimationButton(_Button):
    def __init__(self, page, left_top: list[int, int] | Point, image: Surface,  animation: FrameAnimationButton = FrameAnimationButton(), *, is_click: Callable[[int], None] | None = None):
        """
        Этот класс похож на Button, он она принимает также класс анимации.

        Аргументы:
            page - ссылка на главное окно
            left_top - координаты
            image: Surface - изображение (размеры)
            animation: FrameAnimationButton - класс анимации
            
            is_click: Callable[[int], None] - ссылка на функцию, которая принимает тип клика ButtonClick
        """
        super().__init__(page, left_top, image, is_click=is_click)
        self.animation = animation
        self.animation(self)
    
    def event(self, event):
        self.animation.event(event)
        return super().event(event)

    def draw(self, win):
        super().draw(win)
        self.animation.draw(win)
    
    def update(self, dt: float):
        self.animation.update(dt)

    def effect(self):
        self.animation.effect()

    def mousemotion(self, common: CommonEvent, motion: MouseMotionEvent):
        self.animation.mousemotion(common, motion)
        super().mousemotion(common, motion)
    
    def mousebuttondown(self, common: CommonEvent, wheel: MouseWheelEvent):
        super().mousebuttondown(common, wheel)
        self.animation.mousebuttondown(common, wheel)