# FuseBlock · 24 December 2026

## Resume here

Phase 7 is in phone testing. The local ARM64 debug APK kept 1.1.1 (code 3). No Phase 7 rollout has been made. Before the next closed test, confirm the latest Play version and increment the version code. Treat the older Phase 6 release steps as historical.

Use Godot 4.7 and JDK 17. On a fresh checkout install the matching Android Gradle template, then restore the six tracked files under android/build from Git before export. Keep signing credentials local. Run save-writing tests in a disposable project with isolated user data.

## Game decisions

- Keep the lighter obstacle configuration. In [matched simulations](tests/phase7-results/README.md), tool use rose from 12.5% to 24.5% of eligible runs. Without tools, 86% reached 120 placements against 53% on the harder configuration. These runs cannot establish retention or spending.
- Preserve Hold on Shuffle, preview Smash and Bomb before spending, and keep world trials cosmetic. Stars reward optional mastery. Replays must preserve the main run and prevent repeat payouts.
- Before changing costs, test Stage 6 and 10, Bomb usefulness, refill demand, Undo after purchase, star replay and trial expiration on a phone. Check real use and coin balances by stage.

## Campaign decisions

Keep closed testing separate from public launch. Use the studio voice and follow-for-launch copy. TikTok and Shorts use Metricool. Reels use Buffer separately. Never double-queue across services.

December 24 Two Stars is published on [TikTok](https://www.tiktok.com/@VeltroGamesStudio/video/7722917796618833173) and [Shorts](https://www.youtube.com/shorts/zFfX0DV3rqA). Instagram's early skip signal is too small to justify a format change. Test an immediate board action in the first frame while holding duration, copy and sound constant.

Recheck the planner before scheduling December 25, 27, 29 and 31 at 18:00 TikTok and 18:30 Shorts, Africa/Lagos. Check January 2 separately. Verify Reels in Buffer. Record actual ages at the first samples after 24 and 72 hours. Compare similar-age posts within each channel on completion, watch fraction and shares per thousand views. Review January 6 before planning the next five clips. Do not estimate installs or revenue from views.

Unpublished media, account management links and detailed campaign records stay in the private local Marketing folder.
