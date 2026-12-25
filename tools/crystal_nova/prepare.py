"""Convert local artwork to renderer inputs without changing the originals."""
import argparse
from pathlib import Path
from PIL import Image, ImageFilter

p = argparse.ArgumentParser(description=__doc__)
p.add_argument("--texture", type=Path, help="Square crystal face render")
p.add_argument("--logo", type=Path, help="1080x1920 white-on-black wordmark")
p.add_argument("--dest", type=Path, required=True)
args = p.parse_args()
if not (args.texture or args.logo):
    p.error("Choose --texture or --logo")
args.dest.mkdir(parents=True, exist_ok=True)
for source, name in [(args.texture, "tex"), (args.logo, "mask")]:
    if not source:
        continue
    with Image.open(source) as im:
        if name == "tex":
            if im.width != im.height:
                p.error("Use a square texture")
            result = im.convert("RGB").resize((640, 640)).filter(ImageFilter.GaussianBlur(1.35))
        else:
            if im.size != (1080, 1920):
                p.error("Logo canvas must be 1080x1920")
            result = im.convert("L")
        with (args.dest / name).open("xb") as f:
            f.write(result.tobytes())
