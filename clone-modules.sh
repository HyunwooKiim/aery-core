#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

clone_or_update() {
  local repo_url="$1"
  local dir_name="$2"
  if [ -d "$ROOT_DIR/$dir_name/.git" ]; then
    echo "[update] $dir_name"
    git -C "$ROOT_DIR/$dir_name" pull --ff-only
  elif [ -d "$ROOT_DIR/$dir_name" ]; then
    echo "[skip] $dir_name exists (not a git repo)"
  else
    echo "[clone] $dir_name"
    git clone "$repo_url" "$ROOT_DIR/$dir_name"
  fi
}

clone_or_update "https://github.com/HyunwooKiim/aery-ai.git" "aery-ai"
clone_or_update "https://github.com/HyunwooKiim/aery-aggregator-server.git" "aery-aggregator-server"
clone_or_update "https://github.com/HyunwooKiim/aery-grpc-server.git" "aery-grpc-server"
clone_or_update "https://github.com/HyunwooKiim/aery-frontend.git" "aery-frontend"

echo "Done."
