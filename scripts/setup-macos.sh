#!/usr/bin/env bash
set -euo pipefail

XCODEGEN="$(command -v xcodegen || true)"
if [[ -z "$XCODEGEN" && -x "$HOME/.local/bin/xcodegen" ]]; then
  XCODEGEN="$HOME/.local/bin/xcodegen"
fi

if [[ -z "$XCODEGEN" ]]; then
  if command -v brew >/dev/null 2>&1; then
    brew install xcodegen
    XCODEGEN="$(command -v xcodegen)"
  else
    echo "未找到 Homebrew，正在从 XcodeGen 2.45.4 官方源码构建…"
    TOOL_DIR="$(mktemp -d)"
    git clone --depth 1 --branch 2.45.4 https://github.com/yonaskolb/XcodeGen.git "$TOOL_DIR/XcodeGen"
    swift build -c release --package-path "$TOOL_DIR/XcodeGen"
    mkdir -p "$HOME/.local/bin"
    install -m 755 "$TOOL_DIR/XcodeGen/.build/release/xcodegen" "$HOME/.local/bin/xcodegen"
    XCODEGEN="$HOME/.local/bin/xcodegen"
  fi
fi

python3 -m venv .venv
.venv/bin/python -m pip install --upgrade pip
.venv/bin/python -m pip install -r server/requirements-dev.txt
"$XCODEGEN" generate
echo "完成。先执行 make server-run，再执行 open IfOnly.xcodeproj"
