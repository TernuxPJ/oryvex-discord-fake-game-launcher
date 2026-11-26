import 'dart:async';

import 'package:flutter/material.dart';

import '../models/game_entry.dart';
import '../services/launcher_service.dart';
import '../services/update_service.dart';
import '../theme/oryvex_theme.dart';
import '../widgets/activity_console.dart';
import '../widgets/add_game_dialog.dart';
import '../widgets/hero_stage.dart';
import '../widgets/sidebar_library.dart';
import '../widgets/top_bar.dart';
import '../widgets/update_dialog.dart';

class LauncherScreen extends StatefulWidget {
  const LauncherScreen({super.key});

  @override
  State<LauncherScreen> createState() => _LauncherScreenState();
}

class _LauncherScreenState extends State<LauncherScreen> {
  final LauncherService _launcher = LauncherService();
  final UpdateService _updater = const UpdateService();

  List<LibraryGame> _myGames = [];
  LibraryGame? _selectedGame;
  String _searchQuery = '';
  bool _isSyncing = false;
  bool _isCheckingUpdate = false;
  final List<LogEntry> _logs = [];

  StreamSubscription<String>? _exitSub;
  Timer? _sessionTicker;

  @override
  void initState() {
    super.initState();
    _exitSub = _launcher.onGameExited.listen((exitedKey) {
      if (!mounted) return;
      setState(() {});
      _log('Fake game process exited ($exitedKey).', level: LogLevel.warning);
    });

    _sessionTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _launcher.runningSessions.isNotEmpty) {
        setState(() {});
      }
    });

    _bootstrap();
  }

  @override
  void dispose() {
    _sessionTicker?.cancel();
    _exitSub?.cancel();
    _launcher.dispose();
    super.dispose();
  }

  void _log(String message, {LogLevel level = LogLevel.info}) {
    if (!mounted) return;
    setState(() {
      _logs.add(LogEntry(
        timestamp: DateTime.now(),
        message: message,
        level: level,
      ));
      if (_logs.length > 300) {
        _logs.removeAt(0);
      }
    });
  }

  Future<void> _bootstrap() async {
    _log('Oryvex Discord Fake Game Launcher initialized.');
    await _launcher.loadLocalDatabaseCache();
    final loaded = await _launcher.loadMyGames();
    if (mounted) {
      setState(() {
        _myGames = loaded;
        if (_myGames.isNotEmpty) {
          _selectedGame = _myGames.first;
        }
      });
    }
    if (_launcher.databaseGames.isNotEmpty) {
      _log(
        'Catalog ready (${_launcher.databaseGames.length} games loaded). Syncing live Discord DB...',
        level: LogLevel.info,
      );
    }

    await _syncDatabase(silentIfUnchanged: false);
    unawaited(_checkForUpdates(manual: false));
  }

  Future<void> _syncDatabase({bool silentIfUnchanged = false}) async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      final result = await _launcher.syncGameList();
      if (result.updated) {
        _log(
          'Synced ${result.totalGames} detectable games from Discord API.',
          level: LogLevel.success,
        );
      } else if (!silentIfUnchanged) {
        _log(
          'Discord gamelist.json is up-to-date (${result.totalGames} games).',
          level: LogLevel.success,
        );
      }
    } catch (e) {
      if (_launcher.databaseGames.isNotEmpty) {
        _log(
          'Live Discord API unreachable right now; using local catalog (${_launcher.databaseGames.length} games ready).',
          level: LogLevel.warning,
        );
      } else {
        _log('Could not sync Discord API: $e', level: LogLevel.error);
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _checkForUpdates({required bool manual}) async {
    if (_isCheckingUpdate) return;
    setState(() => _isCheckingUpdate = true);
    try {
      final info = await _updater.checkForUpdate();
      if (!mounted) return;
      if (info != null) {
        _log('Update available: ${info.tagName}', level: LogLevel.success);
        await showDialog<void>(
          context: context,
          builder: (_) => UpdateDialog(
            info: info,
            onOpenUrl: (url) => _updater.openUrl(url),
          ),
        );
      } else if (manual) {
        _log('You are running the latest Oryvex release.', level: LogLevel.success);
      }
    } catch (e) {
      if (manual) {
        _log('Update check failed: $e', level: LogLevel.error);
      }
    } finally {
      if (mounted) setState(() => _isCheckingUpdate = false);
    }
  }

  Future<void> _showAnimatedModal(Widget child) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => child,
      transitionBuilder: (_, anim, __, dialog) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: dialog,
          ),
        );
      },
    );
  }

  Future<void> _openAddModal() async {
    await _showAnimatedModal(
      AddGameDialog(
        databaseGames: _launcher.databaseGames,
        existingKeys: _myGames.map((g) => g.gameKey).toSet(),
        onAddGame: _addGameToLibrary,
        onSyncDatabase: () => _syncDatabase(silentIfUnchanged: false),
      ),
    );
  }

  Future<void> _addGameToLibrary(LibraryGame game) async {
    if (_myGames.any((g) => g.gameKey == game.gameKey)) {
      _log('${game.name} is already in your library.', level: LogLevel.warning);
      return;
    }

    final updated = [..._myGames, game];
    await _launcher.saveMyGames(updated);
    if (!mounted) return;
    setState(() {
      _myGames = updated;
      _selectedGame = game;
    });
    _log('Added "${game.name}" (${game.exe}) to library.', level: LogLevel.success);
  }

  Future<void> _toggleFavorite(LibraryGame game) async {
    final updated = _myGames.map((g) {
      if (g.gameKey == game.gameKey) {
        return g.copyWith(isFavorite: !g.isFavorite);
      }
      return g;
    }).toList();

    await _launcher.saveMyGames(updated);
    if (!mounted) return;
    setState(() {
      _myGames = updated;
      if (_selectedGame?.gameKey == game.gameKey) {
        _selectedGame = updated.firstWhere((g) => g.gameKey == game.gameKey);
      }
    });
  }

  Future<void> _deleteGame(LibraryGame game) async {
    if (_launcher.isGameRunning(game)) {
      _log(
        'Stop "${game.name}" before removing it from your library.',
        level: LogLevel.error,
      );
      return;
    }

    final updated = _myGames.where((g) => g.gameKey != game.gameKey).toList();
    await _launcher.saveMyGames(updated);
    if (!mounted) return;
    setState(() {
      _myGames = updated;
      if (_selectedGame?.gameKey == game.gameKey) {
        _selectedGame = updated.isNotEmpty ? updated.first : null;
      }
    });
    _log('Removed "${game.name}" from library.', level: LogLevel.info);
  }

  Future<void> _launchOrStopSelected() async {
    final game = _selectedGame;
    if (game == null) return;

    if (_launcher.isGameRunning(game)) {
      await _launcher.stopGame(game);
      if (mounted) setState(() {});
      _log('Stopped "${game.name}" process.', level: LogLevel.warning);
    } else {
      try {
        final session = await _launcher.launchGame(game);
        if (mounted) setState(() {});
        _log(
          'Launched "${game.name}" (PID ${session.pid}) -> ${session.exePath}',
          level: LogLevel.success,
        );
      } catch (e) {
        _log('Failed to launch "${game.name}": $e', level: LogLevel.error);
      }
    }
  }

  Future<void> _stopAllRunning() async {
    final stopped = await _launcher.stopAllGames();
    if (mounted) setState(() {});
    if (stopped > 0) {
      _log('Terminated $stopped active fake game process(es).', level: LogLevel.warning);
    }
  }

  Future<void> _createShortcut(LibraryGame game) async {
    _log('Creating Windows desktop shortcut for "${game.name}"...');
    final res = await _launcher.createDesktopShortcut(game);
    if (res.ok) {
      _log('Desktop shortcut created: ${res.path}', level: LogLevel.success);
    } else {
      _log('Shortcut failed: ${res.error}', level: LogLevel.error);
    }
  }

  Future<void> _openFolder(LibraryGame game) async {
    try {
      await _launcher.openGameFolder(game);
      _log('Opened game folder for "${game.name}".');
    } catch (e) {
      _log('Could not open folder: $e', level: LogLevel.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final runningKeys = _launcher.runningSessions.keys.toSet();
    final activeSession =
        _selectedGame == null ? null : _launcher.sessionFor(_selectedGame!);

    return Scaffold(
      backgroundColor: OryvexColors.bgVoid,
      body: Column(
        children: [
          TopBar(
            runningCount: runningKeys.length,
            databaseCount: _launcher.databaseGames.length,
            isSyncing: _isSyncing,
            isCheckingUpdate: _isCheckingUpdate,
            onSyncPressed: () => _syncDatabase(silentIfUnchanged: false),
            onCheckUpdatePressed: () => _checkForUpdates(manual: true),
            onStopAllPressed: _stopAllRunning,
          ),
          Expanded(
            child: Row(
              children: [
                SidebarLibrary(
                  games: _myGames,
                  selectedGame: _selectedGame,
                  runningKeys: runningKeys,
                  searchQuery: _searchQuery,
                  onSearchChanged: (q) => setState(() => _searchQuery = q),
                  onSelectGame: (g) => setState(() => _selectedGame = g),
                  onToggleFavorite: _toggleFavorite,
                  onCreateShortcut: _createShortcut,
                  onOpenFolder: _openFolder,
                  onDeleteGame: _deleteGame,
                  onOpenAddModal: _openAddModal,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: HeroStage(
                          selectedGame: _selectedGame,
                          session: activeSession,
                          onLaunchOrStop: _launchOrStopSelected,
                          onCreateShortcut: () {
                            if (_selectedGame != null) {
                              _createShortcut(_selectedGame!);
                            }
                          },
                          onOpenFolder: () {
                            if (_selectedGame != null) {
                              _openFolder(_selectedGame!);
                            }
                          },
                          onToggleFavorite: () {
                            if (_selectedGame != null) {
                              _toggleFavorite(_selectedGame!);
                            }
                          },
                          onDeleteGame: () {
                            if (_selectedGame != null) {
                              _deleteGame(_selectedGame!);
                            }
                          },
                          onOpenAddModal: _openAddModal,
                        ),
                      ),
                      ActivityConsole(
                        logs: _logs,
                        onClear: () => setState(() => _logs.clear()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
