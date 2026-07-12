# 本地开发演示

## 0. 当前机器状态

这台 Mac 目前只有 Xcode Command Line Tools，没有完整 Xcode 和 iOS Simulator。因此 Swift 核心模块可以编译，但 App 界面必须先安装完整 Xcode 才能运行。

## 1. 安装开发环境

1. 从 Mac App Store 安装当前稳定版 Xcode。
2. 首次启动 Xcode，同意许可并等待 iOS Simulator Runtime 安装完成。
3. 在终端选择完整 Xcode：

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
xcodebuild -version
```

4. 安装 Homebrew 和 XcodeGen：

```bash
brew install xcodegen
```

## 2. 克隆并启动

```bash
git clone git@github.com:hguangshuai/ifonly.git
cd ifonly
./scripts/setup-macos.sh
open IfOnly.xcodeproj
```

在 Xcode 顶部选择 `IfOnly` Scheme，再选择一个 iPhone Simulator，例如 iPhone 16 Pro，按 `⌘R`。

## 3. 你会看到的界面

### 首页

- 顶部标题「后悔药」。
- 紫红渐变 Hero 卡片：“如果当年买了它…”
- 搜索框支持股票代码和中文名称。
- 股票列表展示名称、代码和离线数据最新收盘价。

### 模拟页

- Swift Charts 绘制历史收盘价曲线。
- 日期选择器决定历史买入日；非交易日自动取最近交易日。
- 输入或拖动本金金额。
- “平行宇宙账单”即时展示当前价值、收益、回报率和买入价。
- A 股习惯：正收益红色，负收益绿色。

主要入口：

- `App/Sources/Features/Home/HomeView.swift`
- `App/Sources/Features/Simulator/SimulatorView.swift`
- `App/Sources/Core/Models.swift`
- `App/Sources/Core/StockRepository.swift`

## 4. SwiftUI Preview

打开 `HomeView.swift` 或 `SimulatorView.swift` 后，可使用 Xcode 右侧 Canvas 做实时预览。目前源码没有写死 Preview 数据；建议下一步给两个页面添加专用 `PreviewStockRepository`，避免每次 Preview 都解析完整 CSV。

## 5. 日常开发循环

```bash
git pull --rebase
swift build --target IfOnlyCore
swift test
xcodegen generate
```

然后在 Xcode 执行：

- `⌘R`：运行 App。
- `⌘U`：运行 iOS 单元测试。
- `⌘B`：只构建。
- `⇧⌘K`：清理 Build Folder。

修改 `project.yml`、增加 Target 或更改文件结构后必须重新运行 `xcodegen generate`。普通 Swift 文件修改不需要重新生成工程。

## 6. 真机调试

1. 用 USB 或 Wi-Fi 连接 iPhone，在手机上开启 Developer Mode。
2. Xcode → Settings → Accounts 登录 Apple Account。
3. Target → Signing & Capabilities → Team 选择你的开发团队。
4. 确认 Bundle ID `com.hguangshuai.ifonly` 唯一且属于该团队。
5. 选择你的 iPhone，按 `⌘R`；首次运行需在手机上信任开发者。

免费 Apple Account 可用于有限期真机调试；TestFlight 和 App Store 发布需要 Apple Developer Program 会员。

## 7. Windows 协作边界

Windows 可以编辑 Swift、CSV、文档、测试和 GitHub PR，但不能运行 Xcode、iOS Simulator、签名或上传 App Store Build。界面验收需要 macOS 协作者或 GitHub macOS CI。

