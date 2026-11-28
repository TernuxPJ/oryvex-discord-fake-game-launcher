import 'package:flutter/material.dart';

import '../models/game_entry.dart';
import '../theme/oryvex_theme.dart';
import 'oryvex_earth_globe.dart';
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
    return OryvexDotGridBackground(
      dotColor: session != null ? OryvexColors.success : OryvexColors.blueBright,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final slide = Tween<Offset>(
            begin: const Offset(0, 0.025),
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
      ),
    );
  }

  Widget _buildEmptyState() {
    return LayoutBuilder(
      key: const ValueKey('empty_hero'),
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 780;
        final copyCol = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: OryvexColors.bluePrimary.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: OryvexColors.blueBright.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const OryvexPulseDot(color: OryvexColors.success, size: 7),
                  const SizedBox(width: 6),
                  Text(
                    'ORYVEX PRESENCE ENGINE',
                    style: OryvexTheme.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: OryvexColors.cyanAccent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Broadcast any game,\nzero overhead.',
              textAlign: wide ? TextAlign.left : TextAlign.center,
              style: OryvexTheme.display(
                fontSize: wide ? 36 : 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.0,
                height: 1.08,
              ),
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Text(
                'Select a game from your library or add any verified title from Discord\'s detectable games database to launch an ultra-light native Win32 presence process.',
                textAlign: wide ? TextAlign.left : TextAlign.center,
                style: OryvexTheme.sans(
                  fontSize: 14,
                  height: 1.6,
                  color: OryvexColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: wide ? WrapAlignment.start : WrapAlignment.center,
              children: [
                _PrimaryPillButton(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'Browse Discord Games Database',
                  color: OryvexColors.bluePrimary,
                  onPressed: onOpenAddModal,
                ),
              ],
            ),
          ],
        );

        final globeCard = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: OryvexGlobeFrame(
            isActive: false,
            statusLabel: 'Standby · Ready',
            onTapOrb: onOpenAddModal,
            globeSize: 236,
          ),
        );

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 6, child: copyCol),
                        const SizedBox(width: 32),
                        Expanded(flex: 5, child: globeCard),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const OryvexLogoMark(size: 56),
                        const SizedBox(height: 16),
                        copyCol,
                        const SizedBox(height: 28),
                        globeCard,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGameStage(LibraryGame game) {
    final isRunning = session != null;

    return SingleChildScrollView(
      key: ValueKey('hero_${game.gameKey}'),
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 780;

          final leftHeader = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status badge row
              Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isRunning
                          ? OryvexColors.successSoft
                          : OryvexColors.bgElevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isRunning
                            ? OryvexColors.success.withValues(alpha: 0.5)
                            : OryvexColors.borderStrong,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OryvexPulseDot(
                          color: isRunning
                              ? OryvexColors.success
                              : OryvexColors.blueBright,
                          size: 7,
                          active: isRunning,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isRunning ? 'PLAYING NOW' : 'READY TO LAUNCH',
                          style: OryvexTheme.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isRunning
                                ? OryvexColors.success
                                : OryvexColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (game.usesNewDetection) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: OryvexColors.warningSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: OryvexColors.warning.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 13,
                            color: OryvexColors.warning,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'FALLBACK',
                            style: OryvexTheme.mono(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: OryvexColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Spacer(),
                  _IconPillButton(
                    tooltip: game.isFavorite
                        ? 'Remove from Favorites'
                        : 'Pin as Favorite',
                    icon: game.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: game.isFavorite
                        ? OryvexColors.cyanAccent
                        : OryvexColors.textSecondary,
                    onPressed: onToggleFavorite,
                  ),
                  const SizedBox(width: 8),
                  _IconPillButton(
                    tooltip: 'Delete from Library',
                    icon: Icons.delete_outline_rounded,
                    color: OryvexColors.textSecondary,
                    onPressed: onDeleteGame,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Game Title & Executable
              Text(
                game.name,
                style: OryvexTheme.display(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.9,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: OryvexColors.bgSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: OryvexColors.borderMuted),
                ),
                child: SelectableText(
                  game.exe,
                  style: OryvexTheme.mono(
                    fontSize: 12,
                    color: OryvexColors.skyLight,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Primary Action Row
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _PrimaryPillButton(
                    icon: isRunning
                        ? Icons.stop_rounded
                        : Icons.play_arrow_rounded,
                    label: isRunning ? 'Stop Playing' : 'Launch Game',
                    color: isRunning
                        ? OryvexColors.danger
                        : OryvexColors.bluePrimary,
                    onPressed: onLaunchOrStop,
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
                        horizontal: 18,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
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
                        horizontal: 18,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );

          final globeWidget = OryvexGlobeFrame(
            isActive: isRunning,
            statusLabel: isRunning
                ? 'Active · ${_formatDuration(session!.elapsed)}'
                : 'Standby · Idle',
            onTapOrb: onLaunchOrStop,
            globeSize: wide ? 216 : 224,
          );

          final cols = constraints.maxWidth >= 620 ? 3 : 2;
          const spacing = 12.0;
          final cardWidth =
              (constraints.maxWidth - (spacing * (cols - 1))) / cols;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: leftHeader),
                    const SizedBox(width: 24),
                    SizedBox(width: 288, child: globeWidget),
                  ],
                )
              else ...[
                leftHeader,
                const SizedBox(height: 24),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: globeWidget,
                  ),
                ),
              ],
              const SizedBox(height: 26),
              Wrap(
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
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PrimaryPillButton extends StatefulWidget {
  const _PrimaryPillButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  State<_PrimaryPillButton> createState() => _PrimaryPillButtonState();
}

class _PrimaryPillButtonState extends State<_PrimaryPillButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -1.5 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: _hovered ? 0.42 : 0.28),
              blurRadius: _hovered ? 26 : 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: widget.onPressed,
          icon: Icon(widget.icon, size: 21),
          label: Text(
            widget.label,
            style: OryvexTheme.sans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconPillButton extends StatelessWidget {
  const _IconPillButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: OryvexColors.bgSurface,
            shape: BoxShape.circle,
            border: Border.all(color: OryvexColors.borderMuted),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}

class _TelemetryCard extends StatefulWidget {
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
  State<_TelemetryCard> createState() => _TelemetryCardState();
}

class _TelemetryCardState extends State<_TelemetryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent =
        widget.highlight ? OryvexColors.success : OryvexColors.bluePrimary;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: widget.width,
        transform: Matrix4.translationValues(0, _hovered ? -2.5 : 0, 0),
        decoration: BoxDecoration(
          color: _hovered ? OryvexColors.bgElevated : OryvexColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: widget.highlight
                ? OryvexColors.success.withValues(alpha: 0.5)
                : (_hovered
                    ? OryvexColors.blueBright.withValues(alpha: 0.45)
                    : OryvexColors.borderMuted),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _hovered ? 0.44 : 0.25),
              blurRadius: _hovered ? 22 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 2,
              width: double.infinity,
              color: (_hovered || widget.highlight)
                  ? accent
                  : Colors.transparent,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: OryvexTheme.mono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: OryvexColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    widget.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: widget.mono
                        ? OryvexTheme.mono(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: widget.highlight
                                ? OryvexColors.success
                                : OryvexColors.textPrimary,
                          )
                        : OryvexTheme.sans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: widget.highlight
                                ? OryvexColors.success
                                : OryvexColors.textPrimary,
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
