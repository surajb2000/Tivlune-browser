#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${REPO_ROOT}/reference/kiwi-src.next"
REPO_URL="https://github.com/kiwibrowser/src.next.git"

mkdir -p "${REPO_ROOT}/reference"

if [[ -d "${TARGET_DIR}/.git" ]]; then
  echo "Reference clone already exists at ${TARGET_DIR}"
  git -C "${TARGET_DIR}" status -s
  git -C "${TARGET_DIR}" log -1 --oneline
  exit 0
fi

echo "Fetching shallow reference clone of ${REPO_URL} into ${TARGET_DIR} ..."
git clone --depth 1 --single-branch "${REPO_URL}" "${TARGET_DIR}"
echo "Done:"
git -C "${TARGET_DIR}" log -1 --oneline
