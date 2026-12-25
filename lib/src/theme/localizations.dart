import 'package:flutter/widgets.dart';

/// Built-in localized copy used across Shiori UI components.
@immutable
class ShioriLocalizations {
  const ShioriLocalizations({
    required this.close,
    required this.cancel,
    required this.confirm,
    required this.search,
    required this.clear,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.loading,
    required this.copy,
    required this.copied,
    required this.menu,
    required this.back,
    required this.more,
    required this.expand,
    required this.collapse,
    required this.newBadge,
    required this.dialogTitle,
  });

  /// Default English strings.
  factory ShioriLocalizations.en() {
    return const ShioriLocalizations(
      close: 'Close',
      cancel: 'Cancel',
      confirm: 'Confirm',
      search: 'Search',
      clear: 'Clear',
      emptyTitle: 'Nothing Pressed Here Yet',
      emptyMessage: 'There are no items to display at the moment.',
      loading: 'Loading...',
      copy: 'Copy',
      copied: 'Copied',
      menu: 'Menu',
      back: 'Back',
      more: 'More',
      expand: 'Expand',
      collapse: 'Collapse',
      newBadge: 'New',
      dialogTitle: 'Notice',
    );
  }

  /// Built-in Simplified Chinese strings.
  factory ShioriLocalizations.zh() {
    return const ShioriLocalizations(
      close: '关闭',
      cancel: '取消',
      confirm: '确认',
      search: '搜索',
      clear: '清除',
      emptyTitle: '此处尚无内容',
      emptyMessage: '暂时没有可展示的项目。',
      loading: '加载中…',
      copy: '复制',
      copied: '已复制',
      menu: '菜单',
      back: '返回',
      more: '更多',
      expand: '展开',
      collapse: '收起',
      newBadge: '新',
      dialogTitle: '提示',
    );
  }

  /// Resolves localizations from [ShioriLocalizationsScope], falling back to
  /// `Localizations.maybeLocaleOf(context)` and finally English.
  static ShioriLocalizations of(BuildContext context) {
    final ShioriLocalizationsScope? scope = context
        .dependOnInheritedWidgetOfExactType<ShioriLocalizationsScope>();
    if (scope != null) {
      return scope.localizations;
    }

    final Locale? locale = Localizations.maybeLocaleOf(context);
    if (locale != null && locale.languageCode.toLowerCase().startsWith('zh')) {
      return ShioriLocalizations.zh();
    }

    return ShioriLocalizations.en();
  }

  final String close;
  final String cancel;
  final String confirm;
  final String search;
  final String clear;
  final String emptyTitle;
  final String emptyMessage;
  final String loading;
  final String copy;
  final String copied;
  final String menu;
  final String back;
  final String more;
  final String expand;
  final String collapse;
  final String newBadge;
  final String dialogTitle;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShioriLocalizations &&
        other.close == close &&
        other.cancel == cancel &&
        other.confirm == confirm &&
        other.search == search &&
        other.clear == clear &&
        other.emptyTitle == emptyTitle &&
        other.emptyMessage == emptyMessage &&
        other.loading == loading &&
        other.copy == copy &&
        other.copied == copied &&
        other.menu == menu &&
        other.back == back &&
        other.more == more &&
        other.expand == expand &&
        other.collapse == collapse &&
        other.newBadge == newBadge &&
        other.dialogTitle == dialogTitle;
  }

  @override
  int get hashCode => Object.hashAll(<Object>[
    close,
    cancel,
    confirm,
    search,
    clear,
    emptyTitle,
    emptyMessage,
    loading,
    copy,
    copied,
    menu,
    back,
    more,
    expand,
    collapse,
    newBadge,
    dialogTitle,
  ]);
}

/// Overrides the [ShioriLocalizations] available to descendants.
class ShioriLocalizationsScope extends InheritedWidget {
  const ShioriLocalizationsScope({
    super.key,
    required this.localizations,
    required super.child,
  });

  final ShioriLocalizations localizations;

  @override
  bool updateShouldNotify(ShioriLocalizationsScope oldWidget) {
    return oldWidget.localizations != localizations;
  }
}
