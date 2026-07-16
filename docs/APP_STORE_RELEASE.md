# App Store 上线手册

以下是 IfOnly 从当前 MVP 到正式上线的推荐顺序。Apple 的要求会更新，正式提交前请再核对 App Store Connect 的即时提示。

## 1. 账号与身份

1. 使用开启双重认证的 Apple Account 加入 Apple Developer Program。
2. 个人账号会显示个人法定姓名作为 Seller；公司账号需要合法实体、D‑U‑N‑S Number、企业域名邮箱和公开网站。
3. 年费通常为 99 美元，具体以所在地区结算页面为准。

## 2. 上架前必须补齐的产品工作

- 安装完整 Xcode，在多个 iPhone/iPad 尺寸和深浅色模式下测试。
- 明确行情数据来源、授权范围、更新时间和复权口径。
- 在 App 内显著保留“仅供学习娱乐，不构成投资建议”。
- 增加“关于/数据说明/隐私政策”入口。
- 检查日期边界、空数据、大金额、动态字体、VoiceOver 和离线启动。
- 解决所有崩溃、布局截断和审核阻断问题。

金融主题尤其要避免暗示保证收益、实时准确或提供个性化投资建议。当前产品定位应保持为历史数据计算器和教育娱乐工具。

## 3. 标识、签名与版本

1. 在 Apple Developer → Certificates, Identifiers & Profiles 注册 App ID：`com.hguangshuai.ifonly`。
2. 在 `project.yml` 填入正确的 `DEVELOPMENT_TEAM`，保持 Automatic Signing。
3. App Store Connect 新建 App，Bundle ID 必须与工程完全一致；上传首个 Build 后不能随意更换。
4. `MARKETING_VERSION` 是用户看到的版本，例如 `1.0.0`；`CURRENT_PROJECT_VERSION` 是每次上传都必须递增的 Build Number。

## 4. App Store Connect 元数据

准备以下内容：

- 名称：后悔药（不超过 30 字符）。
- 副标题建议：`如果当年买了它`。
- 分类建议：Finance；也可评估 Education。
- 中文描述、关键词、支持网址、营销网址。
- 隐私政策公开 HTTPS URL；可先把 `docs/PRIVACY_POLICY.md` 发布到网站或 GitHub Pages。
- 内容版权、年龄分级、出口合规问卷。
- 审核联系方式和 Review Notes，解释行情来自只读历史数据 API、无需登录且不支持真实交易。
- iPhone/iPad 截图；如果 UI 相同，Apple 允许提交要求中的最高分辨率截图后自动缩放。

## 5. 隐私申报

当前版本不登录，也没有分析或广告 SDK；但会把股票代码发送给 IfOnly 行情 API。应根据生产服务是否保留访问日志、IP 地址和查询记录如实填写 App Privacy，不能再按“完全离线”申报。仓库中的 `PrivacyInfo.xcprivacy` 当前只声明没有 Required Reason API，不能代替 App Store Connect 的隐私问卷。

仍须提供可公开访问的隐私政策 URL。生产 API 的日志内容、保留期限、供应商和删除方式必须与隐私政策一致。以后加入 CloudKit、崩溃统计、广告或分析 SDK 后，必须同时更新隐私政策、Privacy Manifest 和 App Store Connect 的 Privacy Nutrition Label。

## 6. Archive 与上传

1. 拉取干净的 `main`，确认 CI 通过。
2. 更新版本和 Build Number，执行 `xcodegen generate`。
3. Xcode 选择 `Any iOS Device (arm64)`。
4. 菜单 Product → Archive。
5. Organizer → Distribute App → App Store Connect → Upload。
6. 等待 App Store Connect 处理完成；处理后的 Build 才会出现在 TestFlight 和版本页面。

Apple 当前要求 iOS App 使用 Xcode 16 或更新版本构建后上传；建议始终使用当前稳定版 Xcode。

## 7. 先走 TestFlight

1. 添加内部测试员，完成主流程、边界和真实设备测试。
2. 外部测试员通常需要 Beta App Review。
3. 收集崩溃、截图、机型、iOS 版本和复现步骤。
4. 修复后递增 Build Number，重新 Archive/Upload。

至少验证：首次启动、多个沪深北股票代码、无效/退市代码、最早/最晚日期、周末日期、1 千至 100 万本金、横竖屏、深色模式、API 超时、无网状态和 iPad。

## 8. 提交审核与发布

1. 在版本页面选择已经处理完成的 Build。
2. 补齐所有必填元数据、截图、隐私和审核信息。
3. 点击 Add for Review，把版本加入草稿 Submission。
4. 在 App Review 页面点击 Submit for Review。
5. 选择审核通过后手动发布、自动发布或分阶段发布。
6. 如果出现 Unresolved Issues，在 Resolution Center 回复，修复后重新提交；不要只上传新 Build 而不解释审核问题。

## 9. 推荐的 1.0 上线门槛

- [ ] 完整 Xcode 本地构建和 iOS 单元测试通过
- [ ] GitHub Actions 全绿
- [ ] 至少两台真机和一台 iPad 验收
- [ ] 无崩溃、无明显布局和可访问性问题
- [ ] 数据来源与免责声明明确
- [ ] 隐私政策已公开且链接有效
- [ ] App Icon、截图、描述和支持页面齐全
- [ ] TestFlight 内测完成
- [ ] Version `1.0.0`，Build Number 唯一
