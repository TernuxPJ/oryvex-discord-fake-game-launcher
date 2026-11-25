import 'package:flutter/material.dart';

import '../models/game_entry.dart';
import '../theme/oryvex_theme.dart';

class ActivityConsole extends StatefulWidget {
  const ActivityConsole({
    super.key,
    required this.logs,
    required this.onClear,
  });

  final List<LogEntry> logs;
  final VoidCallback onClear;

  @override
  State<ActivityConsole> createState() => _ActivityConsoleState();
}

class _ActivityConsoleState extends State<ActivityConsole> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant ActivityConsole oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.logs.length != oldWidget.logs.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Color _colorForLevel(LogLevel level) {
    switch (level) {
      case LogLevel.success:
        return OryvexColors.cyanAccent;
      case LogLevel.warning:
        return OryvexColors.warning;
      case LogLevel.error:
        return OryvexColors.danger;
      case LogLevel.info:
        return OryvexColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 175,
      decoration: const BoxDecoration(
        color: OryvexColors.bgBase,
        border: Border(
          top: BorderSide(color: OryvexColors.borderMuted, width: 1),
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              color: OryvexColors.bgSurface,
              border: Border(
                bottom: BorderSide(color: OryvexColors.borderMuted, width: 1),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.terminal_rounded,
                  size: 14,
                  color: OryvexColors.skyLight,
                ),
                const SizedBox(width: 8),
                const Text(
                  'ACTIVITY CONSOLE',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: OryvexColors.textMuted,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: widget.logs.isEmpty ? null : widget.onClear,
                  style: TextButton.styleFrom(
                    foregroundColor: OryvexColors.textMuted,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 26),
                  ),
                  child: const Text(
                    'Clear',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.logs.isEmpty
                ? Center(
                    child: Text(
                      'Engine ready. Activity events will appear here.',
                      style: OryvexTheme.mono(
                        fontSize: 11.5,
                        color: OryvexColors.textMuted,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: widget.logs.length,
                    itemBuilder: (context, index) {
                      final entry = widget.logs[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '[${entry.formattedTime}] ',
                              style: OryvexTheme.mono(
                                fontSize: 11.5,
                                color: OryvexColors.textMuted,
                              ),
                            ),
                            Expanded(
                              child: SelectableText(
                                entry.message,
                                style: OryvexTheme.mono(
                                  fontSize: 11.5,
                                  color: _colorForLevel(entry.level),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
