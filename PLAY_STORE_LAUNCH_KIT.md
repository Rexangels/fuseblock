# FuseBlock — Google Play Store Launch Kit

Everything you need to paste into **Google Play Console** when submitting FuseBlock.

---

## 1. Store Listing Copy (ASO-Optimized)

- **Developer / Studio Name:** `Veltro Games`
- **Public Support Email:** `support.veltrogames@gmail.com`
- **Developer Website / Privacy Policy URL:** `https://fuseblock.support-veltrogames.workers.dev/privacy.html`
- **Android Package ID (permanent):** `com.veltrogames.fuseblock`
- **App Name (max 30 chars):** `FuseBlock: Color Merge Puzzle`
- **Short Description (max 80 chars):**  
  `Clear lines, fuse matching colors into Prism Novas & crack Ice — no timer!`
- **Full Description:**
  > **Clear lines. Fuse colors. Carve your own space.**
  >
  > Tired of block puzzles where one bad shape ends your run? **FuseBlock** adds a fresh, tactical twist to classic 8×8 block placement:
  >
  > ✨ **MAGNETIC COLOR FUSION**  
  > Drop **3+ touching blocks of the same color** and they pull together into a single upgraded gem — freeing up space right when the board gets tight! Match **5+ tiles at once** to skip straight to a **Prism Star**!
  >
  > 💥 **EXPLOSIVE CHAIN PAYOFFS**  
  > • **Tier 2 Diamond:** Clear it in a line to trigger a **3×3 Pulse Blast**  
  > • **Tier 3 Prism Star:** Feed it matching colors or clear its line to unleash a board-wide **Color Nova**  
  > • **Superfuse:** Fuse colors and clear a line in the same drop for **×1.5 bonus & instant Fever boost**!
  >
  > 🎯 **ESCALATING STAGES, ICE & DAILY CHALLENGES**  
  > • Tackle **Fuse**, **Defuse Timer**, **Crack Ice**, **Line Clear**, and **Nova** stages  
  > • Defuse ticking hazards before they petrify into cracked **Granite Stones**  
  > • Unlock **Golden Star Chests** every 3 stages & tackle a fresh **Daily Challenge** every day  
  > • Unlock 4 living board themes: **Midnight Jewel**, **Sunset Arcade**, **Sakura Cozy**, and **Cyber Neon**
  > • Colorblind-safe engraved gem symbols toggleable live in the Pause menu
  >
  > Play one-handed, offline, with **zero stressful countdown clocks**. Download **FuseBlock** and chase your biggest Color Nova today!

- **Category:** `Games → Puzzle`
- **Tags:** `Block Puzzle`, `Merge`, `Casual`, `Offline`, `Single Player`

---

## 2. Store Graphics Ready to Upload
- **App Icon (`512×512` PNG):** `assets/store/icon_512.png`
- **Feature Graphic (`1024×500` PNG):** `assets/store/feature_1024x500.png`
- **Phone Screenshots (take 4–6 vertical screenshots on your phone or PC):**
  1. Active mid-board drag showing `SUPERFUSE! • GOAL +1!` preview
  2. Massive **Color Nova** / **3×3 Blast** chain explosion
  3. **Ice & Countdown Timer** Stage 3/5 board
  4. **Stage Complete / Star Chest** screen
  5. **Shop & 4 Living Themes** (showing *Cyber Neon* or *Sakura Cozy*)

---

## 3. In-App Products (Create in Play Console → Monetize → In-app products)
Must match the exact Product IDs in `scripts/monetization.gd`:

| Product ID | Type | Suggested Price | Title |
| :--- | :--- | :---: | :--- |
| `remove_ads` | One-time (Non-consumable) | \$2.99 | Remove Ads Forever |
| `starter_pack` | One-time (Non-consumable) | \$1.99 | Starter Pack |
| `coins_small` | Consumable | \$0.99 | 600 Coins |
| `coins_mega` | Consumable | \$2.99 | 2,500 Coins |

---

## 4. Google Play Console App Content & Data Safety Cheat Sheet

Use these exact answers in **Play Console → Policy and programs → App content** (tailored for FuseBlock with Google AdMob v5.1.0 + Google Play Billing v8.3.0 + local-only saves):

### A. Privacy Policy
- **URL:** `https://fuseblock.support-veltrogames.workers.dev/privacy.html`

### B. Ads Declaration
- **Does your app contain ads?** → **Yes**

### C. Advertising ID Declaration (Android 13+ / `targetSdk 36`)
- **Does your app use advertising ID?** → **Yes**
- **Why does your app use advertising ID?** → Check **Advertising or marketing** and **Analytics** (required by Google Mobile Ads SDK).

### D. App Access
- **All functionality is available without special access** → **Yes** (no login wall).

### E. Target Audience & Content
- **Target age groups:** **13–15, 16–17, 18 and over** (select 13+ general audience; do **not** select under-13 unless you opt into Google Play Families Self-Certified Ads).
- **Could your store listing unintentionally appeal to children?** → **No**

### F. Content Rating (IARC Questionnaire)
- **Category:** **Game**
- **Violence / Fear / Sexuality / Gambling / Profanity / Controlled Substances / User-to-User Interaction:** **No** to all.
- **In-app purchases / Digital goods:** **Yes**
- **Expected rating:** **Everyone / PEGI 3 / USK 0**

### G. Data Safety Form
- **Does your app collect or share any of the required user data types?** → **Yes** (because Google AdMob SDK and Google Play Billing SDK transmit device/ad/purchase signals even though Veltro Games operates no backend server).
- **Is all of the user data collected by your app encrypted in transit?** → **Yes** (AdMob & Play Billing use HTTPS/TLS).
- **Do you provide a way for users to request that their data is deleted?** → **No** (no accounts created; local save is cleared via Android storage/uninstall, and AdMob/Play data is managed by Google).

Check these exact **Data Types** (matching official Google Mobile Ads + Play Billing disclosures):

| Data Category | Data Type | Collected | Shared | Ephemeral / Optional | Purposes |
| :--- | :--- | :---: | :---: | :--- | :--- |
| **Location** | Approximate location *(IP-derived by AdMob)* | Yes | Yes | Required | Analytics, Advertising or marketing, Fraud prevention & compliance |
| **Financial info** | Purchase history *(Google Play Billing)* | Yes | No | Optional *(only if user buys IAP)* | App functionality, Fraud prevention & compliance |
| **App activity** | App interactions *(Ad impressions & clicks)* | Yes | Yes | Required | Analytics, Advertising or marketing, Fraud prevention & compliance |
| **App info and performance** | Crash logs & Diagnostics *(AdMob SDK)* | Yes | No | Required | Analytics, Fraud prevention & compliance |
| **Device or other IDs** | Device or other IDs *(Android Advertising ID)* | Yes | Yes | Required | Analytics, Advertising or marketing, Fraud prevention & compliance |

---

## 5. Swapping AdMob Test IDs → Live Production IDs (3 Places)

> **IMPORTANT:** Keep Google's official **Test IDs** active during **Internal Testing** and **Closed Testing** so you never risk invalid-traffic suspension! Swap to your live AdMob IDs below right before promoting to **Production** (and link FuseBlock's Play Store listing inside AdMob so readiness review completes).

**Verified Live AdMob IDs (`pub-8875223286898248` · created in AdMob):**
| Setting | Live Production Value |
| :--- | :--- |
| **Publisher ID (`web/app-ads.txt`)** | `google.com, pub-8875223286898248, DIRECT, f08c47fec0942fa0` *(updated in repo)* |
| **Android App ID (`ADMOB_APP_ID_ANDROID`)** | `ca-app-pub-8875223286898248~4305497813` |
| **Rewarded (`FuseBlock_Rewarded_Android`)** | `ca-app-pub-8875223286898248/8417645989` |
| **Interstitial (`FuseBlock_Interstitial_Android`)** | `ca-app-pub-8875223286898248/1780919595` |

1. **`android/build/AndroidManifest.xml`** *(and `android/build/src/.../AndroidManifest.xml` / Godot Project Settings → AdMob → Android → App Id)*:
   - Replace `ca-app-pub-3940256099942544~3347511713` with `ca-app-pub-8875223286898248~4305497813`.
2. **`scripts/monetization.gd`** (lines 7–9):
   - Replace `ADMOB_APP_ID_ANDROID` with `ca-app-pub-8875223286898248~4305497813`.
   - Replace `ADMOB_REWARDED_ID_ANDROID` with `ca-app-pub-8875223286898248/8417645989`.
   - Replace `ADMOB_INTERSTITIAL_ID_ANDROID` with `ca-app-pub-8875223286898248/1780919595`.
3. **`web/app-ads.txt`** *(already updated locally!)*:
   - Contains `google.com, pub-8875223286898248, DIRECT, f08c47fec0942fa0`.
   - Deploy `web/` to your Cloudflare Worker so `https://fuseblock.support-veltrogames.workers.dev/app-ads.txt` serves the updated publisher ID (`200 OK`).

---

## 6. Building & Submitting the Signed `.aab` (Closed Testing → Production)

1. **One-time Android Build Template setup (on Windows PC in Godot 4.7.2):**
   - Open the project in Godot (`Open_in_Godot_Editor.bat`) → top menu **Project → Install Android Build Template...** (creates `android/build/` locally; already gitignored).
   - Verify **Project → Project Settings → Plugins** shows both **GodotGooglePlayBilling** and **AdMob** enabled.
2. **Build the signed Google Play Bundle (`.aab`):**
   - Run `Build_PlayStore_AAB.bat` (uses `preset.1` *"Android Play Store AAB"* with Gradle build enabled, `minSdk 24`, `targetSdk 36`, Google Play Billing v8.3.0, and Poing AdMob v5.1.0 + UMP).
   - Output: `builds/FuseBlock-release.aab`.
3. **Back up your Release Keystore:**
   - Keep `keys/fuseblock_release.keystore` + password backed up in 2 safe places (e.g., encrypted cloud drive + password manager). *Never lose this file — Google Play requires it for all future updates.*
4. **Closed Testing Track (Personal Play Console Accounts):**
   - Upload `builds/FuseBlock-release.aab` to **Testing → Closed testing**.
   - Add 15–18 real testers via a Google Group (to maintain a safe buffer above Google's minimum).
   - Keep **≥ 12 testers opted in for 14 consecutive days**, collect feedback, swap to live AdMob IDs, bump `version/code` & `version/name` in `export_presets.cfg`, rebuild `.aab`, and apply for **Production**!
