import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';
import 'feedback.dart';

/// Lifecycle state for a stage inside [ShioriPipelineTracker].
enum ShioriStageStatus {
  pending,
  running,
  completed,
  warning,
  error,
}

/// Immutable descriptor for one execution stage in [ShioriPipelineTracker].
@immutable
class ShioriPipelineStage {
  const ShioriPipelineStage({
    required this.id,
    required this.title,
    this.subtitle,
    required this.status,
    this.durationLabel,
    this.tokenLabel,
    this.logs = const <String>[],
    this.progress,
  });

  final String id;
  final String title;
  final String? subtitle;
  final ShioriStageStatus status;
  final String? durationLabel;
  final String? tokenLabel;
  final List<String> logs;
  final double? progress;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ShioriPipelineStage) return false;
    if (id != other.id ||
        title != other.title ||
        subtitle != other.subtitle ||
        status != other.status ||
        durationLabel != other.durationLabel ||
        tokenLabel != other.tokenLabel ||
        progress != other.progress ||
        logs.length != other.logs.length) {
      return false;
    }
    for (var i = 0; i < logs.length; i++) {
      if (logs[i] != other.logs[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    subtitle,
    status,
    durationLabel,
    tokenLabel,
    Object.hashAll(logs),
    progress,
  );
}

/// AstrBot-inspired editorial console execution tracker with connected timeline
/// spine, semantic status badges, pulsing active node, duration & token usage
/// monospace pills, optional stage progress bar, and expandable log drawers.
class ShioriPipelineTracker extends StatefulWidget {
  const ShioriPipelineTracker({
    super.key,
    required this.stages,
    this.title = '分析执行管线',
    this.subtitle,
    this.trailing,
    this.initiallyExpandedStageId,
  });

  final List<ShioriPipelineStage> stages;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final String? initiallyExpandedStageId;

  @override
  State<ShioriPipelineTracker> createState() => _ShioriPipelineTrackerState();
}

class _ShioriPipelineTrackerState extends State<ShioriPipelineTracker> {
  final Set<String> _expandedIds = <String>{};

  @override
  void initState() {
    super.initState();
    final initial = widget.initiallyExpandedStageId;
    if (initial != null && initial.isNotEmpty) {
      _expandedIds.add(initial);
    }
  }

  @override
  void didUpdateWidget(covariant ShioriPipelineTracker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final validIds = widget.stages.map((s) => s.id).toSet();
    _expandedIds.removeWhere((id) => !validIds.contains(id));
  }

  void _toggleExpanded(String id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final completedCount = widget.stages
        .where((s) => s.status == ShioriStageStatus.completed)
        .length;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.card,
        shape: ShioriShape.lg(
          side: BorderSide(color: colors.border, width: 1),
        ),
        shadows: ShioriShadows.card(colors),
      ),
      child: ShioriSurfaceScope(
        level: ShioriSurfaceLevel.card,
        child: ClipRRect(
          borderRadius: ShioriRadius.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 30,
                      height: 30,
                      decoration: ShapeDecoration(
                        color: colors.muted,
                        shape: ShioriShape.xs(
                          side: BorderSide(
                            color: colors.border.withValues(alpha: 0.75),
                            width: 1,
                          ),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: ShioriIcon(
                        ShioriIcons.terminal,
                        size: 15,
                        color: colors.foreground,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  widget.title,
                                  style: text.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (widget.stages.isNotEmpty) ...<Widget>[
                                const SizedBox(width: 8),
                                DecoratedBox(
                                  decoration: ShapeDecoration(
                                    color: colors.muted,
                                    shape: ShioriShape.pill(),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    child: Text(
                                      '$completedCount / ${widget.stages.length}',
                                      style: text.monoSmall.copyWith(
                                        fontSize: 10.5,
                                        color: colors.mutedForeground,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (widget.subtitle != null) ...<Widget>[
                            const SizedBox(height: 1),
                            Text(
                              widget.subtitle!,
                              style: text.bodySmall.copyWith(fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (widget.trailing != null) ...<Widget>[
                      const SizedBox(width: 12),
                      widget.trailing!,
                    ],
                  ],
                ),
              ),
              Container(height: 1, color: colors.border.withValues(alpha: 0.7)),
              if (widget.stages.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                  child: Center(
                    child: Text(
                      '暂无执行阶段',
                      style: text.bodySmall.copyWith(
                        color: colors.faintForeground,
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (var i = 0; i < widget.stages.length; i++)
                        _StageTimelineItem(
                          stage: widget.stages[i],
                          isFirst: i == 0,
                          isLast: i == widget.stages.length - 1,
                          prevStatus: i > 0 ? widget.stages[i - 1].status : null,
                          isExpanded: _expandedIds.contains(widget.stages[i].id),
                          onToggle: () => _toggleExpanded(widget.stages[i].id),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageTimelineItem extends StatefulWidget {
  const _StageTimelineItem({
    required this.stage,
    required this.isFirst,
    required this.isLast,
    required this.prevStatus,
    required this.isExpanded,
    required this.onToggle,
  });

  final ShioriPipelineStage stage;
  final bool isFirst;
  final bool isLast;
  final ShioriStageStatus? prevStatus;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  State<_StageTimelineItem> createState() => _StageTimelineItemState();
}

class _StageTimelineItemState extends State<_StageTimelineItem>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late final AnimationController _expandController;
  late final CurvedAnimation _expandAnimation;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: widget.isExpanded ? 1.0 : 0.0,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: ShioriEasing.emphasizedDecelerate,
      reverseCurve: ShioriEasing.standardAccelerate,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _expandController.duration = context.motionDuration(
      const Duration(milliseconds: 220),
    );
  }

  @override
  void didUpdateWidget(covariant _StageTimelineItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isExpanded != widget.isExpanded) {
      if (widget.isExpanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _expandAnimation.dispose();
    _expandController.dispose();
    super.dispose();
  }

  Color _spineColor(ShioriStageStatus? status, ShioriColorScheme colors) =>
      switch (status) {
        ShioriStageStatus.completed => colors.success.withValues(alpha: 0.45),
        ShioriStageStatus.running => colors.primary.withValues(alpha: 0.45),
        ShioriStageStatus.warning => colors.warning.withValues(alpha: 0.45),
        ShioriStageStatus.error => colors.destructive.withValues(alpha: 0.45),
        ShioriStageStatus.pending || null => colors.border,
      };

  Color _accentColor(ShioriStageStatus status, ShioriColorScheme colors) =>
      switch (status) {
        ShioriStageStatus.completed => colors.success,
        ShioriStageStatus.running => colors.primary,
        ShioriStageStatus.warning => colors.warning,
        ShioriStageStatus.error => colors.destructive,
        ShioriStageStatus.pending => colors.faintForeground,
      };

  String? _metaText(ShioriPipelineStage stage) {
    final parts = <String>[
      if (stage.tokenLabel != null && stage.tokenLabel!.isNotEmpty)
        stage.tokenLabel!,
      if (stage.durationLabel != null && stage.durationLabel!.isNotEmpty)
        stage.durationLabel!,
    ];
    if (parts.isEmpty) return null;
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final stage = widget.stage;
    final hasLogs = stage.logs.isNotEmpty;
    final meta = _metaText(stage);
    final accent = _accentColor(stage.status, colors);
    final topSpine = _spineColor(widget.prevStatus, colors);
    final bottomSpine = _spineColor(stage.status, colors);
    final duration = context.motionDuration(const Duration(milliseconds: 220));

    final statusPill = switch (stage.status) {
      ShioriStageStatus.running => ('执行中', colors.primary, colors.primarySoft),
      ShioriStageStatus.warning => ('警告', colors.warning, colors.warningSoft),
      ShioriStageStatus.error => (
          '失败',
          colors.destructive,
          colors.destructiveSoft,
        ),
      ShioriStageStatus.completed || ShioriStageStatus.pending => null,
    };

    final headerBody = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    stage.title,
                    style: text.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: stage.status == ShioriStageStatus.pending
                          ? colors.mutedForeground
                          : colors.foreground,
                    ),
                  ),
                  if (statusPill != null)
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: statusPill.$3,
                        shape: ShioriShape.pill(),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6.5,
                          vertical: 1.5,
                        ),
                        child: Text(
                          statusPill.$1,
                          style: text.labelSmall.copyWith(
                            fontSize: 10.5,
                            color: statusPill.$2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (stage.subtitle != null &&
                  stage.subtitle!.isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  stage.subtitle!,
                  style: text.bodySmall.copyWith(
                    color: stage.status == ShioriStageStatus.pending
                        ? colors.faintForeground
                        : colors.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (meta != null || hasLogs) ...<Widget>[
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (meta != null)
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.muted,
                    shape: ShioriShape.xs(
                      side: BorderSide(
                        color: colors.border.withValues(alpha: 0.65),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    child: Text(
                      meta,
                      style: text.monoSmall.copyWith(
                        fontSize: 10.5,
                        color: colors.mutedForeground,
                      ),
                    ),
                  ),
                ),
              if (hasLogs) ...<Widget>[
                const SizedBox(width: 6),
                AnimatedRotation(
                  duration: duration,
                  curve: ShioriEasing.standard,
                  turns: widget.isExpanded ? 0.5 : 0.0,
                  child: ShioriIcon(
                    ShioriIcons.chevronDown,
                    size: 15,
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );

    final rowContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        headerBody,
        if (stage.progress != null) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: ShioriProgressBar(
                  value: stage.progress!,
                  height: 4.5,
                  color: accent,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(stage.progress!.clamp(0.0, 1.0) * 100).round()}%',
                style: text.monoSmall.copyWith(
                  fontSize: 10.5,
                  color: colors.faintForeground,
                ),
              ),
            ],
          ),
        ],
      ],
    );

    final clickableHeader = hasLogs
        ? Semantics(
            button: true,
            expanded: widget.isExpanded,
            label: stage.title,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onToggle,
                child: AnimatedContainer(
                  duration: context.motionDuration(
                    const Duration(milliseconds: 140),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: ShapeDecoration(
                    color: _hovered || widget.isExpanded
                        ? colors.muted.withValues(alpha: colors.isDark ? 0.5 : 0.65)
                        : colors.muted.withValues(alpha: 0.0),
                    shape: ShioriShape.sm(),
                  ),
                  child: rowContent,
                ),
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: rowContent,
          );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 28,
            child: Column(
              children: <Widget>[
                Container(
                  width: 1.5,
                  height: 11,
                  color: widget.isFirst
                      ? colors.border.withValues(alpha: 0.0)
                      : topSpine,
                ),
                _StageStatusNode(status: stage.status),
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: widget.isLast
                        ? colors.border.withValues(alpha: 0.0)
                        : bottomSpine,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: widget.isLast ? 2 : 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  clickableHeader,
                  if (hasLogs)
                    AnimatedBuilder(
                      animation: _expandController,
                      builder: (context, child) {
                        if (!widget.isExpanded && _expandController.isDismissed) {
                          return const SizedBox.shrink();
                        }
                        return SizeTransition(
                          sizeFactor: _expandAnimation,
                          alignment: AlignmentDirectional.topStart,
                          child: FadeTransition(
                            opacity: _expandAnimation,
                            child: child,
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
                        child: _StageLogDrawer(logs: stage.logs),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageStatusNode extends StatefulWidget {
  const _StageStatusNode({required this.status});

  final ShioriStageStatus status;

  @override
  State<_StageStatusNode> createState() => _StageStatusNodeState();
}

class _StageStatusNodeState extends State<_StageStatusNode>
    with SingleTickerProviderStateMixin {
  AnimationController? _pulseController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _StageStatusNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _syncPulse();
    }
  }

  void _syncPulse() {
    final shouldPulse =
        widget.status == ShioriStageStatus.running && !context.animationsDisabled;
    if (shouldPulse) {
      _pulseController ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1500),
      )..repeat();
    } else {
      _pulseController?.dispose();
      _pulseController = null;
    }
  }

  @override
  void dispose() {
    _pulseController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const nodeSize = 22.0;

    return switch (widget.status) {
      ShioriStageStatus.completed => Container(
          width: nodeSize,
          height: nodeSize,
          decoration: BoxDecoration(
            color: colors.successSoft,
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.success.withValues(alpha: 0.55),
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: ShioriIcon(
            ShioriIcons.check,
            size: 12,
            color: colors.success,
            strokeWidth: 2.3,
          ),
        ),
      ShioriStageStatus.warning => Container(
          width: nodeSize,
          height: nodeSize,
          decoration: BoxDecoration(
            color: colors.warningSoft,
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.warning.withValues(alpha: 0.6),
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: ShioriIcon(
            ShioriIcons.warning,
            size: 12,
            color: colors.warning,
            strokeWidth: 1.9,
          ),
        ),
      ShioriStageStatus.error => Container(
          width: nodeSize,
          height: nodeSize,
          decoration: BoxDecoration(
            color: colors.destructiveSoft,
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.destructive.withValues(alpha: 0.65),
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: ShioriIcon(
            ShioriIcons.close,
            size: 11.5,
            color: colors.destructive,
            strokeWidth: 2.2,
          ),
        ),
      ShioriStageStatus.pending => Container(
          width: nodeSize,
          height: nodeSize,
          decoration: BoxDecoration(
            color: colors.card,
            shape: BoxShape.circle,
            border: Border.all(color: colors.border, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: colors.faintForeground.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ShioriStageStatus.running => SizedBox(
          width: nodeSize,
          height: nodeSize,
          child: _pulseController == null
              ? _buildStaticRunningNode(colors)
              : AnimatedBuilder(
                  animation: _pulseController!,
                  builder: (context, _) {
                    final t = _pulseController!.value;
                    final wave = 0.5 - 0.5 * math.cos(t * 2 * math.pi);
                    return CustomPaint(
                      painter: _PulsingRingPainter(
                        color: colors.primary,
                        cardColor: colors.card,
                        pulse: wave,
                        phase: t,
                      ),
                    );
                  },
                ),
        ),
    };
  }

  Widget _buildStaticRunningNode(ShioriColorScheme colors) => CustomPaint(
    painter: _PulsingRingPainter(
      color: colors.primary,
      cardColor: colors.card,
      pulse: 0.45,
      phase: 0.0,
    ),
  );
}

class _PulsingRingPainter extends CustomPainter {
  const _PulsingRingPainter({
    required this.color,
    required this.cardColor,
    required this.pulse,
    required this.phase,
  });

  final Color color;
  final Color cardColor;
  final double pulse;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final outerR = size.shortestSide * 0.5;

    // Outer breathing halo ring.
    canvas.drawCircle(
      center,
      outerR * (0.72 + 0.28 * pulse),
      Paint()..color = color.withValues(alpha: 0.22 * (1.0 - 0.55 * pulse)),
    );
    // Crisp backing disc.
    canvas.drawCircle(center, outerR * 0.72, Paint()..color = cardColor);
    canvas.drawCircle(
      center,
      outerR * 0.72,
      Paint()
        ..color = color.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    // Rotating arc accent.
    final arcRect = Rect.fromCircle(center: center, radius: outerR * 0.72);
    canvas.drawArc(
      arcRect,
      phase * 2 * math.pi - math.pi / 2,
      math.pi * 0.75,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round,
    );
    // Core dot.
    canvas.drawCircle(
      center,
      3.0 + 0.6 * pulse,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _PulsingRingPainter oldDelegate) =>
      oldDelegate.pulse != pulse ||
      oldDelegate.phase != phase ||
      oldDelegate.color != color ||
      oldDelegate.cardColor != cardColor;
}

class _StageLogDrawer extends StatefulWidget {
  const _StageLogDrawer({required this.logs});

  final List<String> logs;

  @override
  State<_StageLogDrawer> createState() => _StageLogDrawerState();
}

class _StageLogDrawerState extends State<_StageLogDrawer> {
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyLogs() async {
    await Clipboard.setData(ClipboardData(text: widget.logs.join('\n')));
    if (!mounted) return;
    _resetTimer?.cancel();
    setState(() => _copied = true);
    _resetTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  Color _lineColor(String line, ShioriColorScheme colors) {
    final upper = line.toUpperCase();
    if (upper.contains('[ERR') ||
        upper.startsWith('ERROR') ||
        upper.contains('FAILED')) {
      return colors.destructive;
    }
    if (upper.contains('[WARN') || upper.startsWith('WARN')) {
      return colors.warning;
    }
    if (upper.contains('[OK]') ||
        upper.startsWith('OK ') ||
        upper.contains('DONE')) {
      return colors.success;
    }
    return colors.foreground;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final indexWidth = math.max(2, widget.logs.length.toString().length);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.isDark ? colors.inset : colors.muted.withValues(alpha: 0.72),
        shape: ShioriShape.sm(
          side: BorderSide(
            color: colors.border.withValues(alpha: 0.8),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 8, 5),
            child: Row(
              children: <Widget>[
                Text(
                  '${widget.logs.length} ${widget.logs.length == 1 ? 'line' : 'lines'}',
                  style: text.monoSmall.copyWith(
                    fontSize: 10.5,
                    color: colors.faintForeground,
                  ),
                ),
                const Spacer(),
                Semantics(
                  button: true,
                  label: '复制日志',
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _copyLogs,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            ShioriIcon(
                              _copied ? ShioriIcons.check : ShioriIcons.copy,
                              size: 12.5,
                              color: _copied
                                  ? colors.success
                                  : colors.mutedForeground,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _copied ? '已复制' : '复制',
                              style: text.labelSmall.copyWith(
                                fontSize: 10.5,
                                color: _copied
                                    ? colors.success
                                    : colors.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: colors.border.withValues(alpha: 0.55)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (var i = 0; i < widget.logs.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: 3),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        (i + 1).toString().padLeft(indexWidth, '0'),
                        style: text.monoSmall.copyWith(
                          fontSize: 11,
                          color: colors.faintForeground.withValues(alpha: 0.72),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.logs[i],
                          style: text.monoSmall.copyWith(
                            fontSize: 11.5,
                            color: _lineColor(widget.logs[i], colors),
                            height: 1.48,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
