import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/game_entry.dart';

class UpdateService {
  const UpdateService();

  Future<UpdateInfo?> checkForUpdate() async {
    try {
      final response = await http.get(
        Uri.parse(AppConfig.githubLatestReleaseApi),
        headers: {
          'User-Agent': 'OryvexDiscordFakeGameLauncher/${AppConfig.appVersion}',
          'Accept': 'application/vnd.github+json',
          'X-GitHub-Api-Version': '2022-11-28',
        },
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) return null;

      final tagName = (data['tag_name'] ?? '').toString().trim();
      if (tagName.isEmpty) return null;

      final latestVersion = _normalizeVersion(tagName);
      final currentVersion = _normalizeVersion(AppConfig.appVersion);
      if (!_isNewerVersion(latestVersion, currentVersion)) {
        return null;
      }

      String? installerUrl;
      String? portableZipUrl;
      final assets = data['assets'];
      if (assets is List) {
        for (final item in assets) {
          if (item is! Map) continue;
          final name = (item['name'] ?? '').toString().toLowerCase();
          final url = (item['browser_download_url'] ?? '').toString();
          if (url.isEmpty) continue;
          if (name.endsWith('.exe')) {
            installerUrl ??= url;
          } else if (name.endsWith('.zip')) {
            portableZipUrl ??= url;
          }
        }
      }

      return UpdateInfo(
        version: latestVersion,
        tagName: tagName,
        releaseName: (data['name'] ?? tagName).toString(),
        releaseNotes: (data['body'] ?? '').toString().trim(),
        htmlUrl: (data['html_url'] ?? AppConfig.githubReleasesPage).toString(),
        installerUrl: installerUrl,
        portableZipUrl: portableZipUrl,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> openUrl(String url) async {
    if (Platform.isWindows) {
      await Process.start('cmd', ['/c', 'start', '', url], runInShell: false);
    } else if (Platform.isMacOS) {
      await Process.start('open', [url]);
    } else {
      await Process.start('xdg-open', [url]);
    }
  }

  static String _normalizeVersion(String raw) {
    var cleaned = raw.trim();
    if (cleaned.toLowerCase().startsWith('v')) {
      cleaned = cleaned.substring(1);
    }
    if (cleaned.toLowerCase().startsWith('release_')) {
      cleaned = cleaned.substring('release_'.length);
    }
    final plusIdx = cleaned.indexOf('+');
    if (plusIdx != -1) {
      cleaned = cleaned.substring(0, plusIdx);
    }
    return cleaned;
  }

  static bool _isNewerVersion(String latest, String current) {
    final lParts = latest.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final cParts = current.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final len = lParts.length > cParts.length ? lParts.length : cParts.length;
    for (var i = 0; i < len; i++) {
      final l = i < lParts.length ? lParts[i] : 0;
      final c = i < cParts.length ? cParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }
}
