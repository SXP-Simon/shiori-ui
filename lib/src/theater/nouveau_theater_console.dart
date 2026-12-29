import 'package:flutter/material.dart';

import '../theme/nouveau_ornaments.dart';
import 'nouveau_theater_chrome.dart';

/// Optional title and episode line above an existing tab strip. Share this
/// header between [NouveauTheaterConsole] and alternate scrollable panels.
class NouveauTheaterPanelHeader extends StatelessWidget {
  const NouveauTheaterPanelHeader({
    super.key,
    required this.tabs,
    this.title,
    this.subtitle,
    this.onTitleTap,
  });

  final String? title;
  final String? subtitle;
  final VoidCallback? onTitleTap;
  final Widget tabs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title?.isNotEmpty == true)
          InkWell(
            onTap: onTitleTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
                    ),
                  ),
                  if (onTitleTap != null) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: secondary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (subtitle?.isNotEmpty == true) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(color: secondary),
          ),
        ],
        if (title?.isNotEmpty == true || subtitle?.isNotEmpty == true)
          const SizedBox(height: 12),
        tabs,
        const SizedBox(height: 14),
      ],
    );
  }
}

/// Scrollable player console for a sidebar or the area below a mobile video.
/// [controls] and [actions] form one grouped card. Only a supplied [episodes]
/// section receives a divider, and [footer] can contain further host content.
class NouveauTheaterConsole extends StatelessWidget {
  const NouveauTheaterConsole({
    super.key,
    required this.header,
    required this.controls,
    this.actions = const [],
    this.episodes,
    this.footer,
  });

  final Widget header;
  final List<Widget> controls;
  final List<Widget> actions;
  final Widget? episodes;
  final Widget? footer;

  /// Insets to reuse when replacing the console with another scrollable pane.
  static EdgeInsets paddingOf(BuildContext context) => EdgeInsets.fromLTRB(
    20,
    16,
    20,
    MediaQuery.paddingOf(context).bottom + 24,
  );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const BouncingScrollPhysics(),
    padding: paddingOf(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        if (controls.isNotEmpty || actions.isNotEmpty)
          NouveauTheaterConsoleCard(
            children: [
              ...controls,
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: actions,
                    ),
                  ),
                ),
            ],
          ),
        if (episodes != null) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: NouveauWaveDivider(),
          ),
          episodes!,
        ],
        ?footer,
      ],
    ),
  );
}
