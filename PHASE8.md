# Phase 8 • Campaign and Endless

Campaign continues the former Classic save in the same slot. A pre-update board retains its current objectives and has no new move cap until the next stage. Campaign and Endless use separate boards and a shared profile, wallet, tool inventory and personal best. Daily keeps its own seed and save. Existing shop themes remain cosmetic. The region name, accent and challenge rules do not replace purchased art or music.

## Player flow

Practice teaches matching, lines and Stars. On campaign entry, read the primary objective, any move limit and the two optional star tasks. Tap the goal during play to reopen it. Stage 4 outlines a real solution. Stage 6 offers a free Bomb per attempt, including a cancellable preview. Hold, Shuffle, Smash and Bomb do not use placements. Stage 10 and every tenth stage thereafter require both Novas and fusions. An objective completed on the final placement wins.

Stages 1–4 have no cap. Stages 5, 6, 8, 9 and 10 introduce budgets. Survival stages count successful placements without a second timer. Stage 11 starts Frozen Kingdom with extra ice, 21 starts Ember Caverns with more timers, 31 starts Sakura Gardens with tighter limits and 41 onward combines ice and timers in Crystal Nova. The campaign continues beyond 50. Map pages show ten stages each. Replays grant stars without wallet or XP payouts.

Running out of placements offers a free fresh board on the same stage. The stage entry score is restored. Each retry adds three placements up to nine and line retries mark a legal starting solution. Spent inventory stays spent. Only move exhaustion triggers this retry. A blocked board with no rescue options uses the existing game-over flow. Endless has no goals or placement cap. Best scores across modes are shared.

## Closed test

1. Hand a new player the phone without instructions. Ask what advances the stage, what is optional and which piece they would place. Record first wrong drops and whether they reopen the goal.
2. Watch Stage 4, the Stage 6 free Bomb, Stage 9 mixed-color lines and both parts of Boss 10. Check whether testers notice the last four moves. Compare retries and exits by stage.
3. Background the game on an exhausted stage. Confirm Continue still offers Retry. Switch between Endless, Campaign and Daily and verify the original board and wallet.
4. Compare Low and High on an ice stage. Low uses a baked cellular pattern. High keeps the animated shader. Check legibility and frame pacing on hardware.
5. Review lesson_miss, lesson_solved, briefing_view, stage_begin, goal_open, practice_bomb, stage_out_of_moves, stage_retry and stage_rating. Stage starts can include resumes. Interpret a retry as a new attempt, not a new player.

[First-attempt simulations](tests/phase8-results/README.md) compare 90 new runs with 60 archived matched runs. All 15 guided Stage 9 timeouts were in the 15 seeds whose strategy ignored line completion. This demonstrates sensitivity to strategy. It does not estimate how many humans will understand the goal. The final retry hint affects later attempts only. Test with real players before further tuning.
