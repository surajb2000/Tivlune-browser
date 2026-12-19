# Tivlune Browser

> **Status:** Phase 1 complete (patch-queue scaffold, Kiwi audit, and CI workflows ready). Suggested GitHub repo name: `tivlune-browser`.

A minimal, bare-Chrome Android browser built as a **clean patch-queue** on top of **modern upstream Chromium** (`arm64`), keeping Kiwi Browser's best qualities without maintaining a monolithic 30 GB fork:

- **Latest Chromium base:** Tracks modern upstream Chromium releases (starting with **Milestone 159**) via a small, ordered `.patch` series.
- **Native extension support:** Uses upstream Chromium's `enable_desktop_android_extensions = true` plus focused mobile-friendly UI/viewport patches inspired by Kiwi Browser and modern Android Chromium forks.
- **Extension-first adblocking:** Full compatibility for ad-blocking extensions (e.g., uBlock Origin / uBlock Origin Lite) paired with Kiwi-style lightweight pop-up/redirect blocking. No heavy built-in filter engine to maintain in v1.
- **GitHub Actions CI builds:** APK compilation runs in GitHub Actions workflows (not locally) targeting `arm64`.

## Repository Layout

```text
.
├── args/
│   └── android_arm64.gn          # Release GN build flags for arm64 + extensions
├── patches/
│   ├── 00-series                 # Ordered list of patches to apply
│   ├── extensions/               # Mobile extension UX, viewport, CWS/CRX patches
│   ├── adblock/                  # Lightweight Kiwi-style pop-up / redirect blocking
│   └── kiwi-ux/                  # Optional bare-Chrome Kiwi touches
├── scripts/
│   ├── fetch_reference.sh        # Shallow-clone kiwibrowser/src.next (ref only)
│   ├── apply_patches.sh          # Check/apply patch series onto Chromium src/
│   └── validate_repo.sh          # Local hygiene checks (YAML, shell, patch list)
├── .github/workflows/
│   ├── validate.yml              # Fast lint/syntax/patch-series checks on PR/push
│   └── build-android-arm64.yml   # Manual/dispatch Chromium arm64 APK CI build
├── docs/
│   └── KIWI_AUDIT.md             # Findings & candidate ports from kiwibrowser/src.next
└── reference/                    # Git-ignored shallow reference clone(s)
```

## Quick Start

1. **Fetch Kiwi reference (optional, read-only inspection):**
   ```bash
   ./scripts/fetch_reference.sh
   ```
2. **Validate repo configs locally (no Chromium checkout needed):**
   ```bash
   ./scripts/validate_repo.sh
   ```
3. **Build APK via GitHub Actions:**
   - Push this repo to GitHub under your chosen name.
   - Open **Actions → Build Android ARM64 APK → Run workflow**.
   - Select the target Chromium tag (defaults to the pinned version in `CHROMIUM_VERSION`) and whether to apply `patches/00-series` or run a clean baseline build first.

## Roadmap

- [x] Phase 1: Patch-queue repo scaffold, GN config, helper scripts, CI workflows
- [ ] Phase 2: Clean baseline Chromium M159 `arm64` APK with `enable_desktop_android_extensions = true` via CI
- [ ] Phase 3: Port mobile extension viewport scaling, phone UI entrypoints, and lightweight pop-up blocking patches
- [ ] Phase 4: Evaluate optional extras (MV2 support, in-tab DevTools, AMOLED force-dark, future built-in adblock)
