from ...._core.creating.text.line import _TextLine
from ...draw import rect
from ....image.surface import Surface

class TextLine(_TextLine):
    def draw(self, win: Surface):
        win.blit(self.img, (self.left, self.top))