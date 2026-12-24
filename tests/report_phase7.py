from pathlib import Path
import csv,statistics as st, json,sys
folder=Path(sys.argv[1])
dst=Path('tests/phase7-results')
dst.mkdir(parents=True,exist_ok=True)
out=['# Phase 7 · Classic balance','', 'Each configuration uses the same 200 seeds (7000–7199) twice. Even seeds prioritize full lines on line stages. Odd seeds favor immediate clears, fusions and hazards. Both use Hold when blocked. The tool policy acts at 36 occupied cells or when blocked. It prefers Shuffle on a blocked tray, Smash against timers or priority ice, otherwise Bomb. It buys a single refill for 45 coins only when out of the selected tool. Phase 7 chooses the Small Shuffle tray. Each run starts with two of each tool and 25 coins, fresh ratings and no ad revives, real-money purchases, daily gifts or cosmetic purchases.', '',
'The simulation stops after 120 placements or when the strategy cannot proceed. A blocked player may still have other options. This measures moves and resource demand under two synthetic policies. It cannot measure human retention, paid conversion or session minutes. Capped runs include players stuck on a goal. The tests use the gameplay controller with reduced motion in an isolated project.', '',
'| Build and policy | Mean moves | Hit 120 | Mean stages cleared | Mean board fill | Runs using tools | Uses per 100 moves | Runs buying refills | Mean coins spent | Mean coins left | Mean tools left |',
'|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
details=[]
with (dst/'runs.csv').open('w',newline='') as f:
 w=csv.writer(f)
 w.writerow('version,tool_policy,seed,placements,stages_cleared,occupied_sum,observations,pressure_events,smash,bomb,shuffle,coins_spent,final_coins,final_tools,first_tool_stage,stars'.split(','))
 for name,label in [('base7','Baseline'),('after7','Heavy'),('tuned7','Selected')]:
  text=(folder/(name+'.txt')).read_text(encoding='utf8')
  assert 'SCRIPT ERROR' not in text
  rows=[json.loads(l[3:]) for l in text.splitlines() if l.startswith('P7 ')]
  for x in rows:w.writerow([label,x[0],7000+x[1]]+x[2:])
  for j in (0,1):
   r=[x for x in rows if x[0]==j]
   assert len(r)==200, f'{label} policy {j} has {len(r)} runs, expected 200'
   assert [x[1] for x in r]==list(range(len(r)))
   n=len(r)
   def m(k):return sum(x[k] for x in r)/n
   def pct(test):return 100*sum(test(x) for x in r)/n
   uses=sum(m(i) for i in [7,8,9])
   out.append(f'| {label} · {"tools" if j else "no tools"} ({n}) | {m(2):.1f} | {pct(lambda x:x[2]==120):.1f}% | {m(3):.2f} | {100*m(4)/64/m(5):.1f}% | {pct(lambda x:x[13]>0):.1f}% | {100*uses/m(2):.2f} | {pct(lambda x:x[10]>0):.1f}% | {m(10):.2f} | {m(11):.2f} | {m(12):.2f} |')
   if j:details.append(f'- {label} · {sum(x[7] for x in r)} Smash, {sum(x[8] for x in r)} Bomb, {sum(x[9] for x in r)} Shuffle. {sum(x[10] for x in r)//45} refills. {pct(lambda x:0<x[13]<=10):.1f}% used a tool by Stage 10. {m(14):.1f} stars per run.')
out+=['','## Tool usage','']+details+['','## Interpretation','','The heavy configuration placed four stones on early formations and up to seven on bosses, with a 38% smart color draw after Stage 5. The selected version keeps four on Stage 6 and every tenth stage, two on other early stages and three on other later stages. It uses a 52% smart color draw, limits new formation stones to nine on the board, and removes up to two stones through Stage 9. The five opening stages keep their previous deal rules.','', 'In closed testing measure distinct players using each tool, preview to confirmation rates, stranded turns, stock, repeat play and real refill purchases by stage. Separate free replays from Classic. Refills here are coin purchases only. The simulation deliberately does not assign a value to stars, world trials or paid offers.','', '## Reproduce','','Run Godot 4.7 headless in a renamed disposable copy with isolated user data. Run tests/sim_phase7.gd with -- 200 and capture standard output as tuned7.txt. The original baseline and heavy builds are represented by the archived per-run CSV. To regenerate this table from saved logs, run python tests/report_phase7.py LOG_DIRECTORY with base7.txt, after7.txt and tuned7.txt.']
print('\n'.join(out[7:17]))
(dst/'README.md').write_text('\n'.join(out)+'\n',encoding='utf8')
