import 'package:flutter/material.dart';

import '../models/game_entry.dart';
import '../theme/oryvex_theme.dart';

class SidebarLibrary extends StatelessWidget {
  const SidebarLibrary({
    super.key,
    required this.games,
    required this.selectedGame,
    required this.runningKeys,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onSelectGame,
    required this.onToggleFavorite,
    required this.onCreateShortcut,
    required this.onOpenFolder,
    required this.onDeleteGame,
    required this.onOpenAddModal,
  });

  final List<LibraryGame> games;
  final LibraryGame? selectedGame;
  final Set<String> runningKeys;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<LibraryGame> onSelectGame;
  final ValueChanged<LibraryGame> onToggleFavorite;
  final ValueChanged<LibraryGame> onCreateShortcut;
  final ValueChanged<LibraryGame> onOpenFolder;
  final ValueChanged<LibraryGame> onDeleteGame;
  final VoidCallback onOpenAddModal;

  @override
  Widget build(BuildContext context) {
    final term = searchQuery.trim().toLowerCase();
    final filtered = games.where((g) {
      if (term.isEmpty) return true;
      return g.name.toLowerCase().contains(term) ||
          g.exe.toLowerCase().contains(term);
    }).toList()
      ..sort((a, b) {
        if (a.isFavorite != b.isFavorite) {
          return a.isFavorite ? -1 : 1;
        }
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    return Container(
      width: 300,
      decoration: const BoxDecoration(
        color: OryvexColors.bgBase,
        border: Border(
          right: BorderSide(color: OryvexColors.borderMuted, width: 1),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text(
                      'MY LIBRARY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: OryvexColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: OryvexColors.bgElevated,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '${games.length}',
                        style: OryvexTheme.mono(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: OryvexColors.skyLight,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  onChanged: onSearchChanged,
                  style: const TextStyle(
                    fontSize: 13,
                    color: OryvexColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Filter library...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 17,
                      color: OryvexColors.textMuted,
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: onOpenAddModal,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(
                      'Add Game from Discord DB',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: OryvexColors.bluePrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            games.isEmpty
                                ? Icons.sports_esports_outlined
                                : Icons.search_off_rounded,
                            size: 36,
                            color: OryvexColors.textMuted.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            games.isEmpty
                                ? 'No games in your library yet.'
                                : 'No games match your filter.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: OryvexColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final game = filtered[index];
                      final isSelected = selectedGame?.gameKey == game.gameKey;
                      final isRunning = runningKeys.contains(game.gameKey);
                      return _LibraryItemTile(
                        game: game,
                        isSelected: isSelected,
                        isRunning: isRunning,
                        onTap: () => onSelectGame(game),
                        onToggleFavorite: () => onToggleFavorite(game),
                        onCreateShortcut: () => onCreateShortcut(game),
                        onOpenFolder: () => onOpenFolder(game),
                        onDelete: () => onDeleteGame(game),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _LibraryItemTile extends StatefulWidget {
  const _LibraryItemTile({
    required this.game,
    required this.isSelected,
    required this.isRunning,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onCreateShortcut,
    required this.onOpenFolder,
    required this.onDelete,
  });

  final LibraryGame game;
  final bool isSelected;
  final bool isRunning;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onCreateShortcut;
  final VoidCallback onOpenFolder;
  final VoidCallback onDelete;

  @override
  State<_LibraryItemTile> createState() => _LibraryItemTileState();
}

class _LibraryItemTileState extends State<_LibraryItemTile> {
  bool _hovering = false;

  Future<void> _showContextMenu(BuildContext context, Offset globalPos) async {
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        globalPos.dx,
        globalPos.dy,
        globalPos.dx + 1,
        globalPos.dy + 1,
      ),
      color: OryvexColors.bgElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: OryvexColors.borderStrong),
      ),
      items: [
        PopupMenuItem(
          value: 'favorite',
          child: Row(
            children: [
              Icon(
                widget.game.isFavorite
                    ? Icons.star_outline_rounded
                    : Icons.star_rounded,
                size: 16,
                color: OryvexColors.skyLight,
              ),
              const SizedBox(width: 8),
              Text(
                widget.game.isFavorite ? 'Remove Favorite' : 'Pin as Favorite',
                style: const TextStyle(fontSize: 12.5),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'shortcut',
          child: Row(
            children: [
              Icon(Icons.shortcut_rounded, size: 16, color: OryvexColors.skyLight),
              SizedBox(width: 8),
              Text('Create Desktop Shortcut', style: TextStyle(fontSize: 12.5)),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'folder',
          child: Row(
            children: [
              Icon(Icons.folder_open_rounded, size: 16, color: OryvexColors.skyLight),
              SizedBox(width: 8),
              Text('Open Game Folder', style: TextStyle(fontSize: 12.5)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, size: 16, color: OryvexColors.danger),
              SizedBox(width: 8),
              Text(
                'Delete from Library',
                style: TextStyle(fontSize: 12.5, color: OryvexColors.danger),
              ),
            ],
          ),
        ),
      ],
    );

    if (choice == 'favorite') widget.onToggleFavorite();
    if (choice == 'shortcut') widget.onCreateShortcut();
    if (choice == 'folder') widget.onOpenFolder();
    if (choice == 'delete') widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.isSelected
        ? OryvexColors.blueDeep.withValues(alpha: 0.65)
        : _hovering
            ? OryvexColors.bgHover
            : Colors.transparent;

    final border = widget.isSelected
        ? OryvexColors.bluePrimary.withValues(alpha: 0.75)
        : Colors.transparent;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onSecondaryTapDown: (d) => _showContextMenu(context, d.globalPosition),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: 1),
          ),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.isRunning
                          ? OryvexColors.success
                          : OryvexColors.textMuted.withValues(alpha: 0.45),
                      boxShadow: widget.isRunning
                          ? [
                              BoxShadow(
                                color: OryvexColors.success.withValues(alpha: 0.7),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.game.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: widget.isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: OryvexColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.game.exe,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OryvexTheme.mono(
                            fontSize: 10.5,
                            color: OryvexColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: widget.onToggleFavorite,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        widget.game.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 16,
                        color: widget.game.isFavorite
                            ? OryvexColors.cyanAccent
                            : OryvexColors.textMuted.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
