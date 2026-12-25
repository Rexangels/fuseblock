# FuseBlock · Phase 8 phone test

## Resume here

Resume on `codex/phase8-handoff`. Read [Phase 8 rules and test plan](PHASE8.md) first. The returning tester previously found progression too easy and the objective unclear. Feedback is pending. Keep tuning fixed until we see where the tester hesitates or fails.

Local build only — `builds/FuseBlock-Phase8-arm64-debug.apk`, version 1.1.1 (code 3), Android 7+, same debug signer as Phase 7. Signature and packaged scripts verified. No Play rollout. Before the next closed test, check the latest Play version and increment the version code.

## Next playtest

1. Record whether the tester resumed a legacy board. It retains the old goal and has no placement cap until the next stage. Ask what wins the stage and what earns extra stars before offering help. Use Help → Practice to revisit the lesson.
2. Watch the Stage 4 outline, Stage 6 free Bomb, Stage 9 mixed-color lines and Stage 10 dual objective. Log the first confusing action, remaining moves, retries and voluntary exits. Ask when the challenge first felt meaningful.
3. If the tester misses the line rule, improve the cue first. If they understand it and repeatedly run out of moves, review the budget. Check resume after exhaustion and separate Campaign and Endless boards with a shared wallet.

Godot checks passed (408 core, 49 Phase 7, 31 Phase 8). [First-attempt simulations](tests/phase8-results/README.md) cover 90 new runs and 60 archived comparisons. All 15 guided Stage 9 timeouts came from strategies ignoring lines. None came from line-focused strategies. Human difficulty and retry behavior remain open questions.

Use Godot 4.7 and JDK 17. On a fresh checkout install the matching Android Gradle template, then restore the six tracked files under android/build from Git before export. Keep signing credentials local. Run save-writing tests in a disposable project with isolated user data.

## Phase 7 baseline

- Keep the lighter obstacle configuration. In [matched simulations](tests/phase7-results/README.md), tool use rose from 12.5% to 24.5% of eligible runs. Without tools, 86% reached 120 placements against 53% on the harder configuration. These runs cannot establish retention or spending.
- Preserve Hold on Shuffle, preview Smash and Bomb before spending, and keep world trials cosmetic. Stars reward optional mastery. Replays must preserve the main run and prevent repeat payouts.
- Before changing costs, test Stage 6 and 10, Bomb usefulness, refill demand, Undo after purchase, star replay and trial expiration on a phone. Check real use and coin balances by stage.

## Marketing decisions

December 25 Studio Notes 01 (Fever) was queued in Metricool for TikTok at 18:00 and Shorts at 18:30 Lagos time. Verify publication before any retry. The [Crystal Nova pipeline](tools/crystal_nova/) is included on this branch.

Keep closed testing separate from public launch. Use the studio voice and follow-for-launch copy. TikTok and Shorts use Metricool. Reels use Buffer separately. Never double-queue across services.

December 24 Two Stars is published on [TikTok](https://www.tiktok.com/@VeltroGamesStudio/video/7722917796618833173) and [Shorts](https://www.youtube.com/shorts/zFfX0DV3rqA). Instagram's early skip signal is too small to justify a format change. Test an immediate board action in the first frame while holding duration, copy and sound constant.

Recheck the planner before scheduling December 27, 29 and 31 at 18:00 TikTok and 18:30 Shorts, Africa/Lagos. Check January 2 separately. Verify Reels in Buffer. Record actual ages at the first samples after 24 and 72 hours. Compare similar-age posts within each channel on completion, watch fraction and shares per thousand views. Review January 6 before planning the next five clips. Do not estimate installs or revenue from views.

Unpublished media, account management links and detailed campaign records stay in the private local Marketing folder.
