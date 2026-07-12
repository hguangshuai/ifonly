# 架构说明

IfOnly 采用轻量的 feature-first SwiftUI 结构，MVP 不引入第三方运行时依赖。

```text
App/Sources
├── App                 # App 入口与全局导航
├── Core                # 模型、CSV 解析、计算器、仓库
├── DesignSystem        # 颜色与格式化
├── Features
│   ├── Home            # 股票搜索和列表
│   └── Simulator       # 历史图表与“如果当年”计算器
└── Resources           # App Icon、Accent Color、离线行情 CSV
```

## 数据流

1. `StockRepository` 从 App Bundle 加载 `stocks.csv`。
2. 首页按代码或中文名称过滤 `Stock`。
3. 模拟页把本金、历史买入价和最新价交给纯函数 `InvestmentCalculator`。
4. 结果即时映射成当前价值、浮盈亏和回报率。

业务核心同时由 `Package.swift` 暴露为 `IfOnlyCore`，从而让 macOS/Windows 的 CI 都能测试不依赖 UI 的逻辑。iOS 工程由 `project.yml` 生成，避免多人手工合并易冲突的 `project.pbxproj`。

## 下一阶段建议

- 引入前复权/后复权与现金分红选项。
- 支持定投、分批买卖和交易成本。
- 使用 SwiftData 保存本地方案；再评估 CloudKit 同步。
- 增加分享卡片和“错过榜”，强化趣味传播。
- 行情 API 必须通过服务端代理，密钥不可放进 App。

