# Shiori UI 组件开发规范

先读[仓库约定](../AGENTS.md)。本库提供 Shiori 全部可复用界面与交互，运行时只依赖 Flutter SDK。宿主接入要求见 [Shiori 界面开发规范](https://github.com/umbrae-lab/shiori/blob/main/docs/ui.zh-CN.md)。用[组件目录](../README.zh-CN.md)、[公开导出](../lib/shiori_ui.dart)和[离线示例](../example/lib/main.dart)查找已有能力。

## 开发顺序

1. 从一个具体用例开始。先找已经解决相同问题的组件和变体。已有 API 能表达需求时，在示例里演示组合方式。差异仅为密度、状态或插槽时，扩展原有控件并保留旧调用的默认行为。
2. 新组件放在 `lib/src/` 对应分类，以 `Nouveau` 为前缀。沿用已有 `Prism` 与 `Shiori` 系列的命名。私有实现用下划线，外部只从 `lib/shiori_ui.dart` 导入。补齐 DartDoc、公开导出、组件目录、运行示例、测试与变更日志。
3. 验证交互、视觉、文案与性能。在应用中联调后先提交、验证并推送组件库，再让宿主将依赖和锁文件固定在这个完整 Git 哈希。涉及破坏性变化时提供迁移步骤和兼容期。不要修改持久化枚举值的次序。

## 设计公开 API

组件从 `Theme.of(context).textTheme` 取得文字样式。`NouveauTypography` 在其上提供 `sectionHeading`、`groupHeading`、`itemTitle`、`inlineAction`、`metadataLabel`、`metadataValue` 和 `helpParagraph`。保留宿主指定的字体、基础字号和前景色。表单校验走 `NouveauFormMessage.error`，避免额外包一层重复读屏通知。

单个字符串用 `NouveauSelectableText`。跨段落选择时将 `NouveauSelectionArea` 放在文章外层，预览或需要排除的子控件可用 `enabled: false`。清除选区的回调值统一为 `null`。宿主不要记录用户选中的文字。

可粘贴的令牌输入使用 `NouveauTextField(sensitive: true, keyboardType: TextInputType.text)`。组件关闭自动填充、自动纠错和输入法个性化学习。Flutter 在 Android 上把禁用建议的文字框标记为可见密码，部分输入法会切换到无法粘贴的安全键盘。因此 Android 原生的可见输入框保留普通键盘建议。输入法能否遵循这些请求取决于系统。`sensitive` 不负责遮罩、清空值或安全存储，遮罩由 `obscureText` 控制，数据生命周期由宿主管理。

`PrismSegmentedPill` 和 `NouveauSelectablePill` 进入忙碌状态时传 `enabled: false`。禁用要覆盖换行布局、快捷键和无障碍操作，并验证按住期间变为禁用不会触发回调。`NouveauPosterCard` 的 `onSecondaryAction` 同时服务长按、右键、菜单键、Shift+F10 和读屏，传入本地化的 `secondaryActionLabel`，返回弹层的 Future，避免同时打开两层菜单。骨架和轮播共用 `NouveauPosterLayout.spotlightHeight`。

- 单一职责，按需要提供命名构造函数。`NouveauButton.variant` 表达操作层级，`NouveauChip.choice` 表达选择，`NouveauPage.settings` 表达阅读列宽。复用受控值及回调，避免大量相互矛盾的布尔参数。必需参数用 `required`。能常量构造的组件接受 `const` 和 `super.key`。
- 值由调用方持有。区分“没有选择”“已选择但选项失效”“不可用”“正在执行”。禁用时回调可以为 `null`，键盘和语义动作也要禁用。失效选择保留空态，禁止自行写回第一项。
- 列表和菜单使用稳定的键与真实 ID。切换语言、滚动、刷新、排序和窗口变化后保留选中项及焦点。异步菜单关闭时复核组件仍挂载，且目标选项仍存在、可用。外部传入的控制器或焦点节点由创建方释放。
- 展示数据不可变，业务动作通过回调传入。账号、网络请求、磁盘、播放后端、权限、站点数据结构和业务路由留在宿主。只为外观提供资源插槽与受控值。长列表接受构建器，进度更新仅重绘受影响区域。
- 默认标签和语义跟随当前语言。UI 文字提供简体中文和英文回退，调用方文案原样保留。DartDoc 说明默认值、单位、回调触发点、焦点与控制器归属，复杂组件附可复制代码。

## 视觉与可访问性

在 `buildNouveauTheme` 的主题范围内使用 `context.nouveau`、`context.nouveauMetrics` 和 `Theme.of(context).textTheme`。主题色、动效和几何令牌分别集中在 [theme](../lib/src/theme)。手写字标与书签图形使用 `ShioriWordmark` 和 `ShioriBookmark`。不要用桌面启动图标替代应用内标志。

| 检查项 | 可验收行为 |
| --- | --- |
| 明暗与对比度 | 四套 `BotanicalPalette` 各测浅深色。普通正文与背景对比度目标 4.5∶1，大字和关键图形 3∶1。选中、错误和成功不只依赖颜色。浮层覆盖真实图片后仍可读。 |
| 空间与字号 | 基于组件实际可用宽度布局。测 280 宽面板、320/390 宽手机、横屏和桌面，至少覆盖常规与两倍字体。菜单和主操作不能裁掉。短标题保留完整语义。 |
| 输入与反馈 | 触屏操作默认保留至少 48 逻辑像素的交互区域。支持 Tab、回车或空格、返回、鼠标与读屏。图标带标签，合并重复操作，不把禁用项报告为可点击。 |
| 动效与状态 | 尊重 `MediaQuery.disableAnimationsOf(context)`。可见的焦点与进度不能依赖动画。加载、空数据、失败、重试、失效选择、重复触发和卸载都要有用例。 |
| 内存与时序 | 控制器、监听、计时器和覆盖层按归属释放。列表按需构建，图片按目标尺寸解码。不要每帧重新测量整页或在 `build` 中启动副作用。 |

手势控件优先复用 Flutter 的原生焦点、输入、语义和选择机制。若必须自绘，补同等的键盘与语义操作。分享画布可以采用固定逻辑尺寸，同时提供遵循系统字号的可访问文字预览。预览与导出均需验证。

## 常用组合

下列片段使用 `package:flutter/material.dart` 和 `package:shiori_ui/shiori_ui.dart`。`example/lib/component_showcase.dart` 提供一条从表单编辑、输入校验到分享、撤销的完整流程。

```dart
final theme = buildNouveauTheme(
  BotanicalPalette.coralRose,
  Brightness.light,
  metrics: const NouveauMetrics(fieldRadius: 14),
);

Widget settings(bool enabled, ValueChanged<bool>? onChanged) {
  return NouveauPage.settings(
    appBar: const NouveauAppBar(title: Text('Preferences')),
    body: ListView(
      children: [
        NouveauSwitchTile(
          title: const Text('Show captions'),
          value: enabled,
          onChanged: onChanged,
        ),
      ],
    ),
  );
}
```

`NouveauRefreshIndicator` 合并同一刷新周期的重复请求。`onRefresh` 返回的 Future 代表刷新完成。无内容时也要保留拖动入口。列表内聚焦时支持 F5，传入 `shortcut: null` 可关闭快捷键。通过 `GlobalKey<NouveauRefreshIndicatorState>` 可以从工具栏调用 `show()`。

```dart
Widget refreshable(List<String> titles, Future<void> Function() reload) {
  return NouveauRefreshIndicator(
    onRefresh: reload,
    child: ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: titles.length,
      itemBuilder: (_, i) => NouveauListTile(title: Text(titles[i])),
    ),
  );
}
```

### 空态与滚动区域

- 纵向列表的标题、同步入口、提示卡等各自占用实际高度，末尾直接放 `NouveauCrestEmptyState.sliver`。有自定义提示栏或加载内容时用 `NouveauSliverRemainingSpace(child: ...)`。两者都以视口高度减去前置内容的滚动范围为最小高度，组内上下各保留至少 28 逻辑像素。避免嵌套滚动和依赖固有高度的测量，让包含 `LayoutBuilder` 的操作区也能使用。
- 在页面内部读取 `NouveauAdaptiveShell.bottomInsetOf(context)`，一次性传给 `bottomPadding`。侧栏、键盘和底部安全区发生变化时，导航壳负责更新遮挡量。外层已避让就使用 sliver 的默认值 0。普通列表或网格用 `NouveauAdaptiveShell.scrollPaddingOf(context)` 另留 24 逻辑像素。
- 剩余区域较矮且宽度充足时，徽记、文案和主操作会自动并排，附加操作仍在下一行。放大文字后恢复纵向阅读，让页面自然滚动，避免缩字、固定屏幕比例或裁掉操作。
- 辅助入口放进 `footer`，多个操作可用 `Wrap`。长主操作使用 `NouveauVineButton(maxLines: null, ...)` 完整换行。卡片内用普通构造并按需设 `bottomPadding: 0`，无界高度下随内容自然收缩。
- 验证页头高度变化、超长页头、窄屏双倍字号和横屏。检查主操作和辅助入口可滚动到无遮挡区域，仍可下拉刷新和使用键盘。交互示例见[书签匣的空态与骨架](../example/lib/main.dart)。

### 排序与反馈

拖动排序使用 `NouveauReorderableList` 和带唯一键的 `NouveauReorderableRow`。`onMove(from, to)` 中的目标下标是移动后的最终位置，调用方可以执行 `items.insert(to, items.removeAt(from))`。手柄与上下移动按钮共享同一操作。

`showNouveauToast` 用于可消失的结果提示。提示覆盖层随主题变化，含行动的提示留出操作时间。错误需要持续显示时使用 `NouveauFormMessage.error` 或 `NouveauNoticeBanner`。回调中的异步判断、是否可撤销和最终内容由宿主提供。

```dart
void removed(BuildContext context, VoidCallback undo) {
  showNouveauToast(
    context,
    'Removed',
    tone: NouveauToastTone.success,
    action: (label: 'Undo', onTap: undo),
  );
}
```

## 交付前验证

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze --no-pub
flutter test --no-pub
(cd example && flutter pub get && flutter analyze --no-pub && flutter test --no-pub)
dart doc --validate-links
```

[持续集成](../.github/workflows/ui.yml)覆盖组件库和示例。测试从公开入口导入，验证用户可观察的行为。需要时检查语义树、可点区域、换行和导出边缘。不要只检查私有实现类或单一截图。用虚构文案与可公开资源，标注尺寸、主题、字号及模拟数据范围。临时采集工具与真实用户数据均不提交。
