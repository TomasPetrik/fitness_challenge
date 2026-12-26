"""Builds the fonts the golden tests use for Russian and Arabic.

A phone takes the letters that Oswald and Plus Jakarta Sans lack from its
system font. `flutter test` has no system fonts, so the missing letters are
added to a copy of the two app fonts.

  pip install fonttools
  python build_fonts.py <app fonts folder> <NotoSans.ttf> <NotoSansArabic.ttf>

The Noto files are the variable fonts from github.com/google/fonts (OFL).
"""

import pathlib
import sys
import tempfile

from fontTools import merge, subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

WEIGHTS = (400, 600, 700)
CYRILLIC = range(0x0400, 0x0460)
ARABIC = range(0x0600, 0x0700)


def instance(path, weight, folder, unicodes=None):
    font = TTFont(path)
    axes = {axis.axisTag: axis.defaultValue for axis in font["fvar"].axes}
    axes["wght"] = weight
    font = instancer.instantiateVariableFont(font, axes)
    if unicodes is not None:
        options = subset.Options(layout_features=["*"], glyph_names=False)
        cutter = subset.Subsetter(options)
        cutter.populate(unicodes=unicodes)
        cutter.subset(font)
    target = pathlib.Path(folder) / f"{pathlib.Path(path).stem}-{weight}.ttf"
    font.save(target)
    return str(target)


def build(app_font, extra, weight, output):
    with tempfile.TemporaryDirectory() as folder:
        parts = [instance(app_font, weight, folder)]
        parts += [instance(path, weight, folder, codes) for path, codes in extra]
        font = merge.Merger().merge(parts)
        # The app font decides the height of a line, as it does on a phone.
        base = TTFont(parts[0])
        for table, names in (
            ("hhea", ("ascent", "descent", "lineGap")),
            (
                "OS/2",
                (
                    "sTypoAscender",
                    "sTypoDescender",
                    "sTypoLineGap",
                    "usWinAscent",
                    "usWinDescent",
                    "usWeightClass",
                    "fsSelection",
                ),
            ),
        ):
            for name in names:
                setattr(font[table], name, getattr(base[table], name))
        font.save(output)


def main():
    app, noto, arabic = map(pathlib.Path, sys.argv[1:4])
    here = pathlib.Path(__file__).parent
    for weight in WEIGHTS:
        build(app / "Oswald.ttf", [(arabic, ARABIC)], weight, here / f"Oswald-{weight}.ttf")
        build(
            app / "PlusJakartaSans.ttf",
            [(noto, CYRILLIC), (arabic, ARABIC)],
            weight,
            here / f"PlusJakartaSans-{weight}.ttf",
        )


if __name__ == "__main__":
    main()
