import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'net_client.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../config/app_config.dart';
import '../models/game_entry.dart';

class SyncResult {
  const SyncResult({
    required this.updated,
    required this.totalGames,
    required this.gameListPath,
  });

  final bool updated;
  final int totalGames;
  final String gameListPath;
}

class ShortcutResult {
  const ShortcutResult({
    required this.ok,
    this.path,
    this.error,
  });

  final bool ok;
  final String? path;
  final String? error;
}

class LauncherService {
  Directory? _dataDir;
  List<DetectableGame> _databaseCache = const [];
  final Map<String, RunningSession> _runningSessions = {};
  final StreamController<String> _exitedController =
      StreamController<String>.broadcast();

  Stream<String> get onGameExited => _exitedController.stream;
  List<DetectableGame> get databaseGames => _databaseCache;
  Map<String, RunningSession> get runningSessions =>
      Map.unmodifiable(_runningSessions);

  Future<Directory> getDataDirectory() async {
    if (_dataDir != null) return _dataDir!;

    Directory base;
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'];
      if (appData != null && appData.isNotEmpty) {
        base = Directory(p.join(appData, 'Oryvex', 'DiscordFakeGameLauncher'));
      } else {
        final support = await getApplicationSupportDirectory();
        base = Directory(p.join(support.path, 'OryvexLauncher'));
      }
    } else {
      final support = await getApplicationSupportDirectory();
      base = Directory(p.join(support.path, 'OryvexDiscordFakeGameLauncher'));
    }

