import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../primitives/nouveau_button.dart';
import '../primitives/nouveau_progress.dart';
import '../primitives/nouveau_text.dart';
import '../primitives/prism_grouped_sliver.dart';
import '../primitives/prism_kits.dart';
import '../search/nouveau_search_bar.dart';
import '../theme/nouveau_labels.dart';
import 'nouveau_actions.dart';
import 'nouveau_page.dart';

Stream<LicenseEntry> _registeredLicenses() => LicenseRegistry.licenses;

/// Searchable package index and selectable notices for a settings route.
///
/// Push this page from the host. By default it reads [LicenseRegistry.licenses]
/// only after the first frame. A custom [licenses] collector must return a
/// fresh stream on each call so a failed read can be retried.
///
/// Every notice remains available under each of its packages. The index
/// never parses the license text. The detail view preserves source text for
/// [LicenseEntryWithLineBreaks] and paragraph formatting for other entries.
class NouveauLicensePage extends StatefulWidget {
  const NouveauLicensePage({
    super.key,
    this.applicationName,
    this.title,
    this.licenses = _registeredLicenses,
  });

  /// Optional host name displayed above the search field.
  final String? applicationName;

  /// Overrides the localized "Open-source licenses" route title.
  final String? title;
  final LicenseEntryCollector licenses;

  @override
  State<NouveauLicensePage> createState() => _NouveauLicensePageState();
}

typedef _Notice = ({LicenseEntry source, List<String> packages});

String _packageName(BuildContext context, String? package) =>
    package ?? context.nouveauText('未标明软件包', 'Unspecified package');

