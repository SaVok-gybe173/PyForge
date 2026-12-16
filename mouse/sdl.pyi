from ..easel.surface import Surface
from typing import Final, Literal, TypeAlias
from sdl2 import SDL_Cursor as Cursor, SDL_Surface
import ctypes
import sdl2


ENABLE: Final[int] = 1  # Показать курсор.
DISABLE: Final[int] = 0 # Скрыть курсор.
QUERY: Final[int] = -1  # Узнать текущее состояние, не меняя его.


def ShowCursor(toggle: Literal["ENABLE", "DISABLE", "QUERY"]) -> Literal["ENABLE", "DISABLE"] | int:  # int для отрицательных кодов
    """
    Эта функция позволяет показать, скрыть или узнать текущее состояние видимости курсора.

    Args:
        toggle: Принимает одно из значений:
            SDL_ENABLE
            SDL_DISABLE
            SDL_QUERY

    Returns:
        SDL_ENABLE, если курсор видим, SDL_DISABLE, если скрыт, или отрицательный код ошибки. При использовании SDL_QUERY возвращает текущее состояние.
    """


# Для получения этой информации используются функции, 
# которые записывают координаты в переданные указатели ctypes и 
# возвращают битовую маску состояния кнопок.

BUTTON_LMASK: Final[int]    # левая кнопка (обычно 1)
BUTTON_RMASK: Final[int]    # правая кнопка (обычно 4)
BUTTON_MMASK: Final[int]    # средняя кнопка (обычно 2)

def GetMouseState(x_ptr: ctypes.c_int, y_ptr: ctypes.c_int) -> int:
    """
    Возвращает позицию курсора относительно окна, находящегося в фокусе.

    Args:
        x_ptr, y_ptr: Указатели на целочисленные переменные (ctypes.c_int),
        куда будут записаны координаты. 
        Можно передать None, если координаты не нужны.

    Returns:
        Битовая маска состояния кнопок мыши (Uint32)
    """

def GetGlobalMouseState(x_ptr: ctypes.c_int, y_ptr: ctypes.c_int) -> int:
    """
    Аналогична GetMouseState, но возвращает координаты относительно всего рабочего стола, а не окна. 
    Доступна с SDL 2.0.4.
    """

def GetRelativeMouseState(x_ptr: ctypes.c_int, y_ptr: ctypes.c_int) -> int:
    """
    Возвращает относительное смещение курсора с момента последнего вызова этой функции, а также текущую маску кнопок.
    """


# SDL2 позволяет создавать собственные курсоры из системных значков, 
# цветных поверхностей или чёрно-белых битовых масок

SYSTEM_CURSOR_ARROW: Final[int]	    # 0	    Стандартный курсор-стрелка.	Стрелка, указывающая вверх-влево.
SYSTEM_CURSOR_IBEAM: Final[int]	    # 1	    Курсор для выделения текста.	Вертикальная черта (I-образная).
SYSTEM_CURSOR_WAIT: Final[int]	    # 2	    Курсор ожидания.	Песочные часы, часы или вращающийся шар.
SYSTEM_CURSOR_CROSSHAIR: Final[int]	# 3	    Курсор-перекрестие.	Крест.
SYSTEM_CURSOR_WAITARROW: Final[int]	# 4	    Курсор ожидания (альтернативный).	Небольшой курсор ожидания или стрелка с индикатором.
SYSTEM_CURSOR_SIZENWSE: Final[int]	# 5	    Курсор изменения размера по диагонали (северо-запад – юго-восток).	Двойная стрелка, указывающая на северо-запад и юго-восток.
SYSTEM_CURSOR_SIZENESW: Final[int]	# 6	    Курсор изменения размера по диагонали (северо-восток – юго-запад).	Двойная стрелка, указывающая на северо-восток и юго-запад.
SYSTEM_CURSOR_SIZEWE: Final[int]	# 7	    Курсор изменения размера по горизонтали.	Двойная стрелка, указывающая на запад и восток.
SYSTEM_CURSOR_SIZENS: Final[int]	# 8	    Курсор изменения размера по вертикали.	Двойная стрелка, указывающая на север и юг.
SYSTEM_CURSOR_SIZEALL: Final[int]	# 9	    Курсор перемещения.	Четырёхнаправленная стрелка (север, юг, восток, запад).
SYSTEM_CURSOR_NO: Final[int]	    # 10	Курсор запрета.	Перечёркнутый круг или скрещённые кости.
SYSTEM_CURSOR_HAND: Final[int]	    # 11	Курсор-указатель (ссылка).	Рука с вытянутым указательным пальцем.

def CreateSystemCursor(id: int) -> Cursor | None:
    """
    Создаёт курсор на основе одного из стандартных системных курсоров.

    Args:
        id: Константа из перечисления SDL_SystemCursor 
        (например, SDL_SYSTEM_CURSOR_ARROW, SDL_SYSTEM_CURSOR_HAND, SDL_SYSTEM_CURSOR_IBEAM и т.д.).
        
    Returns:
        Указатель на SDL_Cursor или NULL
    """

def CreateColorCursor(surface: Surface | SDL_Surface, hot_x: int, hot_y: int) -> Cursor | None:
    """
    Создаёт цветной курсор из SDL_Surface.

    Args:
        surface: Поверхность (SDL_Surface), содержащая изображение курсора.

        hot_x, hot_y: Координаты пикселя, который будет соответствовать позиции указателя.

    Returns:
        Указатель на SDL_Cursor или NULL
    """

def CreateCursor(
    data: ctypes.POINTER[ctypes.c_uint8],
    mask: ctypes.POINTER[ctypes.c_uint8],
    w: int,
    h: int,
    hot_x: int,
    hot_y: int
) -> Cursor: ...

def SetCursor(cursor: Cursor) -> None:
    "Делает указанный курсор активным."

def GetCursor() -> Cursor: 
    "Возвращает указатель на текущий активный курсор."

def GetDefaultCursor() -> Cursor: 
    "Возвращает стандартный курсор SDL, чтобы можно было вернуться к нему."

def WarpMouseInWindow(window: sdl2.SDL_Window | None, x: int, y: int) -> None: 
    "Перемещает курсор в точку (x, y) внутри указанного окна. Если window равно None, используется окно в фокусе. "

def WarpMouseGlobal(x: int, y: int) -> None: 
    "Перемещает курсор в глобальные координаты экрана. Доступна с SDL 2.0.4."

def FreeCursor(cursor: Cursor) -> None: 
    "Освобождает память, выделенную для курсора."