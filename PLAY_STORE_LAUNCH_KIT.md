# FuseBlock — Google Play Store Launch Kit

Everything you need to paste into **Google Play Console** when submitting FuseBlock.

---

## 1. Store Listing Copy (ASO-Optimized)

- **Developer / Studio Name:** `Veltro Games`
- **Public Support Email:** `support.veltrogames@gmail.com`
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

## 4. Before Production Release (Final Live Checklist)
1. **Host `PRIVACY_POLICY.md`** on a public HTTPS URL (free via GitHub Pages or Cloudflare Pages), replace `PRIVACY_POLICY_URL` in `scripts/monetization.gd`, and paste the URL in Play Console → *App Content → Privacy Policy*.
2. **Swap AdMob Test IDs → Live IDs** in `scripts/monetization.gd` (`ADMOB_APP_ID_ANDROID`, `ADMOB_REWARDED_ID_ANDROID`, `ADMOB_INTERSTITIAL_ID_ANDROID`) once your Google AdMob app is approved.
3. **Back up your Release Keystore** (`fuseblock_release.keystore` + password) in 2 safe places (e.g., Google Drive + password manager). *Never lose this file — Google Play requires it for all future updates.*
4. **Closed Testing Track (New Personal Accounts):** Upload signed `.aab` → add 15–18 real testers via a Google Group → keep **≥ 12 testers opted in for 14 consecutive days** → apply for Production!
