import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// A page surface for a host route, with coordinated system bars.
///
/// Use [NouveauPage.settings] for a narrow reading column on desktop. Supply
/// a scrollable [body] for long content. This widget does not insert another
/// scroll view or a safe area around media intended to extend under a cutout.
/// The route still owns navigation, focus and back handling.
class NouveauPage extends StatelessWidget {
  const NouveauPage({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.maxContentWidth,
    this.resizeToAvoidBottomInset,
  }) : assert(maxContentWidth == null || maxContentWidth > 0),
       _cinema = false;

  /// Centers a settings form or a list without constraining its app bar.
  const NouveauPage.settings({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.resizeToAvoidBottomInset,
  }) : maxContentWidth = 760,
       _cinema = false;

  /// An edge-to-edge movie surface with light system indicators, independent
  /// of the app's current palette. Fullscreen policy belongs to the host.
  const NouveauPage.cinema({
    super.key,
    required this.body,
    this.resizeToAvoidBottomInset,
  }) : appBar = null,
       bottomNavigationBar = null,
       maxContentWidth = null,
       _cinema = true;

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final double? maxContentWidth;
  final bool? resizeToAvoidBottomInset;
  final bool _cinema;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = maxContentWidth;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: nouveauSystemBars(_cinema ? Brightness.dark : theme.brightness),
      child: Scaffold(
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        backgroundColor: _cinema
            ? NouveauColors.cinemaBackground
            : theme.scaffoldBackgroundColor,
        appBar: appBar,
        bottomNavigationBar: bottomNavigationBar,
        body: width == null
            ? body
            : Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
                  child: body,
                ),
              ),
      ),
    );
  }
}
