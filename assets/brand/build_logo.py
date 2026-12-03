"""Builds the KayCast logo set as clean, mask-free SVG geometry.

The mark is a "K": a stem on the left, two arms on the right, and a play
button where they meet. The play button is separated from the K by a uniform
gap, computed with real boolean geometry so the SVGs work everywhere
(browsers, Figma, Flutter's flutter_svg) without masks.
"""
import math
import os

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from shapely.geometry import Polygon, box
from shapely.ops import unary_union

OUT = os.path.join(os.path.dirname(__file__), 'out')
os.makedirs(OUT, exist_ok=True)

# ---------------------------------------------------------------- geometry
GAP = 15          # space between the play button and the K
PLAY_ROUND = 13   # corner rounding of the play triangle
SOFT = 3          # tiny rounding on every outer corner


def arc(cx, cy, r, a0, a1, n=12):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)),
             cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n)))
            for i in range(n + 1)]


def soften(shape, r=SOFT):
    return shape.buffer(-r, join_style='round').buffer(r, join_style='round')


def fillet(p0, c, p1, r, n=10):
    """Rounds corner c (between p0 and p1) with radius r, as bezier points."""
    import numpy as np
    c = np.array(c, float)
    u0 = (np.array(p0) - c); u0 /= np.linalg.norm(u0)
    u1 = (np.array(p1) - c); u1 /= np.linalg.norm(u1)
    ang = math.acos(max(-1, min(1, float(u0 @ u1))))
    d = r / math.tan(ang / 2)
    a, b = c + u0 * d, c + u1 * d
    return [tuple((1 - t) ** 2 * a + 2 * (1 - t) * t * c + t ** 2 * b)
            for t in [i / n for i in range(n + 1)]]


# Stem: x 72..176, y 96..416, rounded on the left, chamfered bottom-right.
R = 52
stem = soften(Polygon([*arc(72 + R, 96 + R, R, 180, 270), (176, 96), (176, 364),
                       (124, 416), *arc(72 + R, 416 - R, R, 90, 180)]))

# Arms: 45-degree blades meeting at the play button's tip; the inner top
# corner is rounded, the outer tip stays crisp.
RA = 44
upper = Polygon([(168, 224), *fillet((168, 224), (296, 96), (452, 96), RA),
                 (452, 96), (296, 252)])
lower = Polygon([(x, 512 - y) for x, y in upper.exterior.coords])
upper, lower = soften(upper), soften(lower)

# Play button: rounded triangle pointing right.
tri = Polygon([(170, 204), (170, 308), (266, 256)])
play = tri.buffer(PLAY_ROUND, join_style='round')
cut = tri.buffer(PLAY_ROUND + GAP, join_style='round')

stem = soften(stem.difference(cut))
upper = soften(upper.difference(cut))
lower = soften(lower.difference(cut))

MARK_BOUNDS = unary_union([stem, upper, lower, play]).bounds  # minx, miny, maxx, maxy


def path_d(geom):
    polys = [geom] if geom.geom_type == 'Polygon' else list(geom.geoms)
    parts = []
    for p in polys:
        for ring in [p.exterior, *p.interiors]:
            pts = list(ring.coords)
            parts.append('M' + ' L'.join(f'{x:.2f} {y:.2f}' for x, y in pts[:-1]) + ' Z')
    return ' '.join(parts)


MARK_PATHS = {'stem': path_d(stem), 'upper': path_d(upper),
              'lower': path_d(lower), 'play': path_d(play)}

# ---------------------------------------------------------------- colors
BLUE_A, BLUE_B = '#3DBBFF', '#1463F3'      # arms and "Cast"
PLAY_A, PLAY_B = '#4FD6FF', '#1F7DFF'      # play button
LIGHT_A, LIGHT_B = '#FFFFFF', '#B9C2D3'    # stem / "Kay" on dark backgrounds
NAVY_A, NAVY_B = '#1B2A4A', '#0A1428'      # stem / "Kay" on light backgrounds
TILE_A, TILE_B = '#13254A', '#070E1E'      # app icon background


