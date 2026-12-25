"""Private review builds using the project artwork and recorded gameplay."""
import os, subprocess as sp, math, random, shutil, json, hashlib
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
GAME = ROOT.parents[1]
FF = os.environ.get('NOVA_FFMPEG', 'ffmpeg')
WORK = ROOT/'out'
EXE = WORK/('film.exe' if os.name=='nt' else 'film')
SEED = 45
FONT = str(GAME/'assets/fonts/Fredoka-Bold.ttf')

def artwork():
    rng = random.Random(45)
    face = Image.new('RGB',(640,640))
    draw = ImageDraw.Draw(face)
    last = [(320,320)]*24
    for ring in range(1,9):
        points = []
        for i in range(24):
            a = (i+0.4*(ring%2)+rng.uniform(-.17,.17))*math.pi/12
            r = 63*ring+rng.uniform(-19,19)
            points.append((320+r*math.cos(a),320+r*math.sin(a)))
        for i in range(24):
            for tri in [(last[i-1],points[i-1],points[i]),(last[i-1],last[i],points[i])]:
                v = rng.random()**1.6
                draw.polygon(tri,(int(95+160*v),int(36+150*v),int(12+155*v)))
        last=points
    (WORK/'tex').write_bytes(face.tobytes())
    mask=Image.new('L',(1080,1920))
    d=ImageDraw.Draw(mask)
    for y,title,size in [(1040,'FuseBlock',168),(1270,'V E L T R O   G A M E S',41)]:
        d.text((540,y),title,255,font=ImageFont.truetype(FONT,size),anchor='mm')
    (WORK/'mask').write_bytes(mask.tobytes())

def segment(spec):
    label,start,stop,board=spec
    dest=WORK/(label+'.mp4')
    print('Rendering',label,flush=True)
    with sp.Popen([str(EXE),str(start),str(stop),str(SEED),str(board)],cwd=WORK,stdout=sp.PIPE) as p:
        try:
            sp.run([FF,'-v','error','-n','-f','rawvideo','-pix_fmt','rgb24','-s','1080x1920','-r','30','-i','pipe:0','-c:v','libx264','-threads','2','-crf','13','-preset','veryfast','-pix_fmt','yuv420p',str(dest)],stdin=p.stdout,check=True)
        finally:
            p.stdout.close()
    if p.returncode: raise RuntimeError(label)
    print('Completed',label,flush=True)

def masters():
    artwork()
    with ThreadPoolExecutor(2) as pool:
        list(pool.map(segment,[('A',0,90,0),('B',0,90,1),('middle',90,240,0),('end',240,390,0)]))

def run(*args):
    sp.run([FF,'-hide_banner','-loglevel','error','-nostdin','-n',*map(str,args)],check=True)

def caption(name,lines,y):
    canvas=Image.new('RGBA',(1080,1920))
    d=ImageDraw.Draw(canvas)
    if name in ('question','watch','x2','live'):
        top,bottom=(0,350) if name in ('question','watch') else (1360,1610)
        d.rectangle((0,top,1080,bottom),fill='#080D20')
        d.rectangle((0,bottom-4,1080,bottom),fill='#4CDDD7')
    for title,size,fill in lines:
        font=ImageFont.truetype(str(GAME/'assets/fonts/GameBold.ttf'),size)
        while d.textlength(title,font=font)>870:
            size-=1
            font=font.font_variant(size=size)
        d.text((515,y+6),title,font=font,anchor='mm',stroke_width=13,stroke_fill='#09132A',fill='#09132A')
        d.text((515,y),title,font=font,anchor='mm',stroke_width=5,stroke_fill='#09132A',fill=fill)
        y+=size+13
    canvas.save(WORK/(name+'.png'))

def overlay_art():
    cyan='#66FFF1'
    gold='#FFDB67'
    caption('move',[('ONE MOVE',104,'white'),('LEFT',112,gold)],324)
    caption('live',[('IN GAME',49,cyan)],1480)
    caption('question',[('DID YOU SEE IT?',85,'white')],237)
    caption('watch',[('STUDIO NOTES   /   01',42,cyan),('Watch the border',81,'white')],173)
    caption('x2',[('FEVER',78,gold),('Double points',64,'white')],1430)
    caption('vote',[('More glow or less?',77,'white')],1460)

def render_cut(key,shots,cards,track,folder):
    # Each shot is (source file, start frame, exclusive end, output frames, backwards).
    inputs=[]
    graph=[]
    total=0
    for i,(src,start,end,count,back) in enumerate(shots):
        inputs.extend(['-threads','1','-ss',str(start/30),'-i',str(src)])
        fx=f'trim=end_frame={end-start},setpts=PTS-STARTPTS'
        if count!=end-start:
            fx+=f',setpts=PTS*{count}/{end-start},fps=30,tpad=stop_mode=clone:stop=3,trim=end_frame={count}'
        if back: fx+=',reverse'
        graph.append(f'[{i}:v]{fx},settb=1/30,setpts=N,scale=1080:1920:flags=lanczos,format=yuv420p,setsar=1[s{i}]')
        total+=count
    graph.append(''.join(f'[s{i}]' for i in range(len(shots)))+f'concat=n={len(shots)}:v=1:a=0[v0]')
    for j,(name,start,end) in enumerate(cards):
        inputs.extend(['-i',str(WORK/(name+'.png'))])
        graph.append(f"[v{j}][{len(shots)+j}:v]overlay=enable='between(n,{start},{end-1})'[v{j+1}]")
    # The drop at 48.08 in the supplied master lands on the burst.
    drop={'Impact':5,'Studio-Notes-Fever':4.55}.get(key,7)
    duration=total/30
    inputs.extend(['-ss',str(48.08-drop),'-i',str(track)])
    graph.append(f'[{len(shots)+len(cards)}:a]atrim=duration={duration},asetpts=PTS-STARTPTS,volume=-5dB,afade=t=in:d=0.012,afade=t=out:st={duration-.18}:d=0.18[a]')
    target=folder/(key+'.mp4')
    run('-filter_complex_threads','2',*inputs,'-filter_complex',';'.join(graph),'-map',f'[v{len(cards)}]','-map','[a]','-r',30,'-c:v','libx264','-threads',3,'-preset','veryfast','-crf',16,'-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-ar','48000','-movflags','+faststart',target)
    validate(target,total)
    print('Verified',target,flush=True)

