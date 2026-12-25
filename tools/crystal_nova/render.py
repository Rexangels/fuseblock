"""Render vertical Crystal Nova concept shorts. No network or Godot dependency."""

import argparse, json, os, shutil, subprocess as sp, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def demo(work):
    from PIL import Image, ImageDraw, ImageFont
    import random

    rng = random.Random(7)
    tile = Image.new("RGB", (640, 640), "#6b3000")
    draw = ImageDraw.Draw(tile)
    for _ in range(180):
        x, y = rng.randrange(640), rng.randrange(640)
        draw.polygon(
            [(x, y), (x + rng.randrange(-180, 180), y + 60), (x + 70, y - 60)],
            (rng.randrange(70, 256), rng.randrange(25, 180), 20),
        )
    (work / "tex").write_bytes(tile.tobytes())
    logo = Image.new("L", (1080, 1920))
    d = ImageDraw.Draw(logo)
    for title, y, size in [
        ("FuseBlock", 1035, 156),
        ("V E L T R O   G A M E S", 1275, 36),
    ]:
        d.text(
            (540, y), title, 255, font=ImageFont.load_default(size=size), anchor="mm"
        )
    (work / "mask").write_bytes(logo.tobytes())


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "--demo", action="store_true", help="Silent placeholder assets (Pillow >= 10.1)"
    )
    p.add_argument("--assets", type=Path, default=ROOT / "local")
    p.add_argument("--audio", type=Path)
    p.add_argument("--frame", type=int, choices=None, help="Single preview frame 0–389")
    p.add_argument("--seed", type=int, default=45)
    p.add_argument("--hook", choices=["macro", "board"], default="macro")
    p.add_argument("--out", type=Path)
    a = p.parse_args()
    preview = a.frame is not None
    if preview and not 0 <= a.frame < 390:
        p.error("frame must be 0–389")
    if not 0 <= a.seed <= 2147483647:
        p.error("seed must be 0–2147483647")
    name = ("demo-" if a.demo else "") + a.hook + "-" + str(a.seed)
    target = (
        a.out or ROOT / "out" / (name + (f"-{a.frame}.png" if preview else ".mp4"))
    ).resolve()
    if target.suffix.lower() != (".png" if preview else ".mp4"):
        p.error("Use .png for a frame and .mp4 for a movie")
    if target.exists():
        p.error(f"{target} exists. Choose a new --out path.")
    compiler = os.getenv("CXX") or shutil.which("g++") or shutil.which("clang++")
    if not compiler or not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
        p.error("Install a C++17 compiler, ffmpeg and ffprobe. See README.md.")
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=target.parent) as folder:
        work = Path(folder)
        if a.demo:
            demo(work)
        else:
            for file, size in [("tex", 640 * 640 * 3), ("mask", 1080 * 1920)]:
                src = a.assets / file
                if file == "mask" and src.is_file() and src.stat().st_size == 720 * 1280:
                    from PIL import Image
                    old = Image.frombytes("L", (720, 1280), src.read_bytes())
                    (work / file).write_bytes(old.resize((1080, 1920)).tobytes())
                    continue
                if not src.is_file() or src.stat().st_size != size:
                    p.error(
                        f"Expected {size} bytes in {src}. Extract the asset pack or use --demo."
                    )
                shutil.copyfile(src, work / file)
        audio = a.audio or (None if a.demo else a.assets / "awaken.wav")
        cmd = [
            "ffmpeg",
            "-v",
            "error",
            "-f",
            "rawvideo",
            "-pix_fmt",
            "rgb24",
            "-s",
            "1080x1920",
            "-r",
            "30",
            "-i",
            "pipe:0",
        ]
        if not preview and audio:
            if not audio.is_file():
                p.error(f"Missing audio {audio}")
            cmd += [
                "-i",
                str(audio.resolve()),
                "-map",
                "0:v",
                "-map",
                "1:a:0",
                "-af",
                "apad,atrim=duration=13,afade=t=in:d=0.008,afade=t=out:st=12.94:d=0.06",
                "-c:a",
                "aac",
                "-b:a",
                "224k",
            ]
        cmd += (
            ["-frames:v", "1", "-update", "1"]
            if preview
            else [
                "-c:v",
                "libx264",
                "-preset",
                "veryfast",
                "-crf",
                "14",
                "-pix_fmt",
                "yuv420p",
                "-movflags",
                "+faststart",
            ]
        )
        tmp = work / target.name
        exe = work / ("film.exe" if os.name == "nt" else "film")
        sp.run(
            [
                compiler,
                "-std=c++17",
                "-O3",
                "-ffast-math",
                "-march=native",
                str(ROOT / "film.cpp"),
                "-o",
                str(exe),
            ],
            check=True,
        )
        first = a.frame if preview else 0
        with sp.Popen(
            [
                str(exe),
                str(first),
                str(first + 1 if preview else 390),
                str(a.seed),
                str(int(a.hook == "board")),
            ],
            cwd=work,
            stdout=sp.PIPE,
        ) as render:
            try:
                sp.run(cmd + [str(tmp)], stdin=render.stdout, check=True)
            finally:
                render.stdout.close()
        if render.returncode:
            raise SystemExit("Renderer failed")
        streams = json.loads(
            sp.check_output(
                ["ffprobe", "-v", "error", "-show_streams", "-of", "json", str(tmp)]
            )
        )["streams"]
        v = streams[0]
        if (v["width"], v["height"]) != (1080, 1920):
            raise SystemExit("Unexpected frame size")
        if not preview:
            if v["nb_frames"] != "390" or abs(float(v["duration"]) - 13) > 0.01:
                raise SystemExit("Incomplete video")
            if audio and not any(
                s["codec_name"] == "aac" and abs(float(s["duration"]) - 13) < 0.05
                for s in streams
            ):
                raise SystemExit("Incomplete audio")
        tmp.rename(target)
    print(target)


if __name__ == "__main__":
    main()
