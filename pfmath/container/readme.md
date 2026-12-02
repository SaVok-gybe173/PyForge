# Документация по контейнерам (layout)

Ниже — описание модуля раскладки: базовые принципы, все классы, константы и примеры. Модуль реализует **двухфазный layout** в духе Flutter/Yoga: сначала `measure`, потом `arrange`.

---

## 1. Базовые принципы

Раскладка — это **дерево** узлов (`LayoutNode`). Каждый узел умеет две вещи:

|Метод|Что делает|Меняет `rect`?|
|---|---|---|
|`measure(avail_w, avail_h) -> (w, h)`|Спрашивает «сколько места мне нужно» при данном доступном пространстве. **Не двигает детей**, не меняет свою геометрию.|❌|
|`arrange(x, y, w, h)`|Ставит себя по финальному прямоугольнику и **рекурсивно** раскладывает детей. Единственное место, где меняется `rect`.|✅|

Родитель вызывает `measure` всех детей при **одинаковом** `avail` (не урезая его), а затем `arrange` с финальными размерами. Это классическая схема «снизу вверх, потом сверху вниз».

### Разрешение размеров — `resolve(value, available)`

|Значение `value`|Смысл|
|---|---|
|`None` (это же `AUTO`)|Размер определяет родитель / авто-подбор по содержимому|
|`> 1`|Абсолютные пиксели|
|`0 < value <= 1`|Доля от `available`|
|`0`|Не задавайте: `0` попадёт в ветку `>1`? Нет — `0 <= 1`, даст `available*0 = 0`. Хотите «ноль» — используйте `AUTO` + пустые дети.|

> ⚠️ **Нюанс**: нельзя задать «ровно 1 px» через `size_w=1` — это будет 100 % от `available`. Единица — граница: `1` уже фракция, `1.0001` — пиксели.

---

## 2. `LayoutNode` — абстрактный узел

```python

class LayoutNode(PfObject):
    align: tuple[float, float]
    size_w = AUTO
    size_h = AUTO
```

Атрибуты:

- **`align`** — коэффициенты `(fx, fy)` для позиционирования внутри родителя через `place()`. Готовые: `CENTER`, `TOP_LEFT`, `BOTTOM_RIGHT` (см. `constants.py`).
    
- **`size_w` / `size_h`** — «запрос» пользователя (`px / frac / AUTO`).
    

Методы:

- `measure(...)` — переопределяется наследником.
    
- `arrange(x, y, w, h)` — базовая реализация ставит `left/top/width/height`. **Всегда вызывайте `super().arrange(...)`**.
    
- `resolve(value, available)` — статический хелпер (см. выше).
    
- `place(px_, py_, pw, ph, cw, ch) -> (x, y)` — позиционирует ребёнка размера `(cw, ch)` внутри прямоугольника `(px_, py_, pw, ph)` по своему `align`.
    

---

## 3. `MultiChildNode` — общий предок Row/Column

```python

MultiChildNode(page, children, size_w=AUTO, size_h=AUTO, padding=0)
```

- Хранит **копию** списка детей (`list(children)`) — входной список не мутируется.
    
- Реализует `draw` / `update` — просто обходит детей.
    
- Проксирует **все** SDL-события (`keydown`, `mousemotion`, `joyaxismotion`, `fingerdown`, `dropfile` и т.д.) всем детям. Благодаря этому `Row`/`Column` можно класть в `EmbeddedScene` и получать события «из коробки».
    
- Не реализует `measure` / `arrange` — это делают наследники.
    

---

## 4. `Container` — обёртка над одним виджетом

```python

Container(page, widget, size_w=AUTO, size_h=AUTO,
          align=CENTER, resize=NATURAL, padding=0, bgcolor=None)
```

Универсальный «лист» для дерева раскладки. Превращает обычный `PfObject` в layout-узел.

|Параметр|Назначение|
|---|---|
|`widget`|Любой `PfObject` **или** `LayoutNode`. Второе позволяет вкладывать контейнеры.|
|`size_w`, `size_h`|Размеры самого контейнера (px / frac / AUTO). Если `AUTO` — подстраивается под `widget`.|
|`align`|Как разместить `widget` внутри контейнера (учитывая `padding`).|
|`resize`|Что делать с размером `widget` — см. таблицу ниже.|
|`padding`|Внутренние отступы.|
|`bgcolor`|Если задан — заливает `rect` (удобно для отладки и фонов).|

### Флаги `resize`

|Значение|Что происходит|
|---|---|
|`NATURAL`|Виджет сохраняет свой `width_height`.|
|`FILL` / `STRETCH` (алиас)|Растянуть по обеим осям до `(w - 2*padding, h - 2*padding)`.|
|`FILL_W`|Растянуть только по ширине.|
|`FILL_H`|Только по высоте.|
|`tuple(rw, rh)`|Точный размер; каждое значение проходит через `resolve()`, т.е. можно `(0.5, AUTO→NATURAL)`.|

