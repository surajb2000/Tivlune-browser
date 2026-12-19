#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${REPO_ROOT}"

echo "=== 1. Checking required files ==="
for f in CHROMIUM_VERSION args/android_arm64.gn patches/00-series scripts/apply_patches.sh scripts/fetch_reference.sh; do
  [[ -f "${f}" ]] || { echo "MISSING: ${f}" >&2; exit 1; }
  echo "  OK  ${f}"
done

echo "=== 2. Checking CHROMIUM_VERSION format ==="
VERSION="$(tr -d '[:space:]' < CHROMIUM_VERSION)"
if [[ ! "${VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "INVALID CHROMIUM_VERSION: '${VERSION}'" >&2
  exit 1
fi
echo "  OK  ${VERSION}"

echo "=== 3. Checking shell script syntax ==="
for sh_file in scripts/*.sh; do
  bash -n "${sh_file}"
  echo "  OK  ${sh_file}"
done

echo "=== 4. Checking patches/00-series references ==="
while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
  line="${raw_line%%#*}"
  line="$(echo "${line}" | xargs || true)"
  [[ -z "${line}" ]] && continue
  if [[ ! -f "patches/${line}" ]]; then
    echo "MISSING PATCH: patches/${line}" >&2
    exit 1
  fi
  echo "  OK  patches/${line}"
done < patches/00-series

echo "=== 5. Checking GitHub Actions YAML syntax ==="
python3 - <<'PY'
import glob, sys
try:
    import yaml
except ImportError:
    print("  WARN PyYAML not installed; skipping strict YAML parse")
    sys.exit(0)

files = sorted(glob.glob(".github/workflows/*.yml") + glob.glob(".github/workflows/*.yaml"))
if not files:
    print("  WARN no workflow files found")
    sys.exit(0)

for path in files:
    with open(path, "r", encoding="utf-8") as fh:
        data = yaml.safe_load(fh)
    if not isinstance(data, dict) or "jobs" not in data:
        raise SystemExit(f"INVALID workflow (missing jobs): {path}")
    print(f"  OK  {path}")
PY

echo "=== 6. Checking GN args for basic key=value syntax ==="
python3 - <<'PY'
import re
with open("args/android_arm64.gn", "r", encoding="utf-8") as fh:
    for idx, line in enumerate(fh, 1):
        stripped = line.split("#", 1)[0].strip()
        if not stripped:
            continue
        if not re.match(r"^[a-zA-Z_][a-zA-Z0-9_]*\s*=\s*.+$", stripped):
            raise SystemExit(f"INVALID GN line {idx}: {line!r}")
print("  OK  args/android_arm64.gn")
PY

echo "All checks passed."
