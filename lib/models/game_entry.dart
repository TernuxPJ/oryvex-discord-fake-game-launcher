import 'dart:io';

class DetectableGame {
  const DetectableGame({
    required this.id,
    required this.name,
    required this.exe,
    required this.isLauncher,
    required this.usesNewDetection,
  });

  final String id;
  final String name;
  final String exe;
  final bool isLauncher;
  final bool usesNewDetection;

  String get gameKey => '$id::$exe';
}

class LibraryGame {
  const LibraryGame({
    required this.appId,
    required this.name,
    required this.exe,
    this.isFavorite = false,
    this.usesNewDetection = false,
  });

  final String appId;
  final String name;
  final String exe;
  final bool isFavorite;
  final bool usesNewDetection;

  String get gameKey => '$appId::$exe';

  LibraryGame copyWith({
    String? appId,
    String? name,
    String? exe,
    bool? isFavorite,
    bool? usesNewDetection,
  }) {
    return LibraryGame(
      appId: appId ?? this.appId,
      name: name ?? this.name,
      exe: exe ?? this.exe,
      isFavorite: isFavorite ?? this.isFavorite,
      usesNewDetection: usesNewDetection ?? this.usesNewDetection,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appId': appId,
      'name': name,
      'exe': exe,
      'isFavorite': isFavorite,
      'usesNewDetection': usesNewDetection,
    };
  }

  factory LibraryGame.fromJson(Map<String, dynamic> json) {
    return LibraryGame(
      appId: (json['appId'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Unknown Game').toString(),
      exe: (json['exe'] ?? '').toString(),
      isFavorite: json['isFavorite'] == true,
      usesNewDetection: json['usesNewDetection'] == true,
    );
  }
}

class RunningSession {
  RunningSession({
    required this.gameKey,
    required this.game,
    required this.process,
    required this.exePath,
    required this.startedAt,
  });

  final String gameKey;
  final LibraryGame game;
  final Process process;
  final String exePath;
  final DateTime startedAt;

  int get pid => process.pid;

  Duration get elapsed => DateTime.now().difference(startedAt);
}

enum LogLevel { info, success, warning, error }

class LogEntry {
  LogEntry({
    required this.timestamp,
    required this.message,
    this.level = LogLevel.info,
  });

  final DateTime timestamp;
  final String message;
  final LogLevel level;

  String get formattedTime {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.tagName,
    required this.releaseName,
    required this.releaseNotes,
    required this.htmlUrl,
    this.installerUrl,
    this.portableZipUrl,
  });

  final String version;
  final String tagName;
  final String releaseName;
  final String releaseNotes;
  final String htmlUrl;
  final String? installerUrl;
  final String? portableZipUrl;
}
