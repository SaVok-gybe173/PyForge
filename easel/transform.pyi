# transform.pyi
from __future__ import annotations

from typing import (
    Any,
    Iterable,
    List,
    Literal,
    Optional,
    Sequence,
    Tuple,
    Union,
    overload,
)

from .surface import Surface
from ..pfmath.rect import Rect


#  Общие типы

_ColorValue = Union[
    int,                              # упакованный пиксель
    str,                              # имя цвета / "#RRGGBB"
    Tuple[int, int, int],             # RGB
    Tuple[int, int, int, int],        # RGBA
    List[int],                        # [r, g, b] или [r, g, b, a]
    Sequence[int],
]

_Coordinate = Tuple[int, int]
_RectLike = Union[
    Rect,
    Tuple[int, int, int, int],
    Tuple[_Coordinate, _Coordinate],
    Sequence[int],
]

_SizeLike = Union[
    Tuple[int, int],
    List[int],
    Sequence[int],
]

_Factor = Union[float, int, Tuple[float, float], List[float], Sequence[float]]

_SmoothscaleBackend = Literal["GENERIC", "MMX", "SSE"]


#  Основные функции

def flip(
    surface: Surface,
    flip_x: bool,
    flip_y: bool,
) -> Surface:
    """Переворачивает поверхность по горизонтали и/или вертикали.

    Args:
        surface: Исходная поверхность.
        flip_x: Отразить по горизонтали (слева-направо).
        flip_y: Отразить по вертикали (сверху-вниз).

    Returns:
        Новая перевёрнутая поверхность того же размера и формата.
    """
    ...


def scale(
    surface: Surface,
    size: _SizeLike,
    dest_surface: Optional[Surface] = None,
) -> Surface:
    """Масштабирует поверхность методом ближайшего соседа (быстро, без сглаживания).

    Args:
        surface: Исходная поверхность.
        size: Новый размер ``(width, height)``. Может быть больше или меньше исходного.
        dest_surface: Опциональная целевая поверхность нужного размера —
            результат записывается в неё и она же возвращается.

    Returns:
        Новая (или переданная ``dest_surface``) масштабированная поверхность.
    """
    ...


def scale_by(
    surface: Surface,
    factor: _Factor,
    dest_surface: Optional[Surface] = None,
) -> Surface:
    """Масштабирует поверхность на заданный коэффициент (pygame-ce).

    Args:
        surface: Исходная поверхность.
        factor: Скаляр (например ``1.5``) или пара ``(fx, fy)``.
        dest_surface: Опциональная целевая поверхность.

    Returns:
        Новая поверхность с размером ``(w * fx, h * fy)``.
    """
    ...


def rotate(surface: Surface, angle: float) -> Surface:
    """Поворачивает поверхность против часовой стрелки.

    Поворот выполняется без сглаживания, с расширением холста так, чтобы
    исходное изображение поместилось целиком.

    Args:
        surface: Исходная поверхность.
        angle: Угол в градусах (положительный — против часовой стрелки).

    Returns:
        Новая повёрнутая поверхность.
    """
    ...


def rotozoom(surface: Surface, angle: float, scale: float) -> Surface:
    """Поворот + масштабирование с билинейной фильтрацией за один проход.

    Args:
        surface: Исходная поверхность.
        angle: Угол поворота в градусах (против часовой стрелки).
        scale: Коэффициент масштабирования (``1.0`` — без изменения).

    Returns:
        Новая поверхность формата RGBA32.
    """
    ...


def scale2x(surface: Surface, dest_surface: Optional[Surface] = None) -> Surface:
    """Увеличивает поверхность в 2 раза алгоритмом Scale2X (AdvanceMAME).

    Сохраняет чёткие края без «лесенки», как у ``scale``.

    Args:
        surface: Исходная поверхность.
        dest_surface: Опциональная целевая поверхность размера ``(2w, 2h)``.

    Returns:
        Новая поверхность удвоенного размера.
    """
    ...


