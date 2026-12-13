"""Resizes assets/icon/icon.png into the Android launcher icons and the web icons."""
from PIL import Image, ImageDraw

src = Image.open('assets/icon/icon.png').convert('RGBA')


def rounded(img, radius_ratio):
    mask = Image.new('L', img.size, 0)
    r = int(img.size[0] * radius_ratio)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, img.size[0] - 1, img.size[1] - 1], r, fill=255)
    out = img.copy()
    out.putalpha(mask)
    return out


for folder, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    rounded(src.resize((px, px), Image.LANCZOS), 0.22).save(
        f'android/app/src/main/res/mipmap-{folder}/ic_launcher.png')

for name, px, r in [('Icon-192', 192, 0.22), ('Icon-512', 512, 0.22),
                    ('Icon-maskable-192', 192, 0), ('Icon-maskable-512', 512, 0)]:
    img = src.resize((px, px), Image.LANCZOS)
    (rounded(img, r) if r else img).save(f'web/icons/{name}.png')
rounded(src.resize((32, 32), Image.LANCZOS), 0.2).save('web/favicon.png')
print('icons written')