def validate(path,frames):
    import re
    result=sp.run([FF,'-hide_banner','-nostats','-xerror','-i',str(path),'-map','0:v','-map','0:a','-progress','pipe:1','-f','null','-'],capture_output=True,check=True,text=True)
    assert '1080x1920' in result.stderr and '30 fps' in result.stderr and 'Audio: aac' in result.stderr
    assert int(re.findall(r'^frame=(\d+)',result.stdout,re.M)[-1])==frames
    assert abs(int(re.findall(r'^out_time_us=(\d+)',result.stdout,re.M)[-1])/1e6-frames/30)<.06

def edits(folder,track,footage,only=None):
    overlay_art()
    A,B,M,E=[WORK/(name+'.mp4') for name in ('A','B','middle','end')]
    tail=[(M,0,150,150,False),(E,0,150,150,False)]
    cuts={
        'Macro': ([(A,0,90,90,False)]+tail,[]),
        'Board': ([(B,0,90,90,False)]+tail,[]),
        'Impact': ([(E,0,15,15,False),(E,0,15,4,True),(M,0,150,26,True),(M,0,90,105,False),
                    (M,90,150,60,False),(E,0,30,30,False),(footage,84,144,60,False),
                    (E,60,120,60,False),(M,120,150,30,False)],
                   [('move',45,90),('live',240,300)]),
        'Studio-Notes-Fever': ([(footage,123,138,15,False),(footage,0,165,165,False),
                                 (E,60,120,60,False)],
                                [('question',0,30),('watch',30,72),('x2',72,156),('vote',180,240)])
    }
    folder.mkdir(parents=True,exist_ok=True)
    for label,(shots,cards) in cuts.items():
        if not only or label==only: render_cut(label,shots,cards,track,folder)

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def build():
    compiler=os.getenv('CXX') or shutil.which('g++') or shutil.which('clang++') or shutil.which('cl')
    if not compiler:
        raise SystemExit('Use an x64 Native Tools command prompt or install g++.')
    if Path(compiler).stem.lower()=='cl':
        flags=['/nologo','/std:c++17','/O2','/fp:fast','/EHsc',str(ROOT/'film.cpp'),'/Fe:'+str(EXE)]
    else:
        flags=['-std=c++17','-O3','-ffast-math','-march=native',str(ROOT/'film.cpp'),'-o',str(EXE)]
    sp.run([compiler,*flags],cwd=WORK,check=True)

def main():
    import argparse
    global SEED, WORK, EXE
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--track',type=Path,default=Path.home()/'Downloads/Top_Score_Streak.mp3')
    p.add_argument('--footage',type=Path,default=GAME/'Marketing/02 Footage/fever.mp4')
    p.add_argument('--folder',type=Path,required=True)
    p.add_argument('--seed',type=int,default=45)
    p.add_argument('--reuse',action='store_true',help='Use completed intermediate shots from the same seed')
    p.add_argument('--only',choices=['Macro','Board','Impact','Studio-Notes-Fever'])
    a=p.parse_args()
    if not a.track.is_file() or not a.footage.is_file():
        p.error('Supply both the soundtrack and the 30 fps Fever capture. See README.md.')
    if not 0<=a.seed<=2147483647: p.error('Invalid seed')
    SEED=a.seed
    if SEED!=45: WORK=WORK/str(SEED)
    WORK.mkdir(parents=True,exist_ok=True)
    EXE=WORK/EXE.name
    signature={'seed':SEED,'source':digest(ROOT/'film.cpp'),'font':digest(Path(FONT))}
    cache=WORK/'cache.json'
    if not a.reuse:
        if any((WORK/(s+'.mp4')).exists() for s in ['A','B','middle','end']):
            p.error('Masters exist. Use --reuse or choose another seed.')
        build()
        masters()
        cache.write_text(json.dumps(signature))
    elif not cache.is_file() or json.loads(cache.read_text())!=signature:
        p.error('Missing or outdated cache. Render a fresh seed.')
    edits(a.folder,a.track,a.footage,a.only)
    info={**signature,'caption_font':digest(GAME/'assets/fonts/GameBold.ttf'),'editor':digest(Path(__file__)),'music':digest(a.track),'capture':digest(a.footage),
          'encoder':sp.check_output([FF,'-version'],text=True).splitlines()[0],
          'exports':{f.name:digest(f) for f in a.folder.glob('*.mp4')}}
    with (a.folder/((a.only or 'batch')+'.json')).open('x') as report:
        json.dump(info,report,indent=2)

if __name__=='__main__':
    main()
