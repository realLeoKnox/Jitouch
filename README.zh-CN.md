# Jitouch Modern

[English](README.md) · **简体中文**

**面向 Apple Silicon 和新版 macOS 的 Jitouch。** 为 MacBook 触控板、Magic Trackpad 和 Magic Mouse 增加多点触控手势，例如切换标签页、关闭窗口、左右分屏及切换窗口。

> **非官方社区 Fork。** 本项目基于 [JitouchApp/Jitouch](https://github.com/JitouchApp/Jitouch) 和 [kitjub/Jitouch（Jitouch Modern）](https://github.com/kitjub/Jitouch)，由 [Leo Knox](https://github.com/realLeoKnox) 继续适配和维护。未获得原作者的官方背书。

![Jitouch Modern 触控板设置](docs/images/settings-trackpad.png)

## 继承自 Jitouch Modern 的功能

上游在保留原始手势识别引擎和旧版配置的基础上重构了应用。以下功能由上游提供，并非本 Fork 新增：

- **Apple Silicon 原生应用**：菜单栏应用替代旧版系统偏好设置面板。
- **现代设置界面**：按应用分组管理、启用、搜索及编辑手势。
- **切换到上一个窗口**：可在同一应用的多个窗口间切换。
- **原生三指拖移保护**：可选保护 macOS 三指拖移，同时保留三指轻点。
- **可靠性修复**：事件监听恢复、模拟鼠标按键释放、避免重启后重复触发、唤醒恢复。
- **配置兼容**：沿用旧版 Jitouch 的用户配置。
- **紧急暂停**：按 ⌃⌥⌘⎋ 暂停全部手势。

上游曾在 macOS 26、M1 Pro MacBook Pro 上验证。应用声明最低部署目标为 macOS 13，但并不代表本 Fork 已验证所有 macOS 版本或触控板型号。

![手势配置编辑器](docs/images/settings-editor.png)

## 本 Fork 的改动（v2.84.2）

本轮重点是新版 macOS 兼容性、可诊断性和使用体验。保留原版手势识别逻辑、历史默认阈值、手势与动作标识，以及 `com.jitouch.Jitouch` 配置域。

- **修复 M3 / macOS 27.3.1 手势完全无响应。** 实机诊断表明，触控板能够提供有效的多指数据，但识别器没有进入全局与触控板手势启用条件。旧引擎直接读取磁盘 plist，而现代 UI 使用 CFPreferences。新版统一使用同一配置域，只补齐缺失的历史默认项，并在输入回调开始前初始化引擎。现有自定义映射、明确的关闭状态、空映射和版本字段均保留。尚未证实此问题由 macOS 特定版本直接引起。
- **输入恢复与诊断。** 改善设备启动状态、family 110 触控板识别、私有框架符号检测、事件监听重试及设备生命周期处理。新增诊断面板，区分权限、设备和引擎状态、原始帧、过滤、识别及动作执行状态。复制诊断仅导出本地汇总计数和状态，不包含触点坐标、触点 ID、键盘内容、窗口标题或设备标识符。
- **原生本地化。** 支持简体中文（zh-Hans）、繁体中文（zh-Hant）和英文，每种语言均包含 320 个对应的本地化键。翻译不改变实际存储的手势和动作标识。
- **手势动画预览。** 将原版 Jitouch 的手部动画嵌入配置编辑器，支持左右手镜像和“减少动态效果”，不会生成实际输入事件。
- **自动化回归测试。** 两套 macOS ARM64 构建、签名验证及回归测试，覆盖配置初始化、识别诊断、本地化和动画预览。

### 实际验证情况（2026-12-28）

| 环境 | 验证方式 | 结果 |
| --- | --- | --- |
| MacBook Air，Apple M3，macOS 27.3.1（26C91） | 维护者实机测试 v2.84.2 | **通过**：确认候选版本可用并批准发布。 |
| GitHub Actions ARM64，macOS 27.0.1（26A434），Xcode 27.1 | 构建、临时签名验证、自动化回归 | **通过** |
| GitHub Actions ARM64，macOS 26.7.3（25G342），Xcode 26.6 | 构建、临时签名验证、自动化回归 | **通过** |

每套 CI 通过 **345 项断言**（其中 36 项引擎配置断言）、93 种手势动画预览覆盖测试，以及 320 个本地化键 × 3 种语言。
[验证记录](https://github.com/realLeoKnox/Jitouch/actions/runs/52285815621) 对应提交 [e4fd8d7](https://github.com/realLeoKnox/Jitouch/commit/e4fd8d7f1fc4a6e88f0d00dbec184cca0232bc99)。

CI 虚拟机没有实体触控板，自动化结果不等于实机手势验收。维护者的实机测试确认所报告的 M3 问题已解决，但没有对所有手势、外接设备、睡眠唤醒场景及旧版 macOS 进行穷尽验证。

MultitouchSupport 是 Apple 私有框架，未来系统升级可能带来新的兼容性问题。参见[诊断与验收文档](docs/MACOS27-DIAGNOSTICS.md)和[发布说明](docs/releases/v2.84.2.md)。Fork 相关问题请在[本仓库 Issues](https://github.com/realLeoKnox/Jitouch/issues)反馈。

## 安装

1. 从[最新 Release](https://github.com/realLeoKnox/Jitouch/releases/latest) 下载 `Jitouch-Modern-…-arm64.zip`，可使用附带的 SHA256SUMS.txt 校验。
2. 退出旧版 Jitouch，解压并将 **Jitouch Modern** 拖入“应用程序”文件夹。
3. 本版本使用临时签名（ad-hoc），未使用 Apple Developer ID 签名或 Apple 公证。如果 macOS 阻止打开，确认下载来自本仓库并校验文件后，在“系统设置 → 隐私与安全性”选择“仍要打开”，按系统提示进行确认。
4. 在“系统设置 → 隐私与安全性”中授予 Jitouch Modern **辅助功能**和**输入监控**权限，如需要，在应用中点击“重试”。
5. 如需登录时自动启动，在“通用”设置中开启“登录时打开”。

旧版与新版不要同时运行，以免手势重复触发。升级时不需要删除已有配置。

## 卸载

通过菜单栏退出 Jitouch Modern，再将应用移到废纸篓。用户手势配置位于 `~/Library/Preferences/com.jitouch.Jitouch.plist`，卸载应用后仍保留；只有确定不再需要旧配置时才删除。

## 从源码构建

在 Apple Silicon Mac 上安装 Apple Command Line Tools（`xcode-select --install`），无需安装完整 Xcode：

```sh
make            # 构建 build/Jitouch Modern.app
make test       # 执行自动化测试
make verify     # 验证已构建应用
make install    # 安装到 ~/Applications 并登录时启动
make release    # 构建 Release ZIP
```

详见 [BUILDING-CLT.md](BUILDING-CLT.md) 和 [MODERNIZATION.md](MODERNIZATION.md)。

## 署名与许可证

Jitouch 由 Supasorn Suwajanakorn 和 Sukolsak Sakshuwong（[jitouch.com](https://www.jitouch.com/)）创建，之后由 Aaron Kollasch 维护。本 Fork 在 kitjub 的 Jitouch Modern 基础上继续开发。

Copyright (c) Supasorn Suwajanakorn and Sukolsak Sakshuwong. All rights reserved.

Modified work copyright (c) Aaron Kollasch. All rights reserved.

Modified work copyright (c) 2026 kitjub.

Modified work copyright (c) 2026 Leo Knox.

本 Fork 沿用 [GNU General Public License v3.0](LICENSE)。发布时提供对应源码和构建说明，保留上游版权、许可证文本及修改说明。
