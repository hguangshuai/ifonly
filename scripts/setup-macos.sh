#!/usr/bin/env bash
set -euo pipefail

if ! command -v xcodegen >/dev/null 2>&1; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "未找到 Homebrew。请先安装：https://brew.sh"
    exit 1
  fi
  brew install xcodegen
fi

xcodegen generate
echo "完成。请执行：open IfOnly.xcodeproj"

