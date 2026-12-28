import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hiddify/core/logger/log_level_compat.dart';
import 'package:hiddify/core/logger/logger_setup.dart';
import 'package:hiddify/core/logger/ring/log_ring.dart';
import 'package:logging/logging.dart';

/// A bounded, live view of the existing connection log. It does not change
/// the filters, history or pause state of the full logs page.
class ConnectionLogPanel extends StatefulWidget {
  const ConnectionLogPanel({
    super.key,
    required this.title,
    required this.emptyLabel,
    required this.onOpenLogs,
    this.ring,
  });

  final String title;
  final String emptyLabel;
  final VoidCallback onOpenLogs;

  /// Injectable for widget tests; the app uses its existing shared ring.
  final LogRing? ring;

  @override
  State<ConnectionLogPanel> createState() => _ConnectionLogPanelState();
}

class _ConnectionLogPanelState extends State<ConnectionLogPanel> {
  static const _limit = 120;
  static const _gutter = 64.0;
  Timer? _timer;
  int _revision = -1;
  List<LogRecord> _records = const [];

  LogRing get _ring => widget.ring ?? logRing;

  bool _isConnectionRecord(LogRecord record) {
    final name = record.loggerName.toLowerCase();
    return name.startsWith('core.') || name.contains('connection') || name.contains('proxy');
  }

  void _read() {
    _revision = _ring.revision;
    final records = _ring.records.where(_isConnectionRecord).toList();
    // The reverse list anchors the latest records at the bottom, and users
    // can scroll backwards without building every entry in the shared ring.
    _records = records.reversed.take(_limit).toList(growable: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    _timer = null;
    if (!TickerMode.valuesOf(context).enabled) return;
    if (_revision != _ring.revision) _read();
    _timer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (mounted && _revision != _ring.revision) setState(_read);
    });
  }

  @override
  void didUpdateWidget(covariant ConnectionLogPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ring != oldWidget.ring) _read();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
              child: Row(
                children: [
                  Icon(Icons.terminal_rounded, size: 17, color: colors.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(child: Text(widget.title, style: theme.textTheme.titleSmall)),
                  IconButton(
                    tooltip: widget.title,
                    onPressed: widget.onOpenLogs,
                    icon: const Icon(Icons.open_in_full_rounded, size: 18),
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.outlineVariant),
            Expanded(
              child: _records.isEmpty
                  ? Center(child: Text(widget.emptyLabel, style: theme.textTheme.bodySmall))
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        PositionedDirectional(
                          top: 0,
                          bottom: 0,
                          start: 0,
                          width: _gutter,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHigh,
                              border: BorderDirectional(end: BorderSide(color: colors.outlineVariant)),
                            ),
                          ),
                        ),
                        ListView.builder(
                          key: const ValueKey('connection_log_list'),
                          primary: false,
                          reverse: true,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          itemCount: _records.length,
                          itemBuilder: (context, index) => _LogEntry(
                            key: ValueKey(_records[index].sequenceNumber),
                            record: _records[index],
                            gutter: _gutter,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogEntry extends StatelessWidget {
  const _LogEntry({super.key, required this.record, required this.gutter});

  final LogRecord record;
  final double gutter;

  Color _levelColor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (record.level) {
      Level.INFO => dark ? const Color(0xFF82B7FF) : const Color(0xFF175EC4),
      Level.WARNING => dark ? const Color(0xFFFF8585) : const Color(0xFFB91C1C),
      Level.SEVERE || Level.SHOUT => dark ? const Color(0xFFFF616E) : const Color(0xFF9F1239),
      Level.FINEST || Level.FINER => dark ? const Color(0xFFAA9CFF) : const Color(0xFF6842AD),
      _ => dark ? const Color(0xFFB0B5C0) : const Color(0xFF646C78),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = record.time.toIso8601String().substring(11, 19);
    final error = record.error?.toString();
    final message = error == null || error.isEmpty || record.message.contains(error)
        ? record.message
        : '${record.message}: $error';
    final style = theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace', fontSize: 11, height: 1.35);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: gutter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  record.level.shortName.toUpperCase(),
                  style: style?.copyWith(color: _levelColor(theme.brightness), fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$time  ', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                    TextSpan(text: message),
                  ],
                ),
                style: style,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
