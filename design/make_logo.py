from pathlib import Path

from PIL import Image, ImageDraw

GREEN, WHITE, MINT = "#14665a", "#ffffff", "#7fdcc9"

# 108 x 108 grid (Android adaptive icon); everything stays inside the 66-unit safe circle.
STROKES = [
    ([(56, 59), (71, 76)], WHITE),
    ([(38, 32), (38, 76)], WHITE),
    ([(38, 52), (49, 63), (72, 34)], MINT),
]
WIDTH = 8.5


def draw_mark(size, strokes, background=None, zoom=1.0):
    scale = size * 4 / 108
    image = Image.new("RGBA", (size * 4, size * 4), (0, 0, 0, 0))
    pen = ImageDraw.Draw(image)
    if background:
        pen.rounded_rectangle([0, 0, size * 4 - 1, size * 4 - 1], radius=size * 4 * 0.23, fill=background)
    place = lambda p: tuple(((v - 54) * zoom + 54) * scale for v in p)
    radius = WIDTH * zoom * scale / 2
    for points, colour in strokes:
        dots = [place(p) for p in points]
        pen.line(dots, fill=colour, width=round(radius * 2))
        for x, y in dots:
            pen.ellipse([x - radius, y - radius, x + radius, y + radius], fill=colour)
    return image.resize((size, size), Image.LANCZOS)


def vector_xml(single_colour=None, size=108, zoom=1.0):
    place = lambda v: round((v - 54) * zoom + size / 2, 2)
    paths = "\n".join(
        f'''    <path
        android:pathData="M{" L".join(f"{place(x)},{place(y)}" for x, y in points)}"
        android:strokeColor="{single_colour or colour}"
        android:strokeWidth="{round(WIDTH * zoom, 2)}"
        android:strokeLineCap="round"
        android:strokeLineJoin="round" />'''
        for points, colour in STROKES
    )
    return f'''<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{size}dp"
    android:height="{size}dp"
    android:viewportWidth="{size}"
    android:viewportHeight="{size}">
{paths}
</vector>
'''


ADAPTIVE = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/launcher_background" />
    <foreground android:drawable="@drawable/launcher_foreground" />
    <monochrome android:drawable="@drawable/launcher_monochrome" />
</adaptive-icon>
'''

COLOURS = f'''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="launcher_background">{GREEN}</color>
</resources>
'''


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    here = Path(__file__).parent
    app = here.parent / "app"
    res = app / "android/app/src/main/res"
    draw_mark(1024, STROKES, GREEN, 1.3).save(here / "logo.png")
    (app / "assets").mkdir(exist_ok=True)
    draw_mark(192, STROKES, GREEN, 1.3).save(app / "assets/logo.png")
    for density, size in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        draw_mark(size, STROKES, GREEN, 1.3).save(res / f"mipmap-{density}/ic_launcher.png")
    write(res / "drawable/launcher_foreground.xml", vector_xml())
    write(res / "drawable/launcher_monochrome.xml", vector_xml("#ffffff"))
    write(res / "drawable/ic_notification.xml", vector_xml("#ffffff", size=24, zoom=0.4))
    write(res / "mipmap-anydpi-v26/ic_launcher.xml", ADAPTIVE)
    write(res / "values/colors.xml", COLOURS)