def defs(prefix, on_light):
    sa, sb = (NAVY_A, NAVY_B) if on_light else (LIGHT_A, LIGHT_B)
    x0, y0, x1, y1 = MARK_BOUNDS
    return f'''<defs>
  <linearGradient id="{prefix}stem" x1="0" y1="{y0}" x2="0" y2="{y1}" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="{sa}"/><stop offset="1" stop-color="{sb}"/>
  </linearGradient>
  <linearGradient id="{prefix}blue" x1="{x1}" y1="{y0}" x2="{x0 + 120}" y2="{y1}" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="{BLUE_A}"/><stop offset="1" stop-color="{BLUE_B}"/>
  </linearGradient>
  <linearGradient id="{prefix}blue2" x1="{x0 + 120}" y1="{y0}" x2="{x1}" y2="{y1}" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="{BLUE_B}"/><stop offset="1" stop-color="{BLUE_A}"/>
  </linearGradient>
  <linearGradient id="{prefix}play" x1="160" y1="200" x2="290" y2="312" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="{PLAY_A}"/><stop offset="1" stop-color="{PLAY_B}"/>
  </linearGradient>
</defs>'''


def mark_group(prefix, transform=''):
    t = f' transform="{transform}"' if transform else ''
    return f'''<g{t}>
  <path fill="url(#{prefix}stem)" d="{MARK_PATHS['stem']}"/>
  <path fill="url(#{prefix}blue)" d="{MARK_PATHS['upper']}"/>
  <path fill="url(#{prefix}blue2)" d="{MARK_PATHS['lower']}"/>
  <path fill="url(#{prefix}play)" d="{MARK_PATHS['play']}"/>
</g>'''


# ---------------------------------------------------------------- wordmark
font_path = os.path.join(os.path.dirname(__file__), '..', 'fonts', 'Montserrat.ttf')
font = instancer.instantiateVariableFont(TTFont(font_path), {'wght': 800})
gset, cmap, hmtx = font.getGlyphSet(), font.getBestCmap(), font['hmtx']
UPM = font['head'].unitsPerEm
TRACK = -0.02  # slightly tighter letter spacing, in em


def kern(a, b):
    try:
        for lookup in font['GPOS'].table.LookupList.Lookup:
            if lookup.LookupType != 2:
                continue
            for st in lookup.SubTable:
                if st.Format == 1 and a in st.Coverage.glyphs:
                    ps = st.PairSet[st.Coverage.glyphs.index(a)]
                    for pvr in ps.PairValueRecord:
                        if pvr.SecondGlyph == b and pvr.Value1:
                            return getattr(pvr.Value1, 'XAdvance', 0) or 0
                elif st.Format == 2 and a in st.Coverage.glyphs:
                    c1 = st.ClassDef1.classDefs.get(a, 0)
                    c2 = st.ClassDef2.classDefs.get(b, 0)
                    v = st.Class1Record[c1].Class2Record[c2].Value1
                    if v:
                        return getattr(v, 'XAdvance', 0) or 0
    except Exception:
        pass
    return 0


def text_path(text, size, x, baseline):
    """Returns (svg path d, advance width) for text at font size `size`."""
    scale = size / UPM
    pen_x = 0.0
    ds = []
    names = [cmap[ord(c)] for c in text]
    for i, name in enumerate(names):
        pen = SVGPathPen(gset)
        tp = TransformPen(pen, (scale, 0, 0, -scale, x + pen_x * scale, baseline))
        gset[name].draw(tp)
        ds.append(pen.getCommands())
        adv = hmtx[name][0] + TRACK * UPM
        if i + 1 < len(names):
            adv += kern(name, names[i + 1])
        pen_x += adv
    return ' '.join(ds), pen_x * scale


def text_width(text, size):
    return text_path(text, size, 0, 0)[1]


def word_defs(prefix, on_light):
    ka, kb = (NAVY_A, NAVY_B) if on_light else (LIGHT_A, '#DCE2EC')
    return f'''<defs>
  <linearGradient id="{prefix}kay" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{ka}"/><stop offset="1" stop-color="{kb}"/>
  </linearGradient>
  <linearGradient id="{prefix}cast" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="{BLUE_A}"/><stop offset="1" stop-color="{BLUE_B}"/>
  </linearGradient>
</defs>'''