### Поведение `measure` / `arrange`

- **`measure`**: если размер по оси `AUTO` — при `widget is LayoutNode` рекурсивно меряется внутренний узел (с учётом `padding`), иначе берётся `widget.width_height`. Возвращает `(w, h)`.
    
- **`arrange`**: вычисляет `cw, ch` по `resize`, центрирует через `place(...)` и вызывает у `widget`:
    
    - если `LayoutNode` → `widget.arrange(cx, cy, cw, ch)`;
        
    - иначе → присваивает `left_top` и `width_height`.
        

> 💡 `Container` пробрасывает `event(event)` в `widget.event`, поэтому интерактивные виджеты продолжают работать.

---

## 5. `Row` — горизонтальный ряд

```python

Row(page, children, size_w=AUTO, size_h=AUTO,
    spacing=0, align_v=ALIGN_CENTER, padding=0)
```

Дети идут **слева направо**.

|Параметр|Смысл|
|---|---|
|`spacing`|Расстояние между детьми.|
|`align_v`|Выравнивание детей по **высоте**: `ALIGN_START`, `ALIGN_CENTER`, `ALIGN_END`, `ALIGN_STRETCH`.|
|`padding`|Отступы по краям.|

Алгоритм:

1. `measure`: суммирует ширины детей + `spacing*(n-1)` + `2*padding`, берёт максимум по высоте. Если `size_w` задан — возвращает его; иначе — сумму.
    
2. `arrange`: каждый ребёнок ставится в `cx`, затем `cx += cw + spacing`. Высота/вертикальное положение — по `align_v`; при `ALIGN_STRETCH` ребёнок получает **всю** `ih`.
    

> ⚠️ **Дети не делят пространство.** Каждый ребёнок меряется с полным `(iw, ih)`. Если суммарная ширина превышает `iw` — ряд «вылезет». Ограничивайте `size_w` у детей или ставьте `ALIGN_STRETCH` там, где нужен `FILL_W` (через `Container` с `resize=FILL_W`).

---

## 6. `Column` — вертикальный столбец

```python

Column(page, children, size_w=AUTO, size_h=AUTO,
       spacing=0, align_h=ALIGN_CENTER, padding=0)
```

Полный аналог `Row`, только вдоль оси Y.

|Параметр|Смысл|
|---|---|
|`spacing`|Расстояние по вертикали.|
|`align_h`|Выравнивание по **ширине**: `ALIGN_START / CENTER / END / STRETCH`.|

При `ALIGN_STRETCH` ребёнок получает всю `iw` (полезно, чтобы дети растягивались по ширине колонки: кнопки, поля и т.п.).

---

## 7. `EmbeddedScene` — мост из ручной сцены в layout

```python

EmbeddedScene(page, container: LayoutNode,
              left_top: Point|tuple, width_height: Size|tuple)
```

Обёртка `PfObject`, которая позволяет вставить готовое layout-дерево (например, `Column` или `Container`) в сцену с ручной геометрией (`left_top`, `width_height`).

- **Лениво** пересчитывает раскладку по флагу `_dirty` — перед `draw`/`update` вызывает `container.arrange(...)`.
    
- Проксирует **все** SDL-события в `container`.
    
- `invalidate()` — пометить, что нужно пересчитать (после смены размеров/данных).
    

### `EmbeddedSceneAuto`

```python

class EmbeddedSceneAuto(EmbeddedScene):
    def size_update(self, old, new, scale): ...
```

Автоматически расширяет `width_height` на `scale` при событии изменения размера и вызывает `invalidate()`. Удобно для сцен, реагирующих на ресайз окна.

---

## 8. Константы (`constants.py`)

```python

AUTO           = None
CENTER         = (0.5, 0.5)
TOP_LEFT       = (0.0, 0.0)
BOTTOM_RIGHT   = (1.0, 1.0)
NATURAL        = 0
FILL_W         = 1 << 0
FILL_H         = 1 << 1
FILL           = FILL_W | FILL_H
STRETCH        = FILL            # алиас
ALIGN_START    = 1 << 0
ALIGN_CENTER   = 1 << 1
ALIGN_END      = 1 << 2
ALIGN_STRETCH  = 1 << 3
ALIGN_MASK     = ALIGN_START | ALIGN_CENTER | ALIGN_END | ALIGN_STRETCH
```

- `NATURAL / FILL_* / FILL` — для `Container.resize` (можно комбинировать битово).
    
- `ALIGN_*` — для `Row.align_v`, `Column.align_h`.
    
