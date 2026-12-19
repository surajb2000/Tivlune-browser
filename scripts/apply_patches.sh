#!/usr/bin/env bash
set -euo pipefail

# Applies (or dry-run checks) all patches listed in patches/00-series
# onto a Chromium src/ checkout.
#
# Usage:
#   ./scripts/apply_patches.sh /path/to/chromium/src
#   ./scripts/apply_patches.sh --check /path/to/chromium/src

CHECK_ONLY=0
if [[ "${1:-}" == "--check" ]]; then
  CHECK_ONLY=1
  shift
fi

SRC_DIR="${1:-}"
if [[ -z "${SRC_DIR}" || ! -d "${SRC_DIR}" ]]; then
  echo "Usage: $0 [--check] /path/to/chromium/src" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERIES_FILE="${REPO_ROOT}/patches/00-series"
PATCHES_DIR="${REPO_ROOT}/patches"

if [[ ! -f "${SERIES_FILE}" ]]; then
  echo "Series file not found: ${SERIES_FILE}" >&2
  exit 1
fi

APPLIED=0
while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
  line="${raw_line%%#*}"
  line="$(echo "${line}" | xargs || true)"
  [[ -z "${line}" ]] && continue

  patch_path="${PATCHES_DIR}/${line}"
  if [[ ! -f "${patch_path}" ]]; then
    echo "ERROR: Missing patch listed in 00-series: ${patch_path}" >&2
    exit 1
  fi

  if [[ "${CHECK_ONLY}" -eq 1 ]]; then
    echo "[CHECK] ${line}"
    git -C "${SRC_DIR}" apply --check "${patch_path}"
  else
    echo "[APPLY] ${line}"
    git -C "${SRC_DIR}" apply --whitespace=nowarn "${patch_path}"
  fi
  APPLIED=$((APPLIED + 1))
done < "${SERIES_FILE}"

echo "Done. Total patches processed: ${APPLIED} (check_only=${CHECK_ONLY})"
