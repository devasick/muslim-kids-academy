"""Compose store/launcher icons and the feature graphic from the boy illustration.
Run after rendering backgrounds with test/screenshots/brand_assets_test.dart."""
import glob
from PIL import Image

src = Image.open('docs/brand/boy_source.png').convert('RGBA')
boy = src.crop((237, 14, 925, 1231))  # opaque bounds of the sticker

# Icon: head and Quran, body runs off the bottom edge.
icon = Image.open('docs/brand/icon_bg_1024.png').convert('RGBA')
upper = boy.crop((0, 0, boy.width, 900))
h = 880
w = round(upper.width * h / upper.height)
upper = upper.resize((w, h), Image.LANCZOS)
icon.alpha_composite(upper, ((1024 - w) // 2, 1024 - h))
icon = icon.convert('RGB')
icon.save('docs/brand/icon_1024.png')
icon.resize((512, 512), Image.LANCZOS).save('docs/brand/play_icon_512.png')
for d, s in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    icon.resize((s, s), Image.LANCZOS).save(f'android/app/src/main/res/mipmap-{d}/ic_launcher.png')
for f in glob.glob('ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png'):
    icon.resize(Image.open(f).size, Image.LANCZOS).save(f)

# Feature graphic: full boy on the right.
fg = Image.open('docs/brand/feature_bg.png').convert('RGBA')
h = 470
w = round(boy.width * h / boy.height)
fg.alpha_composite(boy.resize((w, h), Image.LANCZOS), (1024 - w - 70, 15))
fg.convert('RGB').save('docs/brand/feature_graphic.png')
print('done')
