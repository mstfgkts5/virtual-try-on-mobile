"""SeeItOn uygulama ikonlarını (askı) üretir: web, Android ve iOS.

Kullanım (proje kökünde):  python tools/make_icons.py
Gerekenler: pip install cairosvg pillow
Çizim lib/core/design/logo.dart içindeki SeeItOnMark ile aynıdır; biri değişirse diğeri de değişmeli.
"""
import io
import os

import cairosvg
from PIL import Image

BG = '#7A2E3A'  # SeeItOnTokens.light.accent
FG = '#F6F3EE'  # SeeItOnTokens.light.paper
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'see_it_on')

HANGER = '''<g fill="none" stroke="{fg}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"
 transform="translate(256,256) scale({s}) translate(-256,-217)">
<path d="M256 186 V170 C256 158 266 152 278 148 C298 142 306 124 300 108 C294 92 274 84 258 90 C246 95 240 104 238 114"/>
<path d="M256 186 L96 318 C84 328 90 348 106 348 H406 C422 348 428 328 416 318 Z"/></g>'''


def svg(rx=0, scale=1.0):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">'
            f'<rect width="512" height="512" rx="{rx}" fill="{BG}"/>{HANGER.format(fg=FG, s=scale)}</svg>')


def png(source, size, opaque=False):
    data = cairosvg.svg2png(bytestring=source.encode(), output_width=size, output_height=size)
    im = Image.open(io.BytesIO(data)).convert('RGBA')
    if opaque:  # iOS ikonlarında saydamlık olmamalı
        bg = Image.new('RGB', im.size, BG)
        bg.paste(im, mask=im.split()[3])
        im = bg
    return im


def main():
    full, rounded, maskable = svg(0), svg(112), svg(0, 0.78)  # maskable: %80 güvenli alan
    out = {
        'web/icons/Icon-192.png': png(rounded, 192),
        'web/icons/Icon-512.png': png(rounded, 512),
        'web/icons/Icon-maskable-192.png': png(maskable, 192),
        'web/icons/Icon-maskable-512.png': png(maskable, 512),
        'web/icons/apple-touch-icon.png': png(full, 180, opaque=True),
        'web/favicon.png': png(rounded, 32),
    }
    for density, size in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        out[f'android/app/src/main/res/mipmap-{density}/ic_launcher.png'] = png(rounded, size)
    ios = {'20x20@1x': 20, '20x20@2x': 40, '20x20@3x': 60, '29x29@1x': 29, '29x29@2x': 58, '29x29@3x': 87,
           '40x40@1x': 40, '40x40@2x': 80, '40x40@3x': 120, '60x60@2x': 120, '60x60@3x': 180,
           '76x76@1x': 76, '76x76@2x': 152, '83.5x83.5@2x': 167, '1024x1024@1x': 1024}
    for name, size in ios.items():
        out[f'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-{name}.png'] = png(full, size, opaque=True)
    for rel, im in out.items():
        path = os.path.join(ROOT, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        im.save(path)
    print(f'{len(out)} ikon yazıldı')


if __name__ == '__main__':
    main()
