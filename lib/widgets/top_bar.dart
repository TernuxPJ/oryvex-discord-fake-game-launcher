import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../theme/oryvex_theme.dart';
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
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: OryvexColors.bgBase,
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
                  const Text(
                    'ORYVEX',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                      color: OryvexColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: OryvexColors.blueDeep.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: OryvexColors.borderStrong),
                    ),
                    child: const Text(
                      'v${AppConfig.appVersion}',
                      style: TextStyle(
                        fontFamily: OryvexTheme.fontMono,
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
          if (runningCount > 0) ...[
            _RunningPill(
              count: runningCount,
              onStopAll: onStopAllPressed,
            ),
            const SizedBox(width: 10),
          ],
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
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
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

class _TopActionChip extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: OryvexColors.bgSurface,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          hoverColor: OryvexColors.bgHover,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: OryvexColors.borderMuted),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (busy)
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: OryvexColors.cyanAccent,
                    ),
                  )
                else
                  Icon(icon, size: 15, color: OryvexColors.skyLight),
                const SizedBox(width: 7),
                Text(
                  label,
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
    );
  }
}
