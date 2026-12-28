from ..._core.creating.input.input import _InputLine
from ..draw import rect
from ...image.surface import Surface

class InputLine(_InputLine):
    def draw(self, win: Surface):
        if not self.img is None:
            win.blit(self.img, (self.left, self.top))