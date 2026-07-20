# 架构说明

IfOnly 采用 feature-first SwiftUI 客户端和轻量 Python 行情代理。第三方行情实现只存在于服务端，iOS 不保存供应商密钥，也不直接依赖网页字段。

```text
App/Sources
├── App                 # App 入口与全局导航
├── Core                # 模型、在线 API、代码标准化、计算器、仓库
├── DesignSystem        # 颜色与格式化
├── Features
│   ├── Home            # 股票搜索和列表
│   └── Simulator       # 历史图表与“如果当年”计算器
└── Resources           # App Icon、Accent Color、隐私清单

server
├── app/main.py         # FastAPI 路由、参数校验与 HTTP 缓存
├── app/provider.py     # 可替换 Provider；当前使用 AKShare
├── app/models.py       # 稳定的响应契约
└── tests               # 不访问真实网站的接口与代码测试
```

## 数据流

1. 首页把六位 A 股代码交给 `StockRepository`。
2. `MarketDataAPI` 标准化交易所后缀并请求 `/v1/stocks/{symbol}/history`。
3. FastAPI Provider 优先通过 AKShare 新浪日线取数，失败时尝试东方财富接口。
4. 服务端把不同上游字段映射为稳定 JSON；iOS 解码、排序并缓存响应。
5. 模拟页把本金、历史前复权价和最新前复权价交给纯函数 `InvestmentCalculator`。
6. 结果即时映射成当前价值、浮盈亏和回报率。

业务核心同时由 `Package.swift` 暴露为 `IfOnlyCore`，从而让 macOS/Windows 的 CI 都能测试不依赖 UI 的逻辑。Python API 测试注入 Stub Provider，不把第三方网站的可用性当成单元测试结果。iOS 工程由 `project.yml` 生成，避免多人手工合并易冲突的 `project.pbxproj`。

## 下一阶段建议

- 部署生产 API，并把 AKShare 原型 Provider 替换为具备再分发授权的数据源。
- 增加前复权/后复权与现金分红选项。
- 支持定投、分批买卖和交易成本。
- 使用 SwiftData 保存本地方案；再评估 CloudKit 同步。
- 增加分享卡片和“错过榜”，强化趣味传播。
- 在同一行情契约上增加策略回测，再评估轻量 ML 推理；真实自动下单不属于当前范围。
