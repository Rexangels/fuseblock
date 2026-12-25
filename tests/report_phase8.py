import csv, json, sys, statistics as st
from pathlib import Path
from collections import Counter

root=Path(__file__).resolve().parent
before=list(csv.reader((root/'phase7-results/runs.csv').open()))
r=[list(map(int,x[1:]))+[0] for x in before[1:] if x[0]=='Selected' and int(x[2])<7030]
log=Path(sys.argv[1]).read_text(encoding='utf8')
assert 'SCRIPT ERROR' not in log
after=[json.loads(l[3:]) for l in log.splitlines() if l.startswith('P8 ')]
for x in after:x[1]+=7000
folder=root/'phase8-results'
folder.mkdir(exist_ok=True)
lines=['# Phase 8 • First attempts','',
'Godot 4.7 headless. Same seeds 7000–7029, maximum 120 placements. Phase 7 uses archived Selected rows. Each group starts with two of each tool and 25 coins. Hold is allowed. The rescue policy uses tools at 36 occupied cells or a blocked tray. Half of the seeds prioritize lines on line stages, while the rest prioritize fusions and other immediate outcomes. The guided policy also follows the Stage 4 outline and uses the complimentary Stage 6 Bomb to hit the most stones. This free demonstration does not count as stock consumed.','',
'| Configuration | Runs | Mean moves | Mean stages cleared | Reached Stage 10 | Hit move limit | Reached 120 placements | Mean coins left |',
'|---|---:|---:|---:|---:|---:|---:|---:|']
details=[]
with (folder/'runs.csv').open('w',newline='') as f:
 w=csv.writer(f)
 w.writerow(before[0]+['timed_out_stage'])
 for label,source,p in [('Phase 7 no tools',r,0),('Phase 7 rescue',r,1),('Phase 8 no tools',after,0),('Phase 8 rescue',after,1),('Phase 8 guided',after,2)]:
  rows=[x for x in source if x[0]==p]
  assert sorted(x[1] for x in rows)==list(range(7000,7030))
  for row in rows:w.writerow([label]+row)
  mean=lambda k: st.mean(x[k] for x in rows)
  failures=Counter(x[-1] for x in rows if x[-1])
  lines.append(f'| {label} | 30 | {mean(2):.1f} | {mean(3):.1f} | {sum(x[3]>=9 for x in rows)} | {sum(failures.values())} | {sum(x[2]==120 for x in rows)} | {mean(11):.0f} |')
  if source==after:details.append(f'- {label} • '+', '.join(f'Stage {k} ({v})' for k,v in sorted(failures.items())))
lines+=['','## Move limit failures by stage','']+details+['','A run stops at the first move-limit failure or when the strategy cannot proceed. It never retries. Free retries, bonus moves and save isolation are exercised separately by test_phase8.gd. A 120-placement result can include a stalled stage. Guided runs assume the player follows the hints and are a sensitivity check, not a forecast. No ads, store spending, retention or minutes of real player time are modelled.','',
'To reproduce, run tests/sim_phase8.gd with -- 30 in an isolated, renamed headless copy. Pass its stdout log to python tests/report_phase8.py. Do not run save-writing tests against a player profile.']
print('\n'.join(lines[6:15]))
(folder/'README.md').write_text('\n'.join(lines)+'\n',encoding='utf8')
