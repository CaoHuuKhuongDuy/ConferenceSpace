#!/usr/bin/env bash
# Đóng gói mã nguồn theo format nộp đề tài: MaDeTai_MaNguon.zip
set -euo pipefail

MA_DE_TAI="${MA_DE_TAI:-T826_DA_HTTT05}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT_DIR="${OUTPUT_DIR:-$REPO_ROOT/output}"
STAGING="$OUTPUT_DIR/${MA_DE_TAI}"
ZIP_FILE="$OUTPUT_DIR/${MA_DE_TAI}_MaNguon.zip"

RSYNC_EXCLUDES=(
  --exclude '.git'
  --exclude '.gitignore'
  --exclude '.cursor'
  --exclude '.codex'
  --exclude '.agent'
  --exclude '.tests'
  --exclude '.steerings'
  --exclude 'node_modules'
  --exclude '.next'
  --exclude 'dist'
  --exclude 'build'
  --exclude 'coverage'
  --exclude '.coverage'
  --exclude '__pycache__'
  --exclude '.pytest_cache'
  --exclude '.mypy_cache'
  --exclude '.ruff_cache'
  --exclude '.venv'
  --exclude 'venv'
  --exclude '*.pyc'
  --exclude '*.pyo'
  --exclude '.env'
  --exclude '.env.local'
  --exclude '.env.production'
  --exclude 'secret'
  --exclude 'error-logs'
  --exclude 'output'
  --exclude 'poster-*'
  --exclude 'chatbot-architecture'
  --exclude 'docs/plans'
  --exclude 'docs/report'
  --exclude 'benchmarks'
  --exclude 'bin'
  --exclude 'tmp'
  --exclude 'uploads'
  --exclude '.turbo'
  --exclude '*.app'
  --exclude '*.docx'
  --exclude '.DS_Store'
  --exclude 'Thumbs.db'
)

echo "==> Dọn staging: $STAGING"
rm -rf "$STAGING"
mkdir -p "$STAGING/src"

copy_tree() {
  local src="$1"
  local dest="$2"
  rsync -a "${RSYNC_EXCLUDES[@]}" "$src/" "$dest/"
}

echo "==> Copy mã nguồn..."
copy_tree "$REPO_ROOT/backend" "$STAGING/src/backend"
copy_tree "$REPO_ROOT/frontend" "$STAGING/src/frontend"
copy_tree "$REPO_ROOT/ai-service" "$STAGING/src/ai-service"
copy_tree "$REPO_ROOT/deployment" "$STAGING/src/deployment"
copy_tree "$REPO_ROOT/devtool" "$STAGING/src/devtool"
copy_tree "$REPO_ROOT/src/co_so_du_lieu" "$STAGING/src/co_so_du_lieu"

echo "==> Copy huong dan..."
cp "$REPO_ROOT/scripts/submission/HuongDanCaiDat.txt" "$STAGING/HuongDanCaiDat.txt"
cp "$REPO_ROOT/scripts/submission/HuongDanSuDung.txt" "$STAGING/HuongDanSuDung.txt"

echo "==> Tao file zip..."
rm -f "$ZIP_FILE"
(
  cd "$OUTPUT_DIR"
  zip -r -q "${MA_DE_TAI}_MaNguon.zip" "$MA_DE_TAI"
)

SIZE=$(du -sh "$ZIP_FILE" | cut -f1)
echo ""
echo "Hoan tat!"
echo "  Thu muc: $STAGING"
echo "  File zip: $ZIP_FILE ($SIZE)"
