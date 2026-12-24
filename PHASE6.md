# FuseBlock · Closed test 2

## Launch checklist

1. Publish the updated web directory using the existing Cloudflare Workers configuration. Verify the actual host matches the BASE constant in scripts/growth.gd. Open /challenge.html and /privacy.html on a phone. The URLs below require deployment.
2. Use the existing Play listing for com.veltrogames.fuseblock. Check version code 2 is unused. Keep the original upload key. Run Sign_Phase6.bat locally to sign the prepared unsigned bundle with your existing key. Enter the key password only in the local Java prompt. Upload builds/FuseBlock-Phase6-signed.aab to the existing closed test. Confirm version 1.1.0, compare the privacy disclosures with the Play data safety answers and verify test ad configuration before rolling out. A debug APK cannot replace a Play-signed installation.
3. For future code changes rebuild with Build_PlayStore_AAB.bat. Keep the custom files under android/build/src/main and android/build/build.gradle when upgrading the Godot Android template. Both presets now require Gradle. A template reinstall may overwrite this integration.
4. On an enrolled phone, update from Play without uninstalling. Confirm progress survives. Finish a stage, tap Share, choose a chat and inspect the image and caption before sending. Some apps drop captions. Native sharing logs the chooser opening only. The image is in a private cache with a temporary read grant. Desktop fallback saves user://FuseBlock-score.png and copies the link.
5. Test the shared daily link from another enrolled Android phone. With the app installed, tap Open FuseBlock. Expect the local daily and target score. If a run is open, return home first. Old dates show an expired message. The custom URI is a convenience link, not a verified identity or an entitlement. No bonus is issued.
6. For a first-install test, use a fresh enrolled device or profile and tap Google Play on the page. Install from that link and launch. Check install_attributed and challenge_started. Sideloading cannot validate Google Play attribution. If Play has no response, attribution stays unknown and retries next launch. A player behind a different local date may see an expired challenge.
7. Confirm actual production events in Sentry Logs and check ingestion limits before scaling. No new paid service was added. Event delivery is best effort. Local logs, blocked connections, sampling, quota limits, reinstalls and missing events can skew results.

## Organic launch links

Use one lower-case campaign slug per video, up to 40 characters. Avoid personal information. The examples use the same hook across three channels.

- https://fuseblock.support-veltrogames.workers.dev/challenge.html?utm_source=tiktok&utm_campaign=one_move_01
- https://fuseblock.support-veltrogames.workers.dev/challenge.html?utm_source=youtube&utm_campaign=one_move_01
- https://fuseblock.support-veltrogames.workers.dev/challenge.html?utm_source=instagram&utm_campaign=one_move_01

Track views separately in each social platform. Check store visitors and acquisitions in Play Console. Link opens and Play installs are different measurements. A share token connects share_requested to link_open or install_attributed. Count distinct recipient anon_id per invite, excluding the sender. These links are not fraud-resistant.

## Weekly reporting

Use Sentry Logs filtered to production. Export CSV with columns anon_id, event, cohort, source, campaign, play_day and sentry.environment. Include all first_open and install_attributed records for the cohorts of interest and their active_day, first_placement, first_fusion and share_sheet_open rows. Preserve historical exports locally outside the repository if retention is short. Deduplicate by install, not session. Run:

    python tests/cohorts.py events.csv --through 2027-01-31

Replace the date with the last complete UTC day. The report assumes a full history through that date. Each denominator includes only new first opens old enough to return. Active means at least one real placement on that UTC date. Tutorial, menu visits and previews do not count. Existing users entering this version produce tracking_started, not first_open. The report excludes them. No joining across devices. Also compare tutorial_start versus tutorial_complete and tutorial_exit, first_fever, first_nova, play_again, mission_claim, challenge_started and challenge_finished. Keep the $25 monthly budget unspent until real retained-player data supports a test.
