# Phase 7 · Classic balance

Each configuration uses the same 200 seeds (7000–7199) twice. Even seeds prioritize full lines on line stages. Odd seeds favor immediate clears, fusions and hazards. Both use Hold when blocked. The tool policy acts at 36 occupied cells or when blocked. It prefers Shuffle on a blocked tray, Smash against timers or priority ice, otherwise Bomb. It buys a single refill for 45 coins only when out of the selected tool. Phase 7 chooses the Small Shuffle tray. Each run starts with two of each tool and 25 coins, fresh ratings and no ad revives, real-money purchases, daily gifts or cosmetic purchases.

The simulation stops after 120 placements or when the strategy cannot proceed. A blocked player may still have other options. This measures moves and resource demand under two synthetic policies. It cannot measure human retention, paid conversion or session minutes. Capped runs include players stuck on a goal. The tests use the gameplay controller with reduced motion in an isolated project.

| Build and policy | Mean moves | Hit 120 | Mean stages cleared | Mean board fill | Runs using tools | Uses per 100 moves | Runs buying refills | Mean coins spent | Mean coins left | Mean tools left |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Baseline · no tools (200) | 117.3 | 94.0% | 11.27 | 13.5% | 0.0% | 0.00 | 0.0% | 0.00 | 561.20 | 9.36 |
| Baseline · tools (200) | 120.0 | 100.0% | 11.59 | 13.6% | 12.5% | 0.21 | 0.0% | 0.00 | 582.81 | 9.21 |
| Heavy · no tools (200) | 101.5 | 53.0% | 9.30 | 19.3% | 0.0% | 0.00 | 0.0% | 0.00 | 499.37 | 8.37 |
| Heavy · tools (200) | 120.0 | 100.0% | 11.17 | 21.3% | 52.0% | 1.45 | 7.5% | 5.85 | 620.09 | 7.46 |
| Selected · no tools (200) | 115.4 | 86.0% | 10.26 | 16.6% | 0.0% | 0.00 | 0.0% | 0.00 | 580.09 | 8.36 |
| Selected · tools (200) | 120.0 | 100.0% | 10.70 | 17.0% | 24.5% | 0.45 | 3.0% | 1.35 | 607.41 | 8.10 |

## Tool usage

- Baseline · 33 Smash, 2 Bomb, 16 Shuffle. 0 refills. 6.5% used a tool by Stage 10. 0.0 stars per run.
- Heavy · 121 Smash, 4 Bomb, 223 Shuffle. 26 refills. 34.0% used a tool by Stage 10. 27.9 stars per run.
- Selected · 53 Smash, 5 Bomb, 50 Shuffle. 6 refills. 14.0% used a tool by Stage 10. 26.5 stars per run.

## Interpretation

The heavy configuration placed four stones on early formations and up to seven on bosses, with a 38% smart color draw after Stage 5. The selected version keeps four on Stage 6 and every tenth stage, two on other early stages and three on other later stages. It uses a 52% smart color draw, limits new formation stones to nine on the board, and removes up to two stones through Stage 9. The five opening stages keep their previous deal rules.

In closed testing measure distinct players using each tool, preview to confirmation rates, stranded turns, stock, repeat play and real refill purchases by stage. Separate free replays from Classic. Refills here are coin purchases only. The simulation deliberately does not assign a value to stars, world trials or paid offers.

## Reproduce

Run Godot 4.7 headless in a renamed disposable copy with isolated user data. Run tests/sim_phase7.gd with -- 200 and capture standard output as tuned7.txt. The original baseline and heavy builds are represented by the archived per-run CSV. To regenerate this table from saved logs, run python tests/report_phase7.py LOG_DIRECTORY with base7.txt, after7.txt and tuned7.txt.