def wordmark(prefix, size, x, baseline):
    kay_d, kay_w = text_path('Kay', size, x, baseline)
    cast_d, cast_w = text_path('Cast', size, x + kay_w, baseline)
    svg = (f'<path fill="url(#{prefix}kay)" d="{kay_d}"/>'
           f'<path fill="url(#{prefix}cast)" d="{cast_d}"/>')
    return svg, kay_w + cast_w


# ---------------------------------------------------------------- files
def write(name, w, h, body, title='KayCast'):
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.0f} {h:.0f}" '
           f'width="{w:.0f}" height="{h:.0f}" role="img" aria-label="{title}">\n'
           f'<title>{title}</title>\n{body}\n</svg>\n')
    with open(os.path.join(OUT, name), 'w') as f:
        f.write(svg)


x0, y0, x1, y1 = MARK_BOUNDS
mw, mh = x1 - x0, y1 - y0
PAD = 24

for on_light, suffix in [(False, ''), (True, '-on-light')]:
    p = 'l' if on_light else 'd'

    # 1. Mark only, tight square with padding
    side = max(mw, mh) + 2 * PAD
    tx = (side - mw) / 2 - x0
    ty = (side - mh) / 2 - y0
    write(f'kaycast-mark{suffix}.svg', side, side,
          defs(p, on_light) + mark_group(p, f'translate({tx:.2f} {ty:.2f})'),
          'KayCast mark')

    # 2. Stacked: mark above the wordmark
    size = 150
    ww = text_width('KayCast', size)
    cap = 0.72 * size
    gap = 56
    W = max(mw, ww) + 2 * PAD
    H = PAD + mh + gap + cap * 1.32 + PAD
    mtx = (W - mw) / 2 - x0
    mty = PAD - y0
    base = PAD + mh + gap + cap
    words, _ = wordmark(p, size, (W - ww) / 2, base)
    write(f'kaycast-logo-stacked{suffix}.svg', W, H,
          defs(p, on_light) + word_defs(p, on_light)
          + mark_group(p, f'translate({mtx:.2f} {mty:.2f})') + words, 'KayCast')

    # 3. Horizontal: mark left, wordmark right
    size = 190
    ww = text_width('KayCast', size)
    cap = 0.72 * size
    gap = 44
    H = mh + 2 * PAD
    W = PAD + mw + gap + ww + PAD
    base = H / 2 + cap / 2
    words, _ = wordmark(p, size, PAD + mw + gap, base)
    write(f'kaycast-logo-horizontal{suffix}.svg', W, H,
          defs(p, on_light) + word_defs(p, on_light)
          + mark_group(p, f'translate({PAD - x0:.2f} {PAD - y0:.2f})') + words,
          'KayCast')

    # 4. Wordmark only
    size = 190
    ww = text_width('KayCast', size)
    cap = 0.72 * size
    H = cap * 1.32 + 2 * PAD
    words, _ = wordmark(p, size, PAD, PAD + cap)
    write(f'kaycast-wordmark{suffix}.svg', ww + 2 * PAD, H,
          word_defs(p, on_light) + words, 'KayCast')

# 5. App icon: mark on a dark rounded tile (works on light and dark taskbars)
S = 1024
scale = 0.66 * S / max(mw, mh)
tx = (S - mw * scale) / 2 - x0 * scale
ty = (S - mh * scale) / 2 - y0 * scale
tile = f'''<defs>
  <linearGradient id="tile" x1="0" y1="0" x2="{S}" y2="{S}" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="{TILE_A}"/><stop offset="1" stop-color="{TILE_B}"/>
  </linearGradient>
</defs>
<rect width="{S}" height="{S}" rx="{S * 0.225:.0f}" fill="url(#tile)"/>'''
write('kaycast-app-icon.svg', S, S,
      tile + defs('d', False) + mark_group('d', f'translate({tx:.2f} {ty:.2f}) scale({scale:.4f})'),
      'KayCast app icon')

print('mark bounds', [round(v, 1) for v in MARK_BOUNDS])
print('\n'.join(sorted(os.listdir(OUT))))
