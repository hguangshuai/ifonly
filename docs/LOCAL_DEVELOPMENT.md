# 本地开发与在线 Demo

## 1. 环境

- macOS：当前稳定版 Xcode、iOS Simulator、Python 3.9+。
- Windows：Python 3.9+ 可完整开发行情 API；安装 Swift 6 后也可运行核心测试。
- XcodeGen 2.45.4+：`scripts/setup-macos.sh` 会通过 Homebrew 或官方源码安装。

## 2. 一键初始化（macOS）

```bash
git clone git@github.com:hguangshuai/ifonly.git
cd ifonly
./scripts/setup-macos.sh
```

脚本会生成 `.venv`、安装 FastAPI/AKShare/测试依赖，并从 `project.yml` 生成 Xcode 工程。`.venv`、构建缓存和工程生成物均不会提交到 Git。

## 3. 启动 Demo

终端 A 启动本地行情服务：

```bash
make server-run
```

可以先验证：

```bash
curl http://127.0.0.1:8000/health
curl 'http://127.0.0.1:8000/v1/stocks/600519/history?start=20240101&adjust=qfq'
```

终端 B 打开项目：

```bash
open IfOnly.xcodeproj
```

在 Xcode 顶部选择 `IfOnly` Scheme 和任意 iPhone Simulator，按 `⌘R`。首页会自动加载 `600519`；也可以输入其他六位 A 股代码。第一次整理多年行情通常需要数秒。

如果 Xcode 环境不是从默认地址访问 API，在 Scheme → Run → Arguments → Environment Variables 添加：

```text
IFONLY_API_BASE_URL=http://你的服务地址:8000
```

真机中的 `127.0.0.1` 指向 iPhone 自己。真机调试时使用 Mac 的局域网 IP，并允许防火墙入站连接。

## 4. 日常测试

```bash
swift test
make server-test
xcodegen generate
xcodebuild -project IfOnly.xcodeproj -scheme IfOnly \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

自动测试使用 Stub/固定 JSON，不请求真实行情网站。真实数据源测试属于 Demo/集成检查，因为上游限流或维护不代表代码存在 bug。

## 5. 界面说明

- 首页输入六位代码，显示加载、错误、重试和已加载股票卡片。
- 服务端自动补齐 `.SH`、`.SZ` 或 `.BJ`。
- 模拟页绘制前复权历史曲线，非交易日选择最近交易日。
- 当前价值、收益、回报率随本金和日期即时变化。

## 6. 真机签名

1. Xcode → Settings → Accounts 登录 Apple Account。
2. Target → Signing & Capabilities → Team 选择开发团队。
3. 确认 Bundle ID `com.hguangshuai.ifonly` 属于该团队。
4. iPhone 开启 Developer Mode，选择设备后按 `⌘R`。

免费 Apple Account 可用于有限期真机调试；TestFlight 和 App Store 发布需要 Apple Developer Program 会员。

## 7. Windows 协作边界

Windows 可以开发和测试 `server/`、编辑 Swift/文档、运行 Git 和提交 PR，但不能运行 Xcode、iOS Simulator、签名或上传 App Store Build。界面验收需要 macOS。
