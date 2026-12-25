# Phase 8 • First attempts

Godot 4.7 headless. Same seeds 7000–7029, maximum 120 placements. Phase 7 uses archived Selected rows. Each group starts with two of each tool and 25 coins. Hold is allowed. The rescue policy uses tools at 36 occupied cells or a blocked tray. Half of the seeds prioritize lines on line stages, while the rest prioritize fusions and other immediate outcomes. The guided policy also follows the Stage 4 outline and uses the complimentary Stage 6 Bomb to hit the most stones. This free demonstration does not count as stock consumed.

| Configuration | Runs | Mean moves | Mean stages cleared | Reached Stage 10 | Hit move limit | Reached 120 placements | Mean coins left |
|---|---:|---:|---:|---:|---:|---:|---:|
| Phase 7 no tools | 30 | 115.1 | 10.0 | 17 | 0 | 25 | 562 |
| Phase 7 rescue | 30 | 120.0 | 10.3 | 17 | 0 | 30 | 584 |
| Phase 8 no tools | 30 | 90.0 | 9.0 | 12 | 14 | 9 | 481 |
| Phase 8 rescue | 30 | 95.4 | 9.5 | 12 | 14 | 16 | 514 |
| Phase 8 guided | 30 | 87.4 | 11.6 | 14 | 18 | 12 | 613 |

## Move limit failures by stage

- Phase 8 no tools • Stage 6 (6), Stage 9 (7), Stage 14 (1)
- Phase 8 rescue • Stage 6 (6), Stage 9 (7), Stage 14 (1)
- Phase 8 guided • Stage 8 (1), Stage 9 (15), Stage 12 (1), Stage 14 (1)

A run stops at the first move-limit failure or when the strategy cannot proceed. It never retries. Free retries, bonus moves and save isolation are exercised separately by test_phase8.gd. A 120-placement result can include a stalled stage. Guided runs assume the player follows the hints and are a sensitivity check, not a forecast. No ads, store spending, retention or minutes of real player time are modelled.

To reproduce, run tests/sim_phase8.gd with -- 30 in an isolated, renamed headless copy. Pass its stdout log to python tests/report_phase8.py. Do not run save-writing tests against a player profile.