def chop(surface: Surface, rect: _RectLike) -> Surface:
    """Удаляет внутреннюю область, сдвигая углы вместе.

    Верхняя и нижняя части сдвигаются по вертикали, левая и правая — по
    горизонтали, «схлопывая» вырезанный прямоугольник.

    Args:
        surface: Исходная поверхность.
        rect: Прямоугольник, который нужно вырезать.

    Returns:
        Новая поверхность с уменьшенными размерами.
    """
    ...


def smoothscale(
    surface: Surface,
    size: _SizeLike,
    dest_surface: Optional[Surface] = None,
) -> Surface:
    """Масштабирует поверхность с билинейной фильтрацией (сглаженно).

    Args:
        surface: Исходная поверхность.
        size: Новый размер ``(width, height)``.
        dest_surface: Опциональная целевая поверхность.

    Returns:
        Новая сглаженная поверхность.
    """
    ...


#  Усреднение и цветовые преобразования

def average_surfaces(
    surfaces: Iterable[Surface],
    dest_surface: Optional[Surface] = None,
    palette_colors: bool = False,
) -> Surface:
    """Поэлементно усредняет несколько поверхностей одинакового размера.

    Args:
        surfaces: Последовательность поверхностей (не пустая, одинаковый размер).
        dest_surface: Опциональная целевая поверхность.
        palette_colors: Учитывать палитровые цвета (для 8-битных поверхностей).

    Returns:
        Новая поверхность — среднее всех входных.
    """
    ...


def average_color(surface: Surface) -> Tuple[int, int, int]:
    """Возвращает средний цвет поверхности.

    Прозрачные пиксели игнорируются.

    Args:
        surface: Исходная поверхность.

    Returns:
        Кортеж ``(r, g, b)``.
    """
    ...


def threshold(
    surface: Surface,
    search_color: _ColorValue,
    set_color: _ColorValue,
    threshold: int,
) -> Surface:
    """Заменяет цвета, близкие к ``search_color``, на ``set_color``.

    Расстояние считается в RGBA-пространстве; если ``dist <= threshold**2``,
    пиксель заменяется на ``set_color``, иначе остаётся без изменений.

    Args:
        surface: Исходная поверхность.
        search_color: Цвет-образец, к которому ищутся близкие пиксели.
        set_color: Цвет, которым заполняются попавшие пиксели.
        threshold: Порог «похожести» (в единицах расстояния).

    Returns:
        Новая поверхность с заменёнными пикселями.
    """
    ...


def grayscale(surface: Surface, dest_surface: Optional[Surface] = None) -> Surface:
    """Переводит поверхность в оттенки серого (luma BT.601).

    Args:
        surface: Исходная поверхность.
        dest_surface: Опциональная целевая поверхность того же размера.

    Returns:
        Новая поверхность в градациях серого.
    """
    ...


def invert(surface: Surface, dest_surface: Optional[Surface] = None) -> Surface:
    """Инвертирует цвета поверхности (RGB), сохраняя альфу.

    Args:
        surface: Исходная поверхность.
        dest_surface: Опциональная целевая поверхность того же размера.

    Returns:
        Новая инвертированная поверхность.
    """
    ...


def laplacian(surface: Surface, dest_surface: Optional[Surface] = None) -> Surface:
    """Применяет фильтр Лапласа (обнаружение границ).

    Args:
        surface: Исходная поверхность.
        dest_surface: Опциональная целевая поверхность того же размера.

    Returns:
        Новая поверхность после фильтрации.
    """
    ...


#  Backend smoothscale

def get_smoothscale_backend() -> str:
    """Возвращает имя текущего backend-а smoothscale.

    В pygame это одно из ``"GENERIC"``, ``"MMX"``, ``"SSE"``.
    В этой реализации всегда ``"GENERIC"``.

    Returns:
        Строка-идентификатор backend-а.
    """
    ...


def set_smoothscale_backend(backend: _SmoothscaleBackend) -> None:
    """Устанавливает backend smoothscale.

    В pygame это влияет на выбор векторизованной реализации. Здесь
    backend только валидируется, но фактически всегда используется
    ``GENERIC`` (ручная билинейная интерполяция).

    Args:
        backend: Одно из ``"GENERIC"``, ``"MMX"``, ``"SSE"``.

    Raises:
        ValueError: Если ``backend`` неизвестен.
    """
    ...