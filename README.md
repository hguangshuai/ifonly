# IfOnly · 后悔药 💊

> “如果 2016 年我拿 1 万块买了它，今天会有多少钱？”

IfOnly 是一个原生 SwiftUI iOS 趣味回测 App。它让用户选择一只股票、历史买入日和投入本金，立即看到另一条时间线里的资产、收益与回报率。项目由现有 React Web Demo 的产品思路重建，但代码、导航、图表和交互均为原生 iOS 实现。

<p align="center">
  <img src="docs/screenshots/home.png" alt="IfOnly 后悔药 iOS 首页" width="360">
</p>

> [!IMPORTANT]
> 本项目只用于历史数据演示、学习与娱乐，不构成投资建议。MVP 使用前复权日线，但尚未单独建模现金分红、税费、滑点、停牌和流动性约束，不能用于真实投资决策。

## 已实现

- SwiftUI 原生首页、按六位代码查询 A 股与详情导航
- Swift Charts 历史收盘价走势
- 任意历史日期 + 自定义本金的“如果当年”模拟
- 当前价值、收益、回报率和历史买入价即时计算
- FastAPI 行情代理与 AKShare 多数据源 fallback，不再打包历史 CSV
- 行情加载、错误提示、重试和 URL 缓存状态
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
| 数据 | FastAPI + AKShare（新浪优先，东方财富 fallback） |
| 核心测试 | XCTest |
| 工程管理 | XcodeGen 2.45.4+ |
| CI | GitHub Actions：Swift 核心测试、Windows 协作检查、iOS Simulator 构建 |

## 快速开始（macOS）

需要当前稳定版 Xcode、Xcode Command Line Tools 和 Python 3.9+。Homebrew 可选；没有 Homebrew 时，安装脚本会从 XcodeGen 官方仓库构建命令行工具。

```bash
git clone git@github.com:hguangshuai/ifonly.git
cd IfOnly
./scripts/setup-macos.sh
make server-run
```

保持行情服务终端运行，再打开一个终端：

```bash
open IfOnly.xcodeproj
```

在 Xcode 中选择 `IfOnly` Scheme 和任意 iPhone Simulator，按 `⌘R` 运行。首次做真机调试时，在 Signing & Capabilities 选择自己的 Team。当前 Bundle ID 是 `com.hguangshuai.ifonly`；若它不属于你的 Apple Developer Team，请在 `project.yml` 中修改后重新生成工程。

也可以手动执行：

```bash
make server-setup
make server-test
$HOME/.local/bin/xcodegen generate  # 或 PATH 中的 xcodegen
swift test
```

`IfOnly.xcodeproj` 是生成物，不提交到 Git。团队只修改可审查、易合并的 [`project.yml`](project.yml)。

## Windows 如何参与

Apple 只允许在 macOS + Xcode 上编译和签名 iOS App；Windows 成员仍可完整参与 Git、文档、Python 行情服务和纯业务逻辑开发。

```powershell
git config --global core.autocrlf true
./scripts/setup-windows.ps1
swift test   # 安装 Swift 6 后可运行
python -m pytest server/tests   # 安装 server/requirements-test.txt 后可运行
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
├── server/                     # FastAPI 行情代理、AKShare Provider 和测试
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

日期如果不是交易日，App 会使用距离最近的交易日收盘价。App 默认请求前复权日线，以降低送股、拆股等公司行动对长期价格比较的扭曲；接口响应同时标注 `adjustment`、`source` 和 `as_of`，方便界面解释数据口径。

本地 API 默认地址为 `http://127.0.0.1:8000`。需要切换测试服务器时，在 Xcode Scheme 的环境变量设置 `IFONLY_API_BASE_URL`。真机调试不能使用 Mac 的 `127.0.0.1`，应改为同一局域网中的 Mac IP。

## 路线图

- [x] 在线 A 股日线、前复权默认口径与数据源提示
- [ ] 前/后复权切换、现金分红与手续费口径
- [ ] 定投、分批建仓、卖出和策略对比
- [ ] SwiftData 保存多个“平行宇宙”方案
- [ ] 可分享的收益卡片与“年度错过榜”
- [ ] 部署并接入具备正式授权的生产行情服务
- [ ] VoiceOver、动态字体和完整本地化验收
- [ ] TestFlight 内测与隐私清单

## 分支与发布

- `main` 始终保持可构建；功能通过 Pull Request 合并。
- 推荐分支：`feature/...`、`fix/...`、`docs/...`。
- Tag 使用语义化版本，例如 `v0.1.0`。
- GitHub Actions 会在 PR 上运行 Swift 核心测试、Windows 协作检查和无签名 iOS Simulator 构建。

## 数据与隐私

当前版本不需要账号，也不包含第三方分析 SDK。用户输入的股票代码会发送给配置的 IfOnly 行情 API；本地 Demo 不做日志持久化。正式部署或加入分析、云同步后，必须同步补充隐私清单、数据保留政策和 App Store 隐私披露。任何 API 密钥都必须存放在服务端或 CI Secret，禁止提交到仓库。

## License

目前仓库未附开源许可证，默认保留所有权利。在决定公开授权方式后，可选择 MIT（最宽松）或其他合适许可证。