    if (!await base.exists()) {
      await base.create(recursive: true);
    }
    _dataDir = base;
    return base;
  }

  Future<File> _myGamesFile() async {
    final dir = await getDataDirectory();
    return File(p.join(dir.path, 'myGames.json'));
  }

  Future<File> _gameListFile() async {
    final dir = await getDataDirectory();
    return File(p.join(dir.path, 'gamelist.json'));
  }

  Future<Directory> _gamesRootDir() async {
    final dir = await getDataDirectory();
    final gamesDir = Directory(p.join(dir.path, 'games'));
    if (!await gamesDir.exists()) {
      await gamesDir.create(recursive: true);
    }
    return gamesDir;
  }

  static String sanitizeFolderName(String raw) {
    var cleaned = raw
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'[\x00-\x1F]'), '_')
        .trim();
    if (cleaned.length > 128) {
      cleaned = cleaned.substring(0, 128);
    }
    return cleaned.isEmpty ? 'UnknownApp' : cleaned;
  }

  static String fallbackExeNameFromTitle(String title) {
    var base = sanitizeFolderName(title).replaceAll(RegExp(r'\s+'), ' ').trim();
    if (base.length > 120) {
      base = base.substring(0, 120);
    }
    if (base.isEmpty) base = 'Game';
    return base.toLowerCase().endsWith('.exe') ? base : '$base.exe';
  }

  static String normalizeExeRelPath(String exeName) {
    return exeName
        .replaceAll('\\', Platform.pathSeparator)
        .replaceAll('/', Platform.pathSeparator);
  }

  static Map<String, dynamic>? _pickBestExecutable(Map<String, dynamic> entry) {
    final rawExes = entry['executables'];
    if (rawExes is! List) return null;

    Map<String, dynamic>? anyWin32;
    for (final item in rawExes) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final os = (map['os'] ?? '').toString().toLowerCase();
      final name = (map['name'] ?? '').toString().trim();
      final isLauncher = map['is_launcher'] == true;
      if (os == 'win32' && name.isNotEmpty) {
        if (!isLauncher) return map;
        anyWin32 ??= map;
      }
    }
    return anyWin32;
  }

  List<DetectableGame> _parseDetectableJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) return const [];

    final List<DetectableGame> result = [];
    for (final item in decoded) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final name = (map['name'] ?? '').toString().trim();
      if (name.isEmpty) continue;

      final bestExe = _pickBestExecutable(map);
      final appId = (map['id'] ?? '').toString();
      final exeName = (bestExe != null && (bestExe['name'] ?? '').toString().trim().isNotEmpty)
          ? bestExe['name'].toString().trim()
          : fallbackExeNameFromTitle(name);

      result.add(
        DetectableGame(
          id: appId,
          name: name,
          exe: exeName,
          isLauncher: bestExe?['is_launcher'] == true,
          usesNewDetection: bestExe == null,
        ),
      );
    }

    result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return result;
  }

  Future<void> loadLocalDatabaseCache() async {
    final file = await _gameListFile();
    if (await file.exists()) {
      try {
        final raw = await file.readAsString();
        final parsed = _parseDetectableJson(raw);
        if (parsed.isNotEmpty) {
          _databaseCache = parsed;
          return;
        }
      } catch (_) {
        // Fall through to bundled starter catalog.
      }
    }

    // Load bundled offline starter catalog so the app is usable immediately
    // even before Discord API finishes syncing or when offline.
    try {
      final bundled = await rootBundle.loadString('assets/data/detectable_fallback.json');
      final parsed = _parseDetectableJson(bundled);
      if (parsed.isNotEmpty) {
        _databaseCache = parsed;
      }
    } catch (_) {
      // Ignore if asset is unavailable in unit tests.
    }
  }

  Future<SyncResult> syncGameList() async {
    final file = await _gameListFile();
    final body = await NetClient.getText(
      AppConfig.discordDetectableUrl,
      headers: {
        'User-Agent': 'OryvexDiscordFakeGameLauncher/${AppConfig.appVersion}',
        'Accept': 'application/json',
      },
      timeout: const Duration(seconds: 25),
    );

    final remoteTrimmed = body.trim();
    String? localTrimmed;
    if (await file.exists()) {
      try {
        localTrimmed = (await file.readAsString()).trim();
      } catch (_) {
        localTrimmed = null;
      }
    }

    var updated = false;
    if (localTrimmed != remoteTrimmed) {
      if (localTrimmed != null) {
        try {
          await file.copy('${file.path}.bak');
        } catch (_) {
          // Ignore backup error.
        }
      }
      await file.writeAsString('$remoteTrimmed\n');
      updated = true;
    }

    _databaseCache = _parseDetectableJson(remoteTrimmed);
    return SyncResult(
      updated: updated,
      totalGames: _databaseCache.length,
      gameListPath: file.path,
    );
  }

  Future<List<LibraryGame>> loadMyGames() async {
    final file = await _myGamesFile();
    if (!await file.exists()) return [];
    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((m) => LibraryGame.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMyGames(List<LibraryGame> games) async {
    final file = await _myGamesFile();
    const encoder = JsonEncoder.withIndent('  ');
    final jsonText = encoder.convert(games.map((g) => g.toJson()).toList());
    await file.writeAsString('$jsonText\n');
  }

  Future<String?> findDummyGameTemplate() async {
    final envOverride = Platform.environment['ORYVEX_DUMMY_EXE'];
    if (envOverride != null && envOverride.isNotEmpty) {
      if (await File(envOverride).exists()) return envOverride;
    }

    final exeDir = p.dirname(Platform.resolvedExecutable);
    final candidates = [
      p.join(exeDir, 'data', 'dummy', 'oryvex_dummy_game.exe'),
      p.join(exeDir, 'oryvex_dummy_game.exe'),
      p.join(exeDir, 'dummy', 'oryvex_dummy_game.exe'),
      p.join(Directory.current.path, 'build', 'windows', 'x64', 'runner', 'Release', 'data', 'dummy', 'oryvex_dummy_game.exe'),
      p.join(Directory.current.path, 'build', 'windows', 'x64', 'runner', 'Debug', 'data', 'dummy', 'oryvex_dummy_game.exe'),
    ];

    for (final candidate in candidates) {
      if (await File(candidate).exists()) {
        return candidate;
      }
    }
    return null;
  }

  Future<({String destExePath, String workingDirectory})> ensureFakeExeForGame(
    LibraryGame game,
  ) async {
    final dummySource = await findDummyGameTemplate();
    if (dummySource == null) {
      throw StateError(
        'Could not locate oryvex_dummy_game.exe in data/dummy/. '
        'Build the Windows release bundle or set ORYVEX_DUMMY_EXE.',
      );
    }

    final gamesRoot = await _gamesRootDir();
    final appIdFolder =
        game.appId.trim().isNotEmpty ? sanitizeFolderName(game.appId) : sanitizeFolderName(game.name);

    final exeRelPath = normalizeExeRelPath(game.exe);
    final dirPart = p.dirname(exeRelPath);
    final exeFolderPart = (dirPart == '.' || dirPart.isEmpty) ? '' : dirPart;
    final exeFileName = p.basename(exeRelPath);

    final gameFolder = exeFolderPart.isEmpty
        ? Directory(p.join(gamesRoot.path, appIdFolder))
        : Directory(p.join(gamesRoot.path, appIdFolder, exeFolderPart));

    if (!await gameFolder.exists()) {
      await gameFolder.create(recursive: true);
    }

    final destExePath = p.join(gameFolder.path, exeFileName);
    final destFile = File(destExePath);
    if (!await destFile.exists()) {
      await File(dummySource).copy(destExePath);
    }

    return (destExePath: destExePath, workingDirectory: gameFolder.path);
  }

  bool isGameRunning(LibraryGame game) => _runningSessions.containsKey(game.gameKey);

  RunningSession? sessionFor(LibraryGame game) => _runningSessions[game.gameKey];

  Future<RunningSession> launchGame(LibraryGame game) async {
    final existing = _runningSessions[game.gameKey];
    if (existing != null) return existing;

    final prepared = await ensureFakeExeForGame(game);
    final displayName = game.name.trim().isNotEmpty
        ? game.name.trim()
        : p.basenameWithoutExtension(prepared.destExePath);

    final process = await Process.start(
      prepared.destExePath,
      [displayName],
      workingDirectory: prepared.workingDirectory,
      runInShell: false,
    );

    final session = RunningSession(
      gameKey: game.gameKey,
      game: game,
      process: process,
      exePath: prepared.destExePath,
      startedAt: DateTime.now(),
    );

    _runningSessions[game.gameKey] = session;

    unawaited(
      process.exitCode.then((_) {
        if (_runningSessions[game.gameKey]?.pid == process.pid) {
          _runningSessions.remove(game.gameKey);
          if (!_exitedController.isClosed) {
            _exitedController.add(game.gameKey);
          }
        }
      }),
    );

    return session;
  }

  Future<bool> stopGame(LibraryGame game) async {
    final session = _runningSessions.remove(game.gameKey);
    if (session == null) return false;
    try {
      session.process.kill();
    } catch (_) {
      // Process may already have exited.
    }
    return true;
  }

  Future<int> stopAllGames() async {
    final keys = _runningSessions.keys.toList();
    var count = 0;
    for (final key in keys) {
      final session = _runningSessions.remove(key);
      if (session != null) {
        try {
          session.process.kill();
        } catch (_) {}
        count++;
      }
    }
    return count;
  }

  Future<ShortcutResult> createDesktopShortcut(LibraryGame game) async {
    if (!Platform.isWindows) {
      return const ShortcutResult(
        ok: false,
        error: 'Desktop shortcuts (.lnk) are only supported on Windows.',
      );
    }

    try {
      final prepared = await ensureFakeExeForGame(game);
      final userProfile = Platform.environment['USERPROFILE'] ?? '';
      if (userProfile.isEmpty) {
        return const ShortcutResult(
          ok: false,
          error: 'Could not determine Windows USERPROFILE directory.',
        );
      }

      final desktopDir = p.join(userProfile, 'Desktop');
      final baseName = sanitizeFolderName(
        game.name.trim().isNotEmpty
            ? game.name
            : p.basenameWithoutExtension(prepared.destExePath),
      );

      var shortcutPath = p.join(desktopDir, '$baseName.lnk');
      if (await File(shortcutPath).exists()) {
        for (var i = 2; i < 1000; i++) {
          final candidate = p.join(desktopDir, '$baseName ($i).lnk');
          if (!await File(candidate).exists()) {
            shortcutPath = candidate;
            break;
          }
        }
      }

      String psEscape(String v) => v.replaceAll("'", "''");
      final displayName = game.name.trim().isNotEmpty
          ? game.name.trim()
          : p.basename(prepared.destExePath);

      final script = '''
\$ws = New-Object -ComObject WScript.Shell;
\$sc = \$ws.CreateShortcut('${psEscape(shortcutPath)}');
\$sc.TargetPath = '${psEscape(prepared.destExePath)}';
\$sc.WorkingDirectory = '${psEscape(prepared.workingDirectory)}';
\$sc.Arguments = '"${psEscape(displayName)}"';
\$sc.Description = 'Oryvex Discord Fake Game Launcher - ${psEscape(displayName)}';
\$sc.Save();
''';

      final result = await Process.run(
        'powershell.exe',
        ['-NoProfile', '-NonInteractive', '-Command', script],
      );

      if (result.exitCode != 0) {
        return ShortcutResult(
          ok: false,
          error: (result.stderr ?? 'PowerShell shortcut creation failed').toString().trim(),
        );
      }

      return ShortcutResult(ok: true, path: shortcutPath);
    } catch (e) {
      return ShortcutResult(ok: false, error: e.toString());
    }
  }

  Future<void> openGameFolder(LibraryGame game) async {
    final gamesRoot = await _gamesRootDir();
    final appIdFolder =
        game.appId.trim().isNotEmpty ? sanitizeFolderName(game.appId) : sanitizeFolderName(game.name);
    final folder = Directory(p.join(gamesRoot.path, appIdFolder));
    final target = await folder.exists() ? folder.path : gamesRoot.path;

    if (Platform.isWindows) {
      await Process.start('explorer.exe', [target]);
    } else if (Platform.isMacOS) {
      await Process.start('open', [target]);
    } else {
      await Process.start('xdg-open', [target]);
    }
  }

  void dispose() {
    for (final session in _runningSessions.values) {
      try {
        session.process.kill();
      } catch (_) {}
    }
    _runningSessions.clear();
    _exitedController.close();
  }
}
