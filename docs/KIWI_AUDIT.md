# Audit of `kiwibrowser/src.next` (Reference Clone)

> Source inspected locally at `reference/kiwi-src.next/` (git-ignored, shallow clone commit `7be7edd`, `8,313` files, `22.9 MiB` pack).

## Key Findings

### 1. Public Repo Base Version (Confirms Option B!)
- `CHROMIUM_VERSION`: `105.0.5195.24`
- `chrome/VERSION`: `MAJOR=105`, `MINOR=0`, `BUILD=5195`, `PATCH=24`
- `KIWI_VERSION`: `105.0.5195.33`
- Later Kiwi releases (132 / 137) were not pushed to the public `src.next` tree — `src.next` is actually an **overlay** of modified Chromium 105 files, meaning Option A would have been **54 major Chromium milestones behind** M159.

### 2. How Kiwi Handled GitHub Actions CI
- `.github/workflows/build_apk.yml` did **not** compile Chromium on GitHub-hosted runners — it sent an HTTP webhook to Kiwi's private build server (`http://longbuild.find.kiwi/build_apk.php`) and downloaded the finished APK.
- `.github/workflows/build_and_sign_release_apk.yml` used `rclone` over SFTP to pull prebuilt binaries from Kiwi's private storage server (`secrets.STORAGE_HOST`), then packaged and signed them.
- **Takeaway for our CI:** Free GitHub-hosted `ubuntu-latest` runners (4 vCPU, 16 GB RAM, limited disk) are tight for full cold Chromium ARM64 builds within the 6-hour timeout. Our workflow `.github/workflows/build-android-arm64.yml` accepts a `runner_label` input so you can switch seamlessly to a GitHub Larger Runner or self-hosted VM when ready.

### 3. Kiwi's Useful Lean GN Flags (`.build/production_build_reference/args.gn`)
Worth adopting on modern Chromium:
- `disable_android_lint = true` — cuts CI time noticeably
- `treat_warnings_as_errors = false` — avoids unrelated compiler warning breaks
- `is_chrome_branded = false`
- `cc_wrapper = "ccache"` — helpful once persistent caching / self-hosted runner is attached

*(Do **not** copy `enable_nacl = false` — NaCl and its GN flag were removed upstream in Chromium 139+.)*

---

## Candidate Features to Port as Clean Patches (Phase 3)

### A. Extension-First Mobile Viewport Scaling (`patches/extensions/`)
- **Kiwi source:** `chrome/android/java/src/org/chromium/chrome/browser/PersonalizeResults.java` (lines 46–50, 112–120)
- **What it does:** Injects a tiny viewport script (`ADAPT_TO_MOBILE_VIEWPORT`) on `chrome://` and `chrome-extension://` pages so desktop-sized extension popups/options pages set `width=device-width, initial-scale=1.0` on phone screens.
- **Why port:** Tiny, self-contained, high impact for phone usability with upstream `enable_desktop_android_extensions = true`.
- **Skip:** Kiwi's old `m.facebook.com`, `messenger.com`, and `accept_cookie_consent` auto-click scripts (bloat / privacy-hostile).

### B. Lightweight "Hide Annoying Ads" Menu Toggle (`patches/adblock/`)
- **Kiwi source:**
  - `chrome/android/java/res/menu/main_menu.xml` (lines 126–131: `adblock_row_menu_id`, `adblock_id`, `adblock_check_id`)
  - `chrome/android/java/src/org/chromium/chrome/browser/app/ChromeActivity.java` (lines 2743–2757)
  - `chrome/android/java/src/org/chromium/chrome/browser/app/appmenu/AppMenuPropertiesDelegateImpl.java` (lines 432, 834–860)
- **What it actually is:** **Zero custom adblock engine!** It is a ~20-line Java toggle wired directly to Chromium's built-in `ContentSettingsType.ADS` (`subresource_filter`) per-origin permission (`ALLOW` vs `DEFAULT`/`BLOCK`).
- **Why port:** Matches your exact goal — zero filter-list maintenance burden, instant per-site toggle on top of Chromium's existing blocker, while extensions like **uBlock Origin** handle heavy network + cosmetic filtering.

### C. Optional Future Extras (`patches/kiwi-ux/`)
- **In-tab DevTools menu entry:** `ChromeActivity.java` lines 2759–2761 (`AppMenuBridge.openDevTools(currentTab.getWebContents())`).
- **Site-specific Auto Dark toggle:** `ChromeActivity.java` lines 2767–2775 (`WebContentsDarkModeController.isEnabledForUrl` / `setEnabledForUrl`).
