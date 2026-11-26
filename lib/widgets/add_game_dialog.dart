import 'dart:async';

import 'package:flutter/material.dart';

import '../models/game_entry.dart';
import '../theme/oryvex_theme.dart';

class AddGameDialog extends StatefulWidget {
  const AddGameDialog({
    super.key,
    required this.databaseGames,
    required this.existingKeys,
    required this.onAddGame,
    required this.onSyncDatabase,
  });

  final List<DetectableGame> databaseGames;
  final Set<String> existingKeys;
  final Future<void> Function(LibraryGame game) onAddGame;
  final Future<void> Function() onSyncDatabase;

  @override
  State<AddGameDialog> createState() => _AddGameDialogState();
}

class _AddGameDialogState extends State<AddGameDialog> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _customNameCtrl = TextEditingController();
  final TextEditingController _customIdCtrl = TextEditingController();
  final TextEditingController _customExeCtrl = TextEditingController();

  int _tabIndex = 0; // 0 = Discord DB, 1 = Custom Game
  int _detectionFilter = 0; // 0 = All, 1 = Verified Win32, 2 = New Detection
  String _debouncedQuery = '';
  Timer? _debounce;
  bool _syncing = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _customNameCtrl.dispose();
    _customIdCtrl.dispose();
    _customExeCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 160), () {
      if (mounted) {
        setState(() => _debouncedQuery = value.trim().toLowerCase());
      }
    });
  }

  List<DetectableGame> get _filteredGames {
    final q = _debouncedQuery;
    final List<DetectableGame> out = [];
    for (final g in widget.databaseGames) {
      if (widget.existingKeys.contains(g.gameKey)) continue;
      if (_detectionFilter == 1 && g.usesNewDetection) continue;
      if (_detectionFilter == 2 && !g.usesNewDetection) continue;
      if (q.isNotEmpty) {
        final matchName = g.name.toLowerCase().contains(q);
        final matchExe = g.exe.toLowerCase().contains(q);
        final matchId = g.id.toLowerCase().contains(q);
        if (!matchName && !matchExe && !matchId) continue;
      }
      out.add(g);
    }
    return out;
  }

  Future<bool> _confirmNewDetectionWarning(DetectableGame game) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: OryvexColors.bgSurface,
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: OryvexColors.warning),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'New Discord Detection Notice',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              '"${game.name}" does not list a classic Win32 executable path in Discord\'s detectable API. '
              'Oryvex will generate a fallback executable (${game.exe}), which may not be recognized automatically by Discord for all quests.\n\n'
              'Do you still want to add it to your library?',
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: OryvexColors.textSecondary,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: OryvexColors.bluePrimary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Add Anyway'),
            ),
          ],
        );
      },
    );
    return result == true;
  }

  Future<void> _selectDatabaseGame(DetectableGame game) async {
    if (game.usesNewDetection) {
      final proceed = await _confirmNewDetectionWarning(game);
      if (!proceed) return;
    }

    await widget.onAddGame(
      LibraryGame(
        appId: game.id,
        name: game.name,
        exe: game.exe,
        isFavorite: false,
        usesNewDetection: game.usesNewDetection,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _submitCustomGame() async {
    final name = _customNameCtrl.text.trim();
    var exe = _customExeCtrl.text.trim();
    final appId = _customIdCtrl.text.trim();
    if (name.isEmpty || exe.isEmpty) return;
    if (!exe.toLowerCase().endsWith('.exe')) {
      exe = '$exe.exe';
    }

    await widget.onAddGame(
      LibraryGame(
        appId: appId,
        name: name,
        exe: exe,
        isFavorite: false,
        usesNewDetection: false,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _tabIndex == 0 ? _filteredGames : const <DetectableGame>[];

    return Dialog(
      insetPadding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 620),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 14, 14),
              decoration: const BoxDecoration(
                color: OryvexColors.bgBase,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                border: Border(
                  bottom: BorderSide(color: OryvexColors.borderMuted),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.sports_esports_rounded,
                    color: OryvexColors.cyanAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Add Game to Oryvex Library',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: OryvexColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  _TabPill(
                    label: 'Discord Database',
                    active: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                  const SizedBox(width: 6),
                  _TabPill(
                    label: 'Custom Exe',
                    active: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 19),
                  ),
                ],
              ),
            ),

            if (_tabIndex == 0) ...[
              // Search & Filter Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            autofocus: true,
                            onChanged: _onSearchChanged,
                            style: const TextStyle(fontSize: 13.5),
                            decoration: const InputDecoration(
                              hintText: 'Search by game name, .exe filename, or Discord App ID...',
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                size: 18,
                                color: OryvexColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: _syncing
                              ? null
                              : () async {
                                  setState(() => _syncing = true);
                                  await widget.onSyncDatabase();
                                  if (mounted) setState(() => _syncing = false);
                                },
                          icon: _syncing
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: OryvexColors.cyanAccent,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Sync'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: OryvexColors.skyLight,
                            side: const BorderSide(
                              color: OryvexColors.borderStrong,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _FilterChipButton(
                          label: 'All',
                          selected: _detectionFilter == 0,
                          onTap: () => setState(() => _detectionFilter = 0),
                        ),
                        const SizedBox(width: 6),
                        _FilterChipButton(
                          label: 'Verified Win32',
                          selected: _detectionFilter == 1,
                          onTap: () => setState(() => _detectionFilter = 1),
                        ),
                        const SizedBox(width: 6),
                        _FilterChipButton(
                          label: 'New Detection',
                          selected: _detectionFilter == 2,
                          onTap: () => setState(() => _detectionFilter = 2),
                        ),
                        const Spacer(),
                        Text(
                          '${filtered.length} available',
                          style: OryvexTheme.mono(
                            fontSize: 11.5,
                            color: OryvexColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          widget.databaseGames.isEmpty
                              ? 'Database not synced yet. Click Sync to download Discord\'s detectable list.'
                              : 'No matching games found.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: OryvexColors.textMuted,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          final game = filtered[index];
                          return Material(
                            color: OryvexColors.bgCard,
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              onTap: () => _selectDatabaseGame(game),
                              borderRadius: BorderRadius.circular(10),
                              hoverColor: OryvexColors.bgHover,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: OryvexColors.borderMuted,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  game.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: OryvexColors
                                                        .textPrimary,
                                                  ),
                                                ),
                                              ),
                                              if (game.usesNewDetection) ...[
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: OryvexColors
                                                        .warningSoft,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5),
                                                  ),
                                                  child: const Text(
                                                    'NEW',
                                                    style: TextStyle(
                                                      fontSize: 9.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          OryvexColors.warning,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${game.exe}   •   ID: ${game.id}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: OryvexTheme.mono(
                                              fontSize: 11,
                                              color: OryvexColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: OryvexColors.blueDeep
                                            .withValues(alpha: 0.8),
                                        borderRadius: BorderRadius.circular(7),
                                        border: Border.all(
                                          color: OryvexColors.borderStrong,
                                        ),
                                      ),
                                      child: const Text(
                                        '+ ADD',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: OryvexColors.cyanAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ] else ...[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add Custom Executable Entry',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: OryvexColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Define a custom game name and relative Windows executable path (for example: win64/cs2.exe or MyGame.exe).',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: OryvexColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: _customNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Game Display Name',
                          hintText: 'e.g. Valorant',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _customExeCtrl,
                        style: OryvexTheme.mono(
                          fontSize: 13,
                          color: OryvexColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Executable Relative Path',
                          hintText: 'e.g. shooter/valorant-win64-shipping.exe',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _customIdCtrl,
                        style: OryvexTheme.mono(
                          fontSize: 13,
                          color: OryvexColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Discord App ID (optional)',
                          hintText: 'e.g. 700136079562375258',
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: _submitCustomGame,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add Custom Game'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: OryvexColors.bluePrimary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active ? OryvexColors.bluePrimary : OryvexColors.bgSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? OryvexColors.cyanAccent : OryvexColors.borderMuted,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : OryvexColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? OryvexColors.blueDeep.withValues(alpha: 0.8)
              : OryvexColors.bgBase,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: selected ? OryvexColors.bluePrimary : OryvexColors.borderMuted,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? OryvexColors.cyanAccent : OryvexColors.textMuted,
          ),
        ),
      ),
    );
  }
}
