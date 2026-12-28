"""Convert TeX Live's FandolSong outlines to TrueType for PDF readers."""
from pathlib import Path
from subprocess import check_output
import sys
from fontTools.ttLib import TTFont
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.cu2quPen import Cu2QuPen

target = Path(sys.argv[1])
source = check_output(["kpsewhich", target.with_suffix(".otf").name], text=True).strip()
font = TTFont(source)
glyphs = font.getGlyphSet()
order = font.getGlyphOrder()
converted = {}
for name in order:
    pen = TTGlyphPen(None)
    glyphs[name].draw(Cu2QuPen(pen, 0.6, reverse_direction=True))
    converted[name] = pen.glyph()
del font["CFF "]
font.sfntVersion = "\x00\x01\x00\x00"
builder = FontBuilder(font=font)
builder.isTTF = True
builder.setupMaxp()
builder.setupGlyf(converted)
font["post"].formatType = 3.0
font.save(target)
