"""Rasterize the code-defined geometric brand mark (requires Pillow).
The canonical editable vector lives in assets/icons/laqeitaha.svg.
Run from repository root: python tool/generate_laqeitaha_icons.py
"""
import json
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
SCALE = 2
canvas = Image.new('RGB', (1024 * SCALE, 1024 * SCALE), '#075E5A')
draw = ImageDraw.Draw(canvas)
def line(points, color, width):
    points = [(int(x*SCALE), int(y*SCALE)) for x, y in points]
    draw.line(points, fill=color, width=width*SCALE, joint='curve')
    radius = width*SCALE/2
    for x, y in points:
        draw.ellipse((x-radius, y-radius, x+radius, y+radius), fill=color)
draw.ellipse(tuple(v*SCALE for v in (235, 204, 715, 684)), outline='#F7E8BB', width=70*SCALE)
line([(650, 620), (815, 790)], '#F7E8BB', 90)
line([(363, 450), (444, 531), (597, 356)], '#F27742', 70)
def save(path, size):
    path.parent.mkdir(parents=True, exist_ok=True)
    canvas.resize((size, size), Image.Resampling.LANCZOS).save(path)
save(ROOT/'assets/icons/laqeitaha.png', 1024)
for folder in ('drawable-nodpi', 'drawable-night-nodpi'):
    save(ROOT/f'android/app/src/main/res/{folder}/laqeitaha_launcher.png', 512)
catalog = ROOT/'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for entry in json.loads((catalog/'Contents.json').read_text())['images']:
    if 'filename' in entry:
        size = round(float(entry['size'].split('x')[0]) * float(entry['scale'].rstrip('x')))
        save(catalog/entry['filename'], size)
launch = ROOT/'ios/Runner/Assets.xcassets/LaunchImage.imageset'
for entry in json.loads((launch/'Contents.json').read_text())['images']:
    save(launch/entry['filename'], int(entry['scale'].rstrip('x')) * 112)
print('Generated Android, iOS and 1024px brand icons.')
