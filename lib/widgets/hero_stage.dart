import 'package:flutter/material.dart';

import '../models/game_entry.dart';
import '../theme/oryvex_theme.dart';
import 'oryvex_logo_mark.dart';

class HeroStage extends StatelessWidget {
  const HeroStage({
    super.key,
    required this.selectedGame,
    required this.session,
    required this.onLaunchOrStop,
    required this.onCreateShortcut,
    required this.onOpenFolder,
    required this.onToggleFavorite,
    required this.onDeleteGame,
    required this.onOpenAddModal,
  });

  final LibraryGame? selectedGame;
  final RunningSession? session;
  final VoidCallback onLaunchOrStop;
  final VoidCallback onCreateShortcut;
  final VoidCallback onOpenFolder;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDeleteGame;
  final VoidCallback onOpenAddModal;

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(animation);
        final scale = Tween<double>(begin: 0.985, end: 1.0).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: slide,
            child: ScaleTransition(scale: scale, child: child),
          ),
        );
      },
      child: selectedGame == null
          ? _buildEmptyState()
          : _buildGameStage(selectedGame!),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      key: const ValueKey('empty_hero'),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.35),
          radius: 0.9,
          colors: [
            OryvexColors.blueDeep.withValues(alpha: 0.38),
            OryvexColors.bgVoid,
          ],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const OryvexLogoMark(size: 80),
              const SizedBox(height: 22),
              const Text(
                'Oryvex Fake Game Engine',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: OryvexTheme.fontDisplay,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: OryvexColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Select a game from your library or add any verified title from Discord\'s detectable games database to launch a lightweight zero-overhead presence process.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: OryvexColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onOpenAddModal,
                icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
                label: const Text(
                  'Browse Discord Games Database',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: OryvexColors.bluePrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameStage(LibraryGame game) {
    final isRunning = session != null;

    return Container(
      key: ValueKey('hero_${game.gameKey}'),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.7, -0.8),
          radius: 1.2,
          colors: [
            (isRunning ? OryvexColors.success : OryvexColors.bluePrimary)
                .withValues(alpha: 0.14),
            OryvexColors.bgVoid,
          ],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 26, 28, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge row
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: isRunning
                        ? OryvexColors.successSoft
                        : OryvexColors.bgElevated,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isRunning
                          ? OryvexColors.success.withValues(alpha: 0.5)
                          : OryvexColors.borderMuted,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isRunning
                              ? OryvexColors.success
                              : OryvexColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        isRunning ? 'PLAYING NOW' : 'READY TO LAUNCH',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                          color: isRunning
                              ? OryvexColors.success
                              : OryvexColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (game.usesNewDetection) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: OryvexColors.warningSoft,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: OryvexColors.warning.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 13,
                          color: OryvexColors.warning,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'NEW DETECTION FALLBACK',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: OryvexColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
                IconButton(
                  tooltip: game.isFavorite
                      ? 'Remove from Favorites'
                      : 'Pin as Favorite',
                  onPressed: onToggleFavorite,
                  icon: Icon(
                    game.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: game.isFavorite
                        ? OryvexColors.cyanAccent
                        : OryvexColors.textSecondary,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete from Library',
                  onPressed: onDeleteGame,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: OryvexColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Game Title & Executable
            Text(
              game.name,
              style: const TextStyle(
                fontFamily: OryvexTheme.fontDisplay,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: OryvexColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              game.exe,
              style: OryvexTheme.mono(
                fontSize: 12.5,
                color: OryvexColors.skyLight,
              ),
            ),
            const SizedBox(height: 24),

            // Primary Action Row
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: (isRunning
                                ? OryvexColors.danger
                                : OryvexColors.bluePrimary)
                            .withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: onLaunchOrStop,
                    icon: Icon(
                      isRunning
                          ? Icons.stop_rounded
                          : Icons.play_arrow_rounded,
                      size: 22,
                    ),
                    label: Text(
                      isRunning ? 'Stop Playing' : 'Launch Game',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRunning
                          ? OryvexColors.danger
                          : OryvexColors.bluePrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 16,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onCreateShortcut,
                  icon: const Icon(Icons.shortcut_rounded, size: 17),
                  label: const Text('Desktop Shortcut'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: OryvexColors.textPrimary,
                    side: const BorderSide(color: OryvexColors.borderStrong),
                    backgroundColor: OryvexColors.bgSurface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onOpenFolder,
                  icon: const Icon(Icons.folder_open_rounded, size: 17),
                  label: const Text('Open Folder'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: OryvexColors.textSecondary,
                    side: const BorderSide(color: OryvexColors.borderMuted),
                    backgroundColor: OryvexColors.bgSurface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),

            // Telemetry Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 620 ? 3 : 2;
                const spacing = 12.0;
                final cardWidth =
                    (constraints.maxWidth - (spacing * (cols - 1))) / cols;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    _TelemetryCard(
                      width: cardWidth,
                      label: 'DISCORD APP ID',
                      value: game.appId.isEmpty ? 'Custom' : game.appId,
                      mono: true,
                    ),
                    _TelemetryCard(
                      width: cardWidth,
                      label: 'TARGET EXECUTABLE',
                      value: game.exe,
                      mono: true,
                    ),
                    _TelemetryCard(
                      width: cardWidth,
                      label: 'SESSION TIMER',
                      value: isRunning
                          ? _formatDuration(session!.elapsed)
                          : '00:00:00',
                      mono: true,
                      highlight: isRunning,
                    ),
                    _TelemetryCard(
                      width: cardWidth,
                      label: 'PROCESS PID',
                      value: isRunning ? '${session!.pid}' : 'Idle',
                      mono: true,
                      highlight: isRunning,
                    ),
                    _TelemetryCard(
                      width: cardWidth,
                      label: 'DETECTION MODE',
                      value: game.usesNewDetection
                          ? 'Fallback Title Exe'
                          : 'Verified Win32 Path',
                    ),
                    _TelemetryCard(
                      width: cardWidth,
                      label: 'FAVORITE',
                      value: game.isFavorite ? 'Pinned' : 'Standard',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TelemetryCard extends StatelessWidget {
  const _TelemetryCard({
    required this.width,
    required this.label,
    required this.value,
    this.mono = false,
    this.highlight = false,
  });

  final double width;
  final String label;
  final String value;
  final bool mono;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OryvexColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight
              ? OryvexColors.success.withValues(alpha: 0.45)
              : OryvexColors.borderMuted,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: OryvexColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mono
                ? OryvexTheme.mono(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: highlight
                        ? OryvexColors.success
                        : OryvexColors.textPrimary,
                  )
                : TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: highlight
                        ? OryvexColors.success
                        : OryvexColors.textPrimary,
                  ),
          ),
        ],
      ),
    );
  }
}
