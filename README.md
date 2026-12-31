# IfOnly · 后悔药 💊

> “如果 2016 年我拿 1 万块买了它，今天会有多少钱？”

IfOnly 是一个原生 SwiftUI iOS 趣味回测 App。它让用户选择一只股票、历史买入日和投入本金，立即看到另一条时间线里的资产、收益与回报率。项目由现有 React Web Demo 的产品思路重建，但代码、导航、图表和交互均为原生 iOS 实现。

<p align="center">
  <img src="docs/screenshots/home.png" alt="IfOnly 后悔药 iOS 首页" width="360">
</p>

> [!IMPORTANT]
> 本项目只用于历史数据演示、学习与娱乐，不构成投资建议。MVP 暂未处理复权、分红、税费、滑点、停牌和流动性约束，不能用于真实投资决策。

## 已实现

- SwiftUI 原生首页、股票搜索与详情导航
- Swift Charts 历史收盘价走势
- 任意历史日期 + 自定义本金的“如果当年”模拟
- 当前价值、收益、回报率和历史买入价即时计算
- 多只对比：同一天、同一笔钱的“后悔排行榜”
- 分享卡片：本地生成图片，标明行情截止日期
- 内置 8 个 A 股/指数、约 16,600 行离线行情
- 中文界面、深色模式、iPhone/iPad 与 Mac Catalyst 配置
- 原创 1024×1024 App Icon
- 纯 Swift 业务核心与跨平台单元测试
- macOS/Windows Git 协作规范和 GitHub Actions CI

## 技术栈

| 层 | 方案 |
|---|---|
| UI | SwiftUI（iOS 17+） |
| 图表 | Swift Charts |
| 状态 | SwiftUI 单向数据流 |
| 数据 | Bundle 内置 UTF-8 CSV |
| 核心测试 | XCTest |
| 工程管理 | XcodeGen 2.45.4+ |
| CI | GitHub Actions：Swift 核心测试、Windows 协作检查、iOS Simulator 构建 |

## 快速开始（macOS）

需要当前稳定版 Xcode、Xcode Command Line Tools 和 Homebrew。

```bash
git clone git@github.com:hguangshuai/ifonly.git
cd IfOnly
./scripts/setup-macos.sh
open IfOnly.xcodeproj
```

在 Xcode 中选择 `IfOnly` Scheme 和任意 iPhone Simulator，按 `⌘R` 运行。首次做真机调试时，在 Signing & Capabilities 选择自己的 Team。当前 Bundle ID 是 `com.hguangshuai.ifonly`；若它不属于你的 Apple Developer Team，请在 `project.yml` 中修改后重新生成工程。

也可以手动执行：

```bash
brew install xcodegen
xcodegen generate
swift test
```

`IfOnly.xcodeproj` 是生成物，不提交到 Git。团队只修改可审查、易合并的 [`project.yml`](project.yml)。

## Windows 如何参与

Apple 只允许在 macOS + Xcode 上编译和签名 iOS App；Windows 成员仍可完整参与 Git、文档、行情数据和纯业务逻辑开发。

```powershell
git config --global core.autocrlf true
./scripts/setup-windows.ps1
swift test   # 安装 Swift 6 后可运行
```

仓库的 `.gitattributes` 固定 Swift/YAML/CSV 为 LF，并忽略 Xcode 用户状态、构建缓存和签名文件，避免 Windows/macOS 换行与工程文件冲突。详见 [`CONTRIBUTING.md`](CONTRIBUTING.md)。

完整开发演示见 [`docs/LOCAL_DEVELOPMENT.md`](docs/LOCAL_DEVELOPMENT.md)，App Store 发布步骤见 [`docs/APP_STORE_RELEASE.md`](docs/APP_STORE_RELEASE.md)。

## 项目结构

```text
IfOnly/
├── App/
│   ├── Sources/                # App、Core、Features、设计系统和资源
│   └── Tests/                  # iOS Target 测试
├── CrossPlatformTests/         # macOS/Windows 可跑的核心测试
├── docs/ARCHITECTURE.md        # 架构与演进路线
├── scripts/                    # macOS / Windows 初始化脚本
├── .github/workflows/ci.yml    # 自动测试和模拟器构建
├── Package.swift               # 跨平台核心测试入口
└── project.yml                 # Xcode 工程唯一配置源
```

## 计算口径

MVP 使用最直观的等额份额模型：

```text
买入份额 = 投入本金 ÷ 历史收盘价
当前价值 = 买入份额 × 数据最新收盘价
收益 = 当前价值 − 投入本金
回报率 = 收益 ÷ 投入本金
```

日期如果不是交易日，App 会使用距离最近的交易日收盘价。行情当前来自 Web Demo 的离线 CSV，更新数据时必须保留列：`代码, 名称, 日期, 开盘价, 最高价, 最低价, 收盘价, 成交量`。

## 路线图

- [ ] 前/后复权、分红与手续费口径切换
- [ ] 定投、分批建仓、卖出和策略对比
- [ ] SwiftData 保存多个“平行宇宙”方案
- [x] 可分享的收益卡片
- [ ] “年度错过榜”
- [ ] 合规的行情服务端与数据更新时间提示
- [ ] VoiceOver、动态字体和完整本地化验收
- [ ] TestFlight 内测与隐私清单

## 分支与发布

- `main` 始终保持可构建；功能通过 Pull Request 合并。
- 推荐分支：`feature/...`、`fix/...`、`docs/...`。
- Tag 使用语义化版本，例如 `v0.1.0`。
- GitHub Actions 会在 PR 上运行 Swift 核心测试、Windows 协作检查和无签名 iOS Simulator 构建。

## 数据与隐私

当前版本完全离线，不需要账号，不上传用户输入，也不包含第三方分析 SDK。若未来接入行情 API 或云同步，应同步补充隐私清单、数据保留政策和 App Store 隐私披露。任何 API 密钥都必须存放在服务端或 CI Secret，禁止提交到仓库。

## License

目前仓库未附开源许可证，默认保留所有权利。在决定公开授权方式后，可选择 MIT（最宽松）或其他合适许可证。
