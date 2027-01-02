# Shiori UI 仓库工作约定

This Flutter package owns Shiori’s reusable UI. Read the [component standards](doc/components.zh-CN.md). Keep the public API, example, tests and documentation in sync. Runtime dependencies are limited to the Flutter SDK.

本仓库是 [Shiori](https://github.com/umbrae-lab/shiori) 的 Flutter 组件库。界面控件及其交互、样式和适配统一在这里维护。先查 [组件目录](README.zh-CN.md) 和 [组件开发规范](doc/components.zh-CN.md)。

- 先复用现有控件和主题。风格相同的需求优先扩展可选参数或命名构造函数，保持已有调用可用。新组件需要稳定的公开名称、DartDoc、可运行的用法和测试，从 `lib/shiori_ui.dart` 导出。
- 组件使用受控值、回调、插槽和不可变的展示数据。保持运行时依赖为 Flutter SDK。账号、播放、网络授权、磁盘、站点模型、资源路径绑定、路由决策和业务文案留在宿主。示例只用虚构数据。
- 通过主题语义色、尺寸、文字样式和动效令牌实现视觉。组件内部使用 Flutter 原生控件保留默认输入、焦点和读屏行为。不要给近似外观再复制一套实现，也不要直接导入宿主。
- 空白、失败和未登录提示作为一组在页头与可见底边之间居中。列表末尾优先用 `NouveauCrestEmptyState.sliver`，自定义内容用 `NouveauSliverRemainingSpace`。用 `NouveauAdaptiveShell.bottomInsetOf(context)` 避开悬浮导航和安全区。检查短横屏首屏可点、大字号可滚动、键盘弹起后操作可达。
- 交付前检查中英文、四套调色板的浅深模式、窄屏、横屏、大字号、键盘、读屏、减弱动效和空数据。外部异步回调返回前确认组件仍挂载、选项仍有效，避免过期操作。
- 将示例、文档、测试和改动放在一起提交。组件库先通过检查并推送，再由宿主锁定完整提交哈希和验证。不要把本机路径留在宿主依赖里。

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze --no-pub
flutter test --no-pub
(cd example && flutter pub get && flutter analyze --no-pub && flutter test --no-pub)
dart doc --validate-links
```
