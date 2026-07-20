$ErrorActionPreference = "Stop"

Write-Host "IfOnly 的 iOS App 必须在 macOS + Xcode 上构建。"
Write-Host "Windows 可用于 Git 协作、开发 Python 行情 API、编辑 Swift/Markdown，以及安装 Swift 后运行：swift test"
Write-Host "行情 API：py -m venv .venv；.venv\\Scripts\\pip install -r server\\requirements-dev.txt"
Write-Host "建议编辑器：VS Code + Swift 扩展；请勿提交 .build 或本机 IDE 状态。"
