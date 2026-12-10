"""
Здесь объявлены только публичные Python-видимые имена (cpdef/def).
Внутренние `cdef`-функции (`_quad_bezier`, `_contour_to_polygon`,
`_split_contours`, `_to_pixels`, `_point_in_polygons`, `_rasterize`,
`_render_glyph_uncached`, `_trim_cache`, `_get_advance`, `_finalize`,
`_measure_chars`, `_hard_break`, `_wrap_text`, `_is_emoji_cp`,
`_is_emoji_modifier`) и модульные переменные кеша из Python недоступны,
поэтому их в стабе нет.
"""

from __future__ import annotations

from ...easel.surface import Surface
from .font import Font

# (r, g, b) или (r, g, b, a)
type _Color = tuple[int, int, int] | tuple[int, int, int, int]

# Управление кешем

def clear_glyph_cache() -> None:
    """Полностью очистить кеш отрендеренных глифов."""

def set_glyph_cache_limit(limit: int) -> None:
    """Установить максимальное число кешируемых глифов (минимум 1)."""


# Рендер

def render_glyph(
    font: Font,
    glyph_id: int,
    size_px: int,
    color: _Color,
    ss: int = 4,
) -> tuple[()] | tuple[Surface, float, float]:
    """Отрендерить один глиф с кешированием.

    Параметры:
        font:      источник глифа.
        glyph_id:  индекс глифа в `font._glyf.glyphs`.
        size_px:   желаемый размер em в пикселях.
        color:     (r, g, b) или (r, g, b, a).
        ss:        коэффициент суперсэмплинга (>= 1).

    Возвращает:
        `()` — если глиф пустой (нет контуров или .notdef с пустым контуром).
        `(Surface, offset_x, offset_y)` — иначе; offset в пикселях
        относительно базовой точки пера.
    """

def render_text(
    font: Font,
    text: str,
    size_px: int,
    color: _Color,
    ss: int = 4,
    tracking: int = 0,
) -> tuple[Surface | None, int]:
    """Отрендерить строку в единую Surface.

    Параметры:
        tracking: дополнительный межсимвольный интервал в пикселях
                  (добавляется между символами, но не после последнего).

    Возвращает:
        `(Surface, baseline_y)` — baseline в координатах Surface
        (расстояние от верхнего края Surface до базовой линии).
        `(None, 0)` — если ни один глиф не отрисован (пустая строка,
        только пробелы или полностью отсутствующие в шрифте символы).
    """

def render_text_mono(
    font: Font,
    text: str,
    size_px: int,
    color: _Color,
    cell_width: int = 0,
    ss: int = 4,
    tracking: int = 0,
) -> tuple[Surface | None, int]:
    """Моноширинный рендер: каждый символ занимает `cell_width` пикселей.

    Параметры:
        cell_width: ширина ячейки в пикселях. Если `0` — берётся
                    максимальный advance среди символов строки.

    Глифы центрируются внутри ячейки (без деформации контура).

    Возвращает:
        `(Surface, baseline_y)` или `(None, 0)`.
    """
    ...

def render_text_wrapped(
    font: Font,
    text: str,
    size_px: int,
    color: _Color,
    max_width: int,
    ss: int = 4,
    tracking: int = 0,
    line_height: int = 0,
) -> tuple[Surface | None, int, list[str]]:
    """Многострочный рендер с переносом по словам.

    Параметры:
        max_width:   максимальная ширина строки в пикселях.
                     Слишком длинные слова режутся по символам.
        line_height: межстрочный интервал. Если `0` — вычисляется из
                     `hhea.ascender - hhea.descender`, масштабированных
                     под `size_px`.

    Возвращает:
        `(Surface, baseline_y_первой_строки, lines)` — где `lines` —
        список строк после переноса (может быть из одного элемента).
        `(None, 0, lines)` — если ничего не отрисовано.
    """
    ...

def render_text_emoji(
    font: Font,
    emoji_font: Font | None,
    text: str,
    size_px: int,
    color: _Color,
    ss: int = 4,
    tracking: int = 0,
) -> tuple[Surface | None, int]:
    """Рендер строки с fallback на emoji-шрифт.

    Логика выбора шрифта для каждого кодпоинта:
        1. Эмодзи-кодпоинты сначала ищутся в `emoji_font`.
        2. Остальные — сначала в `font`, при `gid == 0` — в `emoji_font`.
        3. Модификаторы (skin tone, ZWJ, variation selectors, keycap)
           пропускаются.

    Ограничения:
        * Цветные таблицы (`COLR`/`CPAL`, `CBDT`/`CBLC`, `sbix`) не
          реализованы — работает только монохромный `glyf`.
          Используйте `NotoEmoji-Regular.ttf`, а не `NotoColorEmoji.ttf`.
        * ZWJ-последовательности (семьи, флаги, профессии) не склеиваются,
          т.к. `GSUB` не реализован — каждый кодпоинт рендерится отдельно.

    Возвращает:
        `(Surface, baseline_y)` или `(None, 0)`.
    """


# Измерение (для layout до рендера)

def measure_text(
    font: Font,
    text: str,
    size_px: int,
    tracking: int = 0,
) -> tuple[int, int, int]:
    """Измерить строку без рендера.

    Возвращает:
        `(advance_width, line_height, ascent)` — все в пикселях.
        `advance_width` считается как `sum(ceil(advance * scale))`
        (тот же `ceil`, что и в `render_text`).
    """
    ...

def measure_text_mono(
    font: Font,
    text: str,
    size_px: int,
    cell_width: int = 0,
    tracking: int = 0,
) -> tuple[int, int, int]:
    """Измерить строку для моноширинного рендера.

    Параметры:
        cell_width: ширина ячейки. Если `0` — берётся максимальный
                    advance среди символов строки.

    Возвращает:
        `(cell_width * len(text) + tracking * (len - 1),
          line_height, ascent)`.
        Для пустой строки ширина = 0.
    """

__all__ = [
    "clear_glyph_cache",
    "set_glyph_cache_limit",
    "render_glyph",
    "render_text",
    "render_text_mono",
    "render_text_wrapped",
    "render_text_emoji",
    "measure_text",
    "measure_text_mono",
]