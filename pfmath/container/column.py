from .core import MultiChildNode
from .constants import AUTO, ALIGN_START, ALIGN_CENTER, ALIGN_END, ALIGN_STRETCH, FLEX


class Column(MultiChildNode):
    def __init__(self, page, children, size_w=AUTO, size_h=AUTO,
             spacing=0, align_h=ALIGN_CENTER, padding=0):
        """
        Дети сверху вниз.

            spacing  - расстояние между детьми
            align_h  - выравнивание по ширине:
                ALIGN_START | ALIGN_CENTER | ALIGN_END | ALIGN_STRETCH

        Дети с size_h=FLEX делят между собой оставшуюся высоту поровну
        (после вычета не-flex детей и spacing). FLEX на size_w игнорируется —
        для растяжения по ширине используйте align_h=ALIGN_STRETCH.
        """
        super().__init__(page, children, size_w, size_h, padding)
        self.spacing = spacing
        self.align_h = align_h

    def measure(self, avail_w, avail_h):
        # FLEX на собственной оси не имеет смысла на этом уровне — трактуем как AUTO
        w = self.resolve(self.size_w, avail_w) if self.size_w is not FLEX else None
        h = self.resolve(self.size_h, avail_h) if self.size_h is not FLEX else None

        iw = (w - 2 * self.padding) if w is not None else max(0, avail_w - 2 * self.padding)
        ih = (h - 2 * self.padding) if h is not None else max(0, avail_h - 2 * self.padding)

        n = len(self.children)
        spacing_total = self.spacing * max(0, n - 1)

        fixed_h, max_w = 0, 0
        flex_children = []
        for c in self.children:
            if c.size_h is FLEX:
                flex_children.append(c)
            else:
                cw, ch = c.measure(iw, ih)
                fixed_h += ch
                if cw > max_w: max_w = cw

        if flex_children and h is None:
            h = ih + 2 * self.padding

        if flex_children:
            target_ih = (h - 2 * self.padding) if h is not None else ih
            each = max(0, (target_ih - fixed_h - spacing_total) / len(flex_children))
            for c in flex_children:
                cw, ch = c.measure(iw, each)
                fixed_h += ch
                if cw > max_w: max_w = cw

        total_h = fixed_h + spacing_total + 2 * self.padding

        if w is None: w = max_w + 2 * self.padding
        if h is None: h = total_h
        return w, h

    def arrange(self, x, y, w, h):
        super().arrange(x, y, w, h)

        ix, iy = x + self.padding, y + self.padding
        iw, ih = w - 2 * self.padding, h - 2 * self.padding

        n = len(self.children)
        spacing_total = self.spacing * max(0, n - 1)

        sizes = [None] * n
        fixed_h = 0
        flex_idx = []
        for i, c in enumerate(self.children):
            if c.size_h is FLEX:
                flex_idx.append(i)
            else:
                cw, ch = c.measure(iw, ih)
                sizes[i] = (cw, ch)
                fixed_h += ch

        if flex_idx:
            each = max(0, (ih - fixed_h - spacing_total) / len(flex_idx))
            for i in flex_idx:
                cw, _ = self.children[i].measure(iw, each)
                sizes[i] = (cw, each)

        cy = iy
        for c, (cw, ch) in zip(self.children, sizes):
            if   self.align_h & ALIGN_STRETCH:
                cx, cw2 = ix, iw
            elif self.align_h & ALIGN_CENTER:
                cx, cw2 = ix + (iw - cw) / 2, cw
            elif self.align_h & ALIGN_END:
                cx, cw2 = ix + iw - cw, cw
            else:  # ALIGN_START
                cx, cw2 = ix, cw

            c.arrange(cx, cy, cw2, ch)
            cy += ch + self.spacing