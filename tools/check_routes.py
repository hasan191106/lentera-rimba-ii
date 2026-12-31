"""Check that every point of interest has a walkable path from Kemuning."""
import json
import re
from pathlib import Path
from PIL import Image, ImageDraw

game = Path(__file__).resolve().parents[1] / 'game'
world = json.loads((game / 'atlas/bumi.json').read_text(encoding='utf8'))
# Five pixel sampling, with all obstacles rounded outward.
grid = Image.new('L', (720, 480))
draw = ImageDraw.Draw(grid)
draw.rectangle((8, 8, 711, 471), fill=1)
goals = []
for tile, area in enumerate(world):
    x, y = (tile % 3)*1200, (tile // 3)*800
    for u, v, w, h in area['blocks']:
        draw.rectangle(((x+u-3)//5, (y+v-3)//5, (x+u+w+3)//5, (y+v+h+3)//5), fill=0)
    a, b = area['hearth']
    points = [area['hearth'], [a,b+29], area['elite'], *area['flowers'], *area['chests'], *area['mobs']]
    if area['id'] < 8:
        points.extend(area['markers'])
    for u,v in points:
        goals.append((x+u, y+v))
base = (game / 'dunia.gd').read_text(encoding='utf8')
for line in base.splitlines():
    if line.startswith(('const PLACES=', 'const HOME_')):
        goals.extend((int(x),int(y)) for x,y in re.findall(r'Vector2\((\d+),(\d+)\)',line))
ImageDraw.floodfill(grid, (323//5,276//5), 2)
unreachable = [(x,y) for x,y in goals if grid.getpixel((round(x/5),round(y/5))) != 2]
assert not unreachable, unreachable
print('Reachable landmarks, NPCs, pickups, posts, spawns and quest targets:', len(goals))
