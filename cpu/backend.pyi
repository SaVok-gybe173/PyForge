"""CPU-бэкенд для рисования на SDL_Surface.

Позволяет создавать и манипулировать поверхностью на CPU:
- создание / копирование поверхности
- рисование (fill, blit, blit_scaled)
- цветовые ключи, альфа-модуляция, blend mode
- быстрый пиксельный доступ (get_at / set_at)
- clip-прямоугольник
- ручное управление памятью (free / __enter__ / __exit__)
"""
from typing import Any, Optional, Tuple, Union

from PyForge._sdl2.surface import SDL_Surface
from PyForge.pfmath.rect import Rect


# Тип для цвета: либо готовый пиксель (int - 32-бит), либо RGBA/RGB кортеж
Color = Union[int, Tuple[int, int, int], Tuple[int, int, int, int]]

# Тип для позиции: (x, y)
Pos = Tuple[int, int]

# Тип для clip: Rect, (x, y, w, h), ((x, y), (w, h)) или None
Clip = Union[Rect, Tuple[int, int, int, int], Tuple[Tuple[int, int], Tuple[int, int]], None]

# Тип для dst_rect в blit_scaled: Rect, (x, y, w, h) или SDL_Rect
DstRect = Union[Rect, Tuple[int, int, int, int], SDL_Surface]


class CPUbackend:
    """CPU-поверхность для 2D-рисования.

    Создаётся из:
    - `(width, height)` - пустая поверхность с заданным размером и форматом
      (RGBA32 при SRCALPHA, иначе RGB888);
    - другого `CPUbackend` - разделение указателя (без копирования, owned=False);
    - `SDL_Surface` из PyForge._sdl2.surface - обёртка вокруг готовой поверхности.

    Аргументы:
        sdl: tuple/list `(w, h)` | CPUbackend | SDL_Surface
        owned: True - CPUbackend владеет поверхностью и освободит её
               (в `free()` или при удалении); False - владелец кто-то другой.
        flags: флаги создания (используется бит `CPU_BACKEND_SRCALPHA`).
    """

    def __init__(
        self,
        sdl: Union[Tuple[int, int], "CPUbackend", SDL_Surface],
        owned: bool = True,
        flags: int = ...,
    ) -> None: ...

    #  Свойства

    @property
    def width(self) -> int:
        """Ширина поверхности (0, если освобождена)."""

    @property
    def height(self) -> int:
        """Высота поверхности (0, если освобождена)."""

    @property
    def has_alpha(self) -> bool:
        """True, если поверхность имеет альфа-канал (Amask != 0) или флаг SRCALPHA."""

    @property
    def pointer(self) -> int:
        """Адрес C-структуры SDL_Surface как int (0, если освобождена)."""

    def get_size(self) -> Tuple[int, int]:
        """Возвращает (width, height)."""

    #  Копирование / rebind

    def copy(self) -> "CPUbackend":
        """Возвращает независимую копию (SDL_DuplicateSurface)."""

    def rebind(
        self,
        sdl_surface: SDL_Surface,
        owned: bool = False,
    ) -> None:
        """Перепривязать CPUbackend к другой SDL_Surface.

        Старая поверхность не освобождается - за это отвечает владелец.
        Полезно для «переобувания» в существующую поверхность без создания
        нового CPUbackend (например, для переиспользования в цикле).
        """

    #  Рисование

    def fill(self, color: Color) -> None:
        """Залить всю поверхность цветом.

        color - int (готовый пиксель) или (r, g, b[, a]) кортеж.
        """

    def blit(
        self,
        source: "CPUbackend",
        dest_pos: Pos,
    ) -> None:
        """Скопировать пиксели из `source` в `self` в позицию `dest_pos`.

        Использует SDL_UpperBlit (аналог макроса SDL_BlitSurface).
        """

    def blit_scaled(
        self,
        src: "CPUbackend",
        dst_rect: DstRect,
    ) -> None:
        """Скопировать с масштабированием.

        dst_rect - Rect, (x, y, w, h) или SDL_Rect.
        Использует SDL_UpperBlitScaled (аналог макроса SDL_BlitScaled).
        """

    #  Цветовые ключи и альфа

    def set_colorkey(self, color: Color) -> None:
        """Установить прозрачный цвет (color key)."""

    def clear_colorkey(self) -> None:
        """Снять цветовой ключ."""

    def set_alpha(self, alpha: int) -> None:
        """Установить альфа-модуляцию (0..255)."""

    #  Blend mode

    def set_blendmode(self, mode: int) -> None:
        """Установить режим смешивания (SDL_BLENDMODE_*)."""

    def get_blendmode(self) -> int:
        """Получить текущий режим смешивания."""

    #  Пиксельный доступ

    def get_at(self, pos: Pos) -> Tuple[int, int, int, int]:
        """Получить цвет пикселя (r, g, b, a) в позиции `pos` = (x, y).

        Бросает IndexError, если координаты вне поверхности.
        """

    def set_at(self, pos: Pos, color: Color) -> None:
        """Установить цвет пикселя в позиции `pos` = (x, y).

        color - (r, g, b) или (r, g, b, a); отсутствующий альфа = 255.
        Или int - готовый пиксель в формате поверхности.
        Бросает IndexError, если координаты вне поверхности.
        """

    #  Clip

    def set_clip(self, clip: Clip) -> None:
        """Установить область отсечения.

        clip - Rect | (x, y, w, h) | ((x, y), (w, h)) | None.
        None - снять ограничение (full surface).
        """

    def get_clip(self) -> Rect:
        """Получить текущую область отсечения как Rect."""

    #  Жизненный цикл

    def free(self) -> None:
        """Освободить поверхность.

        После вызова `width`/`height` возвращают 0, любые операции -
        RuntimeError («Surface освобождена»).
        Безопасно вызывать несколько раз (idempotent).
        """

    def __dealloc__(self) -> None:
        """Cython-деструктор: освобождает поверхность, если owned=True."""

    def __enter__(self) -> "CPUbackend":
        """Контекстный менеджер: вход. Возвращает self."""

    def __exit__(self, *args: Any) -> None:
        """Контекстный менеджер: выход. Вызывает free()."""

    def __copy__(self) -> "CPUbackend":
        """copy.copy(s) -> s.copy()."""