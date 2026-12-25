# Crystal Nova production workflow

## December 25 review pack

Use `campaign.py` to produce the three 13-second trailers and one 8-second Studio Notes post. All four use a 1080×1920 timeline at 30 fps. Film.cpp projects and shades the synthetic board at full resolution. The gameplay insert is a 540×960 Godot capture scaled with Lanczos. Preserve its HUD and aspect ratio. Replace it with a native vertical capture at the same timing when available.

The pack uses the game's Fredoka Bold, a seeded amber facet texture and the supplied Top Score Streak MP3. No private Blender pack, paid voice, network or account is required to render. Keep recordings, music masters and exports private. Confirm promotional rights before scheduling.

### Build from the repository root

Use Python 3.10+, Pillow 10.1+, FFmpeg with libx264 and AAC, and a C++17 compiler. On Windows launch an x64 Native Tools command prompt (tested with Visual Studio 2019 Build Tools) and run PowerShell from it. On Linux use g++ or clang++. Windows can discover a local imageio-ffmpeg binary as follows.

```powershell
python -m pip install "Pillow>=10.1" imageio-ffmpeg
$env:NOVA_FFMPEG = python -c "import imageio_ffmpeg; print(imageio_ffmpeg.get_ffmpeg_exe())"
$batch = "Marketing/00 Pre-Launch/Weeks 01-02/Crystal Nova 2026-12-25"
python tools/crystal_nova/campaign.py --folder $batch --seed 45
```

For a fresh checkout restore the private files or specify their paths. On Linux with ffmpeg on PATH run

```bash
python tools/crystal_nova/campaign.py --track ~/Downloads/Top_Score_Streak.mp3 --footage "Marketing/02 Footage/fever.mp4" --folder "Marketing/00 Pre-Launch/Weeks 01-02/Review-01"
```

The default track is ~/Downloads/Top_Score_Streak.mp3. The default recording is Marketing/02 Footage/fever.mp4, 30 fps, at least 165 frames. The music drop is at 48.08 s in this master. Retime it for different music. The original soundtrack is trimmed and faded with a 5 dB gain reduction. No voiceover is baked in.

### Revisions

The first pass compiles the renderer, creates artwork and renders two 90-frame openings plus two shared 150-frame sequences in the ignored out directory. The review masters use H.264 CRF 13. Use a fresh output directory for each revision. The editor refuses to overwrite exports. For another seed the intermediate cache lives in out/SEED.

```powershell
python tools/crystal_nova/campaign.py --reuse --only Impact --folder "$batch/revision-02"
```

Use Macro, Board, Impact or Studio-Notes-Fever with --only. This option selects final encodes. The first build still generates shared shots. Reuse requires the same renderer, font and seed. After changing the generated artwork or compiler, archive the old out folder and render afresh. The seed controls particle scatter. Camera, palette and wave timing live in film.cpp, cuts and captions in campaign.py. Record compiler, Git revision and batch.json alongside approved edits. A different compiler can change the random sequence. Generated files stay out of Godot and Git.

### Shot plan and experiment

| Cut | Seconds | Treatment |
| --- | --- | --- |
| Macro | 0–3 | Amber close-up pulls out into the board |
| Board | 0–3 | T-piece over the puzzle immediately. The opening clock follows 0.1 × seconds³, matching both the shared clock and its speed at 3 s |
| Both | 3–13 | Identical drop, snap at 6, burst at 7, wordmark and return to amber. Only Macro loops to a matching close-up |
| Impact | 0–1.5 | Burst, then fast rewind to the puzzle |
| Impact | 1.5–5 | One Move Left, descending T and snap |
| Impact | 5–10 | Shockwave and explosion, then labelled gameplay at 8–10 |
| Impact | 10–13 | Logo, then the frames immediately preceding the opening burst for the loop |
| Studio Notes | 0–0.5 | Tease the real Prism Burst |
| Studio Notes | 0.5–6 | Replay the move, point to the Fever border, show double points |
| Studio Notes | 6–8 | Crystal Nova wordmark and feedback question |

Compare Macro and Board using the same soundtrack, audience, caption and similar posting windows. Impact changes timing, text, audio alignment and footage, so evaluate it as a separate creative concept. Do not present the cinematic board as gameplay. Use the real capture when describing mechanics.

### Approval checklist

1. Decode the complete outputs. The campaign command checks frame count, dimensions, frame rate, AAC and duration. Inspect the title, first frame, 3-second transition and loop on a phone. Listen for the impact and abrupt audio cuts.
2. Name each observation by date, network, variant, seed and revision. Record the live link and actual publication time. Never overwrite an approved version.
3. Collect watch time divided by duration, completion, shares per thousand views and first-second retention where available. Compare within one network at similar ages. Keep closed-test signals separate from installs.
4. Check for existing scheduled posts before submitting one approved file per network. Neither script publishes.

---

## Private Blender workflow and silent demo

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

Open `out/demo-macro-45.mp4`. Demo mode generates a silent cut with placeholder facets and lettering. On macOS use Xcode command line tools, Homebrew FFmpeg and Python. On native Windows put MinGW-w64 g++, Python and FFmpeg on PATH. Legacy 720×1280 masks are enlarged automatically with Pillow.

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

Use a square texture and an opaque 1080×1920 black canvas with white lettering around y=1035 and the studio line at y=1275. The converter writes headerless RGB24 (640²) and gray8 (1080×1920). To change only one asset, copy the other from local into the new folder. Conversion refuses to overwrite files.

## Review and handoff

The wrapper compiles in a temporary directory, pipes frames straight to FFmpeg and checks the finished streams before moving the file into place. Expect a vertical 1080×1920 H.264 MP4 at 30 fps with 390 frames and AAC when supplied. Watch once muted on a phone, check safe areas and the loop, then review with headphones. Store approved cuts and campaign notes in the private Marketing folder per HANDOFF.md. Nothing is scheduled automatically.

GitHub Actions runs a silent board render and decode check on pipeline pushes. It uploads no media. Keep private files under ignored local/ and out/ or outside Git. The .gdignore marker keeps these tools out of Godot imports.
Run python tools/crystal_nova/test_campaign.py from the repository root for an offline shot-boundary and timeline check. The December review uses Fredoka (Light face in Fredoka-Bold.ttf) for the wordmark and Poppins ExtraBold for captions.
