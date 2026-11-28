import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../theme/oryvex_theme.dart';
import 'oryvex_earth_globe.dart';
import 'oryvex_logo_mark.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.runningCount,
    required this.databaseCount,
    required this.isSyncing,
    required this.isCheckingUpdate,
    required this.onSyncPressed,
    required this.onCheckUpdatePressed,
    required this.onStopAllPressed,
  });

  final int runningCount;
  final int databaseCount;
  final bool isSyncing;
  final bool isCheckingUpdate;
  final VoidCallback onSyncPressed;
  final VoidCallback onCheckUpdatePressed;
  final VoidCallback onStopAllPressed;

  @override
  Widget build(BuildContext context) {
    final busy = isSyncing || isCheckingUpdate;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                OryvexColors.bgSurface,
                OryvexColors.bgBase,
              ],
            ),
            border: Border(
              bottom: BorderSide(color: OryvexColors.borderMuted, width: 1),
            ),
          ),
          child: Row(
            children: [
              const OryvexLogoMark(size: 34),
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'ORYVEX',
                        style: OryvexTheme.display(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: OryvexColors.blueDeep.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: OryvexColors.borderStrong),
                        ),
                        child: Text(
                          'v${AppConfig.appVersion}',
                          style: OryvexTheme.mono(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: OryvexColors.cyanAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  const Text(
                    'Discord Fake Game Launcher',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: OryvexColors.textMuted,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.92, end: 1.0).animate(anim),
                    child: child,
                  ),
                ),
                child: runningCount > 0
                    ? Padding(
                        key: const ValueKey('running_pill'),
                        padding: const EdgeInsets.only(right: 10),
                        child: _RunningPill(
                          count: runningCount,
                          onStopAll: onStopAllPressed,
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey('no_running')),
              ),
              _TopActionChip(
                icon: Icons.storage_rounded,
                label: databaseCount > 0 ? '$databaseCount Games' : 'Sync DB',
                busy: isSyncing,
                onTap: isSyncing ? null : onSyncPressed,
                tooltip: 'Sync Discord detectable games database',
              ),
              const SizedBox(width: 8),
              _TopActionChip(
                icon: Icons.system_update_alt_rounded,
                label: isCheckingUpdate ? 'Checking' : 'Updates',
                busy: isCheckingUpdate,
                onTap: isCheckingUpdate ? null : onCheckUpdatePressed,
                tooltip: 'Check GitHub Releases for a newer version',
              ),
            ],
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: busy ? 2 : 0,
          child: busy
              ? const LinearProgressIndicator(
                  minHeight: 2,
                  backgroundColor: OryvexColors.bgBase,
                  valueColor: AlwaysStoppedAnimation<Color>(OryvexColors.cyanAccent),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _RunningPill extends StatelessWidget {
  const _RunningPill({
    required this.count,
    required this.onStopAll,
  });

  final int count;
  final VoidCallback onStopAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 6, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: OryvexColors.successSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: OryvexColors.success.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: OryvexColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            '$count Active',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: OryvexColors.success,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onStopAll,
            borderRadius: BorderRadius.circular(12),
            child: Tooltip(
              message: 'Stop all running fake processes',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: OryvexColors.dangerSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Stop All',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: OryvexColors.danger,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopActionChip extends StatefulWidget {
  const _TopActionChip({
    required this.icon,
    required this.label,
    required this.busy,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final String label;
  final bool busy;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  State<_TopActionChip> createState() => _TopActionChipState();
}

class _TopActionChipState extends State<_TopActionChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: _hovered && widget.onTap != null ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: Material(
            color: _hovered ? OryvexColors.bgHover : OryvexColors.bgSurface,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(999),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: _hovered
                        ? OryvexColors.borderStrong
                        : OryvexColors.borderMuted,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.busy)
                      const SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: OryvexColors.cyanAccent,
                        ),
                      )
                    else
                      Icon(widget.icon, size: 15, color: OryvexColors.skyLight),
                    const SizedBox(width: 7),
                    Text(
                      widget.label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: OryvexColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
