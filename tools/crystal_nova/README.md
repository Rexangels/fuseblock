# Crystal Nova • The Awakening

A local cinematic trailer generator for FuseBlock. The synthetic board illustrates the brand. Use captured Godot footage for gameplay claims. No game installation, GPU, API keys, or publishing account required.

## First render

Work from the repository root. Install Python 3.10+, a C++17 compiler (g++ or clang++), and FFmpeg with ffprobe and libx264. On Windows, use WSL2 Ubuntu for the tested Linux workflow. In an Ubuntu shell run

```bash
sudo apt update
sudo apt install -y python3 python3-venv g++ ffmpeg unzip
python3 -m venv ~/.venvs/crystal-nova
source ~/.venvs/crystal-nova/bin/activate
python -m pip install 'Pillow>=10.1'
cd tools/crystal_nova
python render.py --demo --frame 90
python render.py --demo
```

Open `out/demo-macro-45.mp4`. Demo mode generates a silent cut with placeholder facets and lettering. On macOS use Xcode command line tools, Homebrew FFmpeg and Python. On native Windows put MinGW-w64 g++, Python and FFmpeg on PATH. Only the demo and artwork conversion need Pillow.

## Rebuild the campaign cut

Keep the asset ZIP in private storage outside Git. From this directory, extract its three files directly into `local/`. For example

```bash
unzip -n ~/Downloads/Crystal-Nova-Private.zip -d local
python render.py --frame 225
python render.py
python render.py --hook board
```

For WSL, Downloads is usually under `/mnt/c/Users/YOUR_NAME/Downloads`. The default cut uses the original texture, wordmark and 13-second soundtrack. The two exports are `out/macro-45.mp4` and `out/board-45.mp4`. Board opens directly on the puzzle and rejoins the default cut at 3 seconds. Keep copy, audience and sound consistent when comparing hooks. The board cut ends on the crystal, so the macro cut loops more smoothly.

- Use `--frame 0`, 90, 180, 225, 330 or 389 to inspect individual frames. Preview and movie paths must be new. Use `--out out/revision-2.mp4` for another take.
- Use `--seed 71` to vary debris and stars. The exact particle pattern can vary across standard libraries. For repeatability record the seed, Git commit, compiler, FFmpeg version and private asset version.
- Use `--audio /path/to/licensed.wav` for your own mix. Audio is padded or trimmed to 13 seconds with short fades. Match the impact timing below. No online generation takes place.
- Use `--assets /path/to/private/folder` to keep inputs entirely outside the checkout. The folder holds tex, mask and awaken.wav. An audio override replaces the WAV requirement.

## Shot and sound map

| Time | Visual and audio cue |
| --- | --- |
| 0–2 s | Amber macro and low pulse |
| 2–6 s | Board reveal, descending T and rising tension |
| 6–7 s | Snap, neon wave and brief quiet |
| 7–10 s | Bass hit, radial destruction and floating shards |
| 10–12 s | Particle convergence and logo chord |
| 12–13 s | Return to amber close-up |

For a new score, ask Sound for an original 13-second instrumental cinematic game teaser with glass percussion, orchestral tension, electronic bass, no speech and the timed cues above. Save the WAV privately and review the snap and silence against the cut.

## Change the look

The Blender scene supplies a crystal face. The CPU renderer animates the scene, lights, camera, debris and logo. Edit the palette near the top of film.cpp and camera, wave timing and particles in main. Keep the 390-frame timeline unless you update render.py validation and the audio mix too.

To rebuild the material, run Blender 4.3 from a fresh private working folder. The script clears the startup scene and writes Crystal.blend and jewel.png in the current directory. Never run it inside an unsaved interactive session.

```bash
mkdir -p local/art
(cd local/art && blender -b --factory-startup --python-exit-code 1 -P ../../jewel.py)
python prepare.py --texture local/art/jewel.png --logo /path/to/wordmark.png --dest local/v2
python render.py --assets local/v2 --audio local/awaken.wav --out out/v2.mp4
```

Use a square texture and an opaque 720×1280 black canvas with white lettering around y=690 and the studio line at y=850. The converter writes headerless RGB24 (640²) and gray8 (720×1280). To change only one asset, copy the other from local into the new folder. Conversion refuses to overwrite files.

## Review and handoff

The wrapper compiles in a temporary directory, pipes frames straight to FFmpeg and checks the finished streams before moving the file into place. Expect a vertical 720×1280 H.264 MP4 at 30 fps with 390 frames and AAC when supplied. Watch once muted on a phone, check safe areas and the loop, then review with headphones. Store approved cuts and campaign notes in the private Marketing folder per HANDOFF.md. Nothing is scheduled automatically.

GitHub Actions runs a silent board render and decode check on pipeline pushes. It uploads no media. Keep private files under ignored local/ and out/ or outside Git. The .gdignore marker keeps these tools out of Godot imports.