class _NouveauLicensePageState extends State<NouveauLicensePage> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _index = <String?, List<_Notice>>{};
  StreamSubscription<LicenseEntry>? _subscription;
  var _generation = 0;
  var _loading = true;
  var _failed = false;
  var _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(NouveauLicensePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.licenses != widget.licenses) _load();
  }

  @override
  void dispose() {
    _generation++;
    unawaited(_subscription?.cancel());
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _load() {
    final generation = ++_generation;
    unawaited(_subscription?.cancel());
    _subscription = null;
    _loading = true;
    _failed = false;
    _index.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _generation) return;
      void fail() {
        if (mounted && generation == _generation && !_failed) {
          setState(() => _failed = true);
        }
      }

      void done() {
        if (!mounted || generation != _generation) return;
        setState(() => _loading = false);
      }

      var count = 0;
      void collect(LicenseEntry entry) {
        if (!mounted || generation != _generation) return;
        final names = <String>{};
        try {
          names.addAll(entry.packages.where((name) => name.trim().isNotEmpty));
        } catch (_) {
          // Retain the notice even if a custom package iterator failed.
          fail();
        }
        final notice = (source: entry, packages: names.toList(growable: false));
        if (names.isEmpty) (_index[null] ??= []).add(notice);
        for (final name in names) {
          (_index[name] ??= []).add(notice);
        }
        // Large registries can deliver thousands of events in one turn.
        // Yield between batches to keep navigation and input responsive.
        if (++count % 128 == 0) {
          _subscription?.pause(WidgetsBinding.instance.endOfFrame);
        }
      }

      // LicenseRegistry and the SDK's asset loader both use asynchronous
      // onListen callbacks. A failing collector can throw there before the
      // stream emits an error or closes. Guard the producer only, leaving
      // index and widget callbacks in their usual zone.
      final ui = Zone.current;
      _subscription = runZonedGuarded(
        () => widget.licenses().listen(
          ui.bindUnaryCallbackGuarded<LicenseEntry>(collect),
          onError: ui.bindUnaryCallbackGuarded<Object>((_) => fail()),
          onDone: ui.bindCallbackGuarded(done),
        ),
        (_, _) {
          if (!mounted || generation != _generation || !_loading) return;
          _generation++;
          unawaited(_subscription?.cancel());
          setState(() {
            _failed = true;
            _loading = false;
          });
        },
      );
    });
  }

  void _filter(String text) {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _query = text.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final names = _loading
        ? <String?>[]
        : _index.keys
              .where(
                (name) =>
                    _packageName(context, name).toLowerCase().contains(_query),
              )
              .toList();
    names.sort((a, b) {
      final left = _packageName(context, a);
      final right = _packageName(context, b);
      final order = left.toLowerCase().compareTo(right.toLowerCase());
      return order == 0 ? left.compareTo(right) : order;
    });
    return NouveauPage.settings(
      appBar: NouveauAppBar(
        title: Text(
          widget.title ?? context.nouveauText('开源许可', 'Open-source licenses'),
        ),
      ),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.applicationName case final name?) ...[
                      Text(name, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                    ],
                    NouveauSearchBar(
                      controller: _search,
                      hintText: context.nouveauText('搜索软件包', 'Search packages'),
                      onChanged: _filter,
                    ),
                    if (_loading) ...[
                      const SizedBox(height: 16),
                      NouveauProgressBar(
                        semanticsLabel: context.nouveauText(
                          '正在加载许可',
                          'Loading licenses',
                        ),
                      ),
                    ],
                    if (_failed)
                      _LicenseFailure(
                        message: context.nouveauText(
                          '部分许可未能加载，列表可能不完整。',
                          'Some licenses could not be loaded. The list may be incomplete.',
                        ),
                        retry: () => setState(_load),
                      ),
                    if (!_loading &&
                        names.isEmpty &&
                        (!_failed || _index.isNotEmpty))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: NouveauFormMessage(
                          _index.isEmpty
                              ? context.nouveauText(
                                  '未登记开源许可。',
                                  'No licenses registered.',
                                )
                              : context.nouveauText(
                                  '没有匹配的软件包。',
                                  'No matching packages.',
                                ),
                          announce: true,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (names.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: PrismGroupedSliverList(
                  itemCount: names.length,
                  itemBuilder: (context, index) {
                    final name = names[index];
                    final notices = _index[name]!;
                    final n = notices.length;
                    return PrismListRow(
                      title: _packageName(context, name),
                      titleMaxLines: null,
                      subtitle: context.nouveauText(
                        '$n 条许可',
                        n == 1 ? '1 license' : '$n licenses',
                      ),
                      subtitleMaxLines: null,
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                _LicenseDetails(name: name, notices: notices),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LicenseDetails extends StatelessWidget {
  const _LicenseDetails({required this.name, required this.notices});

  final String? name;
  final List<_Notice> notices;

  @override
  Widget build(BuildContext context) => NouveauPage.settings(
    appBar: NouveauAppBar(
      title: Text(context.nouveauText('许可详情', 'License details')),
    ),
    body: SafeArea(
      top: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: NouveauSelectableText(
                _packageName(context, name),
                role: NouveauTextRole.title,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: PrismGroupedSliverList(
              itemCount: notices.length,
              itemBuilder: (context, index) {
                final notice = notices[index];
                final others = notice.packages.where(
                  (package) => package != name,
                );
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (notices.length > 1) ...[
                        Text(
                          context.nouveauText(
                            '许可 ${index + 1} / ${notices.length}',
                            'License ${index + 1} of ${notices.length}',
                          ),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (others.isNotEmpty) ...[
                        Text(context.nouveauText('同样适用于', 'Also covers')),
                        NouveauSelectableText(
                          others.join('\n'),
                          role: NouveauTextRole.detail,
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (notice.source case LicenseEntryWithLineBreaks(
                        :final text,
                      ))
                        text.isEmpty
                            ? const _EmptyNotice()
                            : NouveauSelectableText(
                                text,
                                textDirection: TextDirection.ltr,
                              )
                      else
                        _FormattedNotice(source: notice.source),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmptyNotice extends StatelessWidget {
  const _EmptyNotice();

  @override
  Widget build(BuildContext context) => NouveauFormMessage(
    context.nouveauText('未提供许可正文。', 'No license text provided.'),
  );
}

class _LicenseFailure extends StatelessWidget {
  const _LicenseFailure({required this.message, required this.retry});

  final String message;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NouveauFormMessage.error(message),
        NouveauButton(
          variant: NouveauButtonVariant.text,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(context.nouveauText('重试', 'Retry')),
          onPressed: retry,
        ),
      ],
    ),
  );
}

class _FormattedNotice extends StatefulWidget {
  const _FormattedNotice({required this.source});

  final LicenseEntry source;

  @override
  State<_FormattedNotice> createState() => _FormattedNoticeState();
}

class _FormattedNoticeState extends State<_FormattedNotice> {
  late Future<List<LicenseParagraph>> _paragraphs = _read();

  Future<List<LicenseParagraph>> _read() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return const [];
    return widget.source.paragraphs.toList(growable: false);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<LicenseParagraph>>(
    future: _paragraphs,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const NouveauProgressBar();
      }
      if (snapshot.hasError) {
        return _LicenseFailure(
          message: context.nouveauText(
            '无法加载这条许可。',
            'Could not load this license.',
          ),
          retry: () => setState(() {
            _paragraphs = _read();
          }),
        );
      }
      final paragraphs = snapshot.requireData;
      if (paragraphs.isEmpty) return const _EmptyNotice();
      return LayoutBuilder(
        builder: (context, constraints) => NouveauSelectionArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final paragraph in paragraphs)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: (paragraph.indent * 16.0).clamp(
                      0,
                      constraints.maxWidth / 3,
                    ),
                    bottom: 8,
                  ),
                  child: Text(
                    paragraph.text,
                    textAlign:
                        paragraph.indent == LicenseParagraph.centeredIndent
                        ? TextAlign.center
                        : TextAlign.start,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