- `CENTER / TOP_LEFT / BOTTOM_RIGHT` — для `LayoutNode.align` (дробные коэффициенты).
    

Проверки в коде идут через `if self.align & ALIGN_STRETCH: ...` — **не забудьте `&`, а не `==`**.

---

## 9. Примеры

### 9.1. Простая форма: метка + кнопка в столбце

```python

from easel import …                                # ваши обёртки
from …layout.column import Column
from …layout.wrapper import Container
from …layout.scene import EmbeddedSceneAuto
from …layout.constants import AUTO, FILL_W, ALIGN_CENTER, CENTER
root = Column(
    page,
    [
        Container(page, label,
                  size_w=200, size_h=AUTO, resize=FILL_W,
                  align=CENTER),
        Container(page, button,
                  size_w=200, size_h=40,   resize=FILL_W,
                  align=CENTER, padding=4),
    ],
    size_w=240, size_h=AUTO,
    spacing=8, align_h=ALIGN_CENTER, padding=12,
)
scene = EmbeddedSceneAuto(page, root, (20, 20), (240, 200))
```

Что тут происходит:

- Колонка шириной 240 px.
    
- Каждая `Container` растянута по ширине (`FILL_W`) и центрирует свой виджет.
    
- `Container` для кнопки фиксирует высоту `40` и прибавит `padding=4` → 48.
    
- Между детьми `spacing=8`, по краям `padding=12`.
    

### 9.2. Кнопочная панель (Row + FILL)

```python

panel = Row(
    page,
    [
        Container(page, ok_btn,  size_w=0.5, size_h=32, resize=FILL, align=CENTER),
        Container(page, cancel_btn, size_w=0.5, size_h=32, resize=FILL, align=CENTER),
    ],
    size_w=400, size_h=48, spacing=8, align_v=ALIGN_CENTER, padding=4,
)
```

`size_w=0.5` — это **доля от доступного**, а не пиксели. В сочетании с `spacing` сумма может не дать ровно `400` — уменьшайте доли или пересчитывайте.

### 9.3. `ALIGN_STRETCH` для равной высоты

```python

row = Row(page, [c1, c2, c3], align_v=ALIGN_STRETCH)
```

Все три ребёнка получат полную `ih` от `row` (независимо от их `measure`). Аналогично `Column(... align_h=ALIGN_STRETCH)` — все дети растянутся по ширине колонки.

### 9.4. Вложенный layout

```python

left  = Column(page, [Container(page, a), Container(page, b)], spacing=4)
right = Column(page, [Container(page, c)], spacing=4)
root  = Row(page, [left, right], spacing=16, align_v=ALIGN_START)
```

`Container` может принимать `LayoutNode` — так `Row` может содержать `Column` и наоборот.

---

## 10. Подводные камни и заметки

1. **`measure` не должен иметь сайд-эффектов.** Он вызывается несколько раз (родителем + в `arrange`), и `Container.arrange` тоже перемеряет `widget`, если тот `LayoutNode`. Держите его чистым и дешёвым.
    
2. **`resolve` возвращает `None` для `AUTO`.** Не забывайте про `if w is None: ...` в своих `measure`.
    
3. **`padding` входит в размер.** `iw = w - 2*padding`, `Container` центрирует внутри этой зоны. Если `w < 2*padding`, `iw` станет отрицательным — поведение не определено. Следите, чтобы `size_w` был больше `2*padding` или оставьте `AUTO`.
    
4. **`Row`/`Column` не урезают детей.** `spacing` и фиксированные размеры могут вывести сумму за пределы контейнера. «Умное» сжатие/распределение пока не реализовано.
    
5. **Битовые флаги.** `ALIGN_*` и `FILL_*` — независимые биты; проверка через `&`, а не `==`.
    
6. **`size_w = 1` — это 100 %, а не 1 px.** Для пикселей используйте `1.5`, `20` и т.п.
    
7. **События** в `MultiChildNode`/`Container`/`EmbeddedScene` пробрасываются автоматически, но **не** ретранслируются «вверх» — координаты событий глобальные, поэтому интерактивные виджеты внутри контейнеров получают их так же, как в ручной сцене.
    
8. **`EmbeddedScene` не пересчитывает layout сам по себе** при каждом кадре — только когда `_dirty`. Если вы меняете данные/размеры — вызывайте `invalidate()`.
    
9. **`EmbeddedSceneAuto.size_update(old, new, scale)`** прибавляет `scale` к `width_height`, а не `new` целиком — это соглашение конкретной обёртки; при нестандартном ресайзе переопределите метод.
    
10. **Округление.** В `place`/`arrange` координаты могут быть дробными (`float`). Если ваш рендерер не любит нецелые координаты — округляйте в `Container.arrange`/`LayoutNode.place` (сейчас этого нет).