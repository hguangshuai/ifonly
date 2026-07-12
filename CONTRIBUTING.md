# 参与开发

1. 从 `main` 拉出短生命周期分支：`feature/xxx`、`fix/xxx`、`docs/xxx`。
2. 修改 `project.yml` 或目录结构后，在 macOS 执行 `make generate`。
3. 提交前至少运行 `swift test`；涉及 UI 时再执行一次无签名模拟器构建。
4. Pull Request 写清楚：问题、改动、验证方式；界面改动附截图。
5. 不提交证书、Provisioning Profile、API Key、`.env`、DerivedData 或 Xcode 用户状态。

## Windows 协作者

Windows 不能运行 Xcode 或 iOS Simulator，但可以维护业务逻辑、CSV、文档、测试和 Git 工作流。推荐安装 Git、VS Code、官方 Swift 扩展与 Swift 6，然后运行：

```powershell
./scripts/setup-windows.ps1
swift test
```

