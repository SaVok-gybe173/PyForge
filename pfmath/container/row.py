from .core import MultiChildNode
from .constants import AUTO, ALIGN_START, ALIGN_CENTER, ALIGN_END, ALIGN_STRETCH, FLEX
from .wrapper import Container

class Row(MultiChildNode):
    def __init__(self, page, children: list[Container], size_w=AUTO, size_h=AUTO,
             spacing=0, align_v=ALIGN_CENTER, padding=0):
        """
        Дети слева направо.

            spacing  - расстояние между детьми
            align_v  - выравнивание по высоте:
                ALIGN_START | ALIGN_CENTER | ALIGN_END | ALIGN_STRETCH

        Дети с size_w=FLEX делят между собой оставшуюся ширину поровну.
        FLEX на size_h игнорируется — для растяжения по высоте используйте
        align_v=ALIGN_STRETCH.
        """
        super().__init__(page, children, size_w, size_h, padding)
        self.spacing = spacing
        self.align_v = align_v

    def measure(self, avail_w, avail_h):
        w = self.resolve(self.size_w, avail_w) if self.size_w is not FLEX else None
        h = self.resolve(self.size_h, avail_h) if self.size_h is not FLEX else None

        iw = (w - 2 * self.padding) if w is not None else max(0, avail_w - 2 * self.padding)
        ih = (h - 2 * self.padding) if h is not None else max(0, avail_h - 2 * self.padding)

        n = len(self.children)
        spacing_total = self.spacing * max(0, n - 1)

        fixed_w, max_h = 0, 0
        flex_children = []
        for c in self.children:
            if c.size_w is FLEX:
                flex_children.append(c)
            else:
                cw, ch = c.measure(iw, ih)
                fixed_w += cw
                if ch > max_h: max_h = ch

        if flex_children and w is None:
            w = iw + 2 * self.padding

        if flex_children:
            target_iw = (w - 2 * self.padding) if w is not None else iw
            each = max(0, (target_iw - fixed_w - spacing_total) / len(flex_children))
            for c in flex_children:
                cw, ch = c.measure(each, ih)
                fixed_w += cw
                if ch > max_h: max_h = ch

        total_w = fixed_w + spacing_total + 2 * self.padding

        if w is None: w = total_w
        if h is None: h = max_h + 2 * self.padding
        return w, h

    def arrange(self, x, y, w, h):
        super().arrange(x, y, w, h)

        ix, iy = x + self.padding, y + self.padding
        iw, ih = w - 2 * self.padding, h - 2 * self.padding

        n = len(self.children)
        spacing_total = self.spacing * max(0, n - 1)

        sizes = [None] * n
        fixed_w = 0
        flex_idx = []
        for i, c in enumerate(self.children):
            if c.size_w is FLEX:
                flex_idx.append(i)
            else:
                cw, ch = c.measure(iw, ih)
                sizes[i] = (cw, ch)
                fixed_w += cw

        if flex_idx:
            each = max(0, (iw - fixed_w - spacing_total) / len(flex_idx))
            for i in flex_idx:
                _, ch = self.children[i].measure(each, ih)
                sizes[i] = (each, ch)

        cx = ix
        for c, (cw, ch) in zip(self.children, sizes):
            if   self.align_v & ALIGN_STRETCH:
                cy, ch2 = iy, ih
            elif self.align_v & ALIGN_CENTER:
                cy, ch2 = iy + (ih - ch) / 2, ch
            elif self.align_v & ALIGN_END:
                cy, ch2 = iy + ih - ch, ch
            else:  # ALIGN_START
                cy, ch2 = iy, ch

            c.arrange(cx, cy, cw, ch2)
            cx += cw + self.spacing