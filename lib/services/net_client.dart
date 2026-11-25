import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Resolves Windows system proxy settings and provides a resilient HTTPS GET
/// client that falls back to Windows native Schannel `curl.exe` whenever
/// BoringSSL hits TLS/proxy issues (e.g. `WRONG_VERSION_NUMBER`).
class NetClient {
  NetClient._();

  static String? _cachedWindowsProxy;
  static bool _proxyInitialized = false;

  /// Call once during app startup before making HTTP requests.
  static Future<void> initialize() async {
    if (_proxyInitialized) return;
    _proxyInitialized = true;
    if (Platform.isWindows) {
      _cachedWindowsProxy = await _detectWindowsSystemProxy();
      HttpOverrides.global = _WindowsProxyHttpOverrides(_cachedWindowsProxy);
    }
  }

  static Future<String?> _detectWindowsSystemProxy() async {
    try {
      final result = await Process.run(
        'reg',
        [
          'query',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings',
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 3));

      if (result.exitCode != 0) return null;
      final out = (result.stdout ?? '').toString();

      final enabledMatch = RegExp(
        r'ProxyEnable\s+REG_DWORD\s+0x([0-9a-fA-F]+)',
      ).firstMatch(out);
      if (enabledMatch == null || int.tryParse(enabledMatch.group(1)!, radix: 16) == 0) {
        return null;
      }

      final serverMatch = RegExp(
        r'ProxyServer\s+REG_SZ\s+(.+)',
      ).firstMatch(out);
      if (serverMatch == null) return null;

      return parseProxyServerValue(serverMatch.group(1)!.trim());
    } catch (_) {
      return null;
    }
  }

  /// Parses Windows `ProxyServer` strings such as:
  /// - `127.0.0.1:10809`
  /// - `http=127.0.0.1:10809;https=127.0.0.1:10809`
  /// - `http://127.0.0.1:2080`
  static String? parseProxyServerValue(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    String selected = trimmed;
    if (trimmed.contains('=')) {
      final parts = trimmed.split(';');
      String? httpsPart;
      String? httpPart;
      for (final part in parts) {
        final kv = part.split('=');
        if (kv.length != 2) continue;
        final scheme = kv[0].trim().toLowerCase();
        final value = kv[1].trim();
        if (scheme == 'https' && value.isNotEmpty) {
          httpsPart = value;
        } else if (scheme == 'http' && value.isNotEmpty) {
          httpPart = value;
        }
      }
      selected = httpsPart ?? httpPart ?? '';
    }

    selected = selected
        .replaceFirst(RegExp(r'^https?://', caseSensitive: false), '')
        .replaceFirst(RegExp(r'^socks5h?://', caseSensitive: false), '')
        .trim();

    if (selected.isEmpty || !selected.contains(':')) return null;
    return selected;
  }

  /// Fetches text/JSON from [url] with automatic fallback to Windows native
  /// `curl.exe` (Schannel TLS + system proxy) if Dart's BoringSSL client fails.
  static Future<String> getText(
    String url, {
    Map<String, String> headers = const {},
    Duration timeout = const Duration(seconds: 25),
  }) async {
    Object? dartError;

    // 1. Primary attempt: Dart HTTP client (with WindowsProxyHttpOverrides)
    try {
      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(timeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body;
      }
      dartError = HttpException(
        'HTTP ${response.statusCode} ${response.reasonPhrase ?? ''}'.trim(),
      );
    } catch (e) {
      dartError = e;
    }

    // 2. Windows native curl.exe fallback (uses Windows Schannel TLS)
    if (Platform.isWindows) {
      final curlResult = await _fetchWithWindowsCurl(
        url,
        headers: headers,
        timeoutSeconds: timeout.inSeconds.clamp(8, 60),
        proxy: _cachedWindowsProxy,
      );
      if (curlResult != null && curlResult.trim().isNotEmpty) {
        return curlResult;
      }

      // 3. Direct curl.exe fallback bypassing any broken system proxy
      final directResult = await _fetchWithWindowsCurl(
        url,
        headers: headers,
        timeoutSeconds: timeout.inSeconds.clamp(8, 60),
        bypassProxy: true,
      );
      if (directResult != null && directResult.trim().isNotEmpty) {
        return directResult;
      }
    }

    throw dartError ?? const HttpException('Network request failed');
  }

  static Future<String?> _fetchWithWindowsCurl(
    String url, {
    required Map<String, String> headers,
    required int timeoutSeconds,
    String? proxy,
    bool bypassProxy = false,
  }) async {
    try {
      final args = <String>[
        '-sSL',
        '--fail',
        '--compressed',
        '--ssl-no-revoke',
        '--max-time',
        '$timeoutSeconds',
      ];
      if (bypassProxy) {
        args.addAll(['--noproxy', '*']);
      } else if (proxy != null && proxy.isNotEmpty) {
        args.addAll(['--proxy', 'http://$proxy']);
      }
      headers.forEach((k, v) {
        args.addAll(['-H', '$k: $v']);
      });
      args.add(url);

      final result = await Process.run(
        'curl.exe',
        args,
        runInShell: false,
      ).timeout(Duration(seconds: timeoutSeconds + 5));

      if (result.exitCode == 0) {
        return (result.stdout ?? '').toString();
      }
    } catch (_) {
      // Ignore fallback error and let caller handle next fallback.
    }
    return null;
  }
}

class _WindowsProxyHttpOverrides extends HttpOverrides {
  _WindowsProxyHttpOverrides(this.proxyHostPort);

  final String? proxyHostPort;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    if (proxyHostPort != null && proxyHostPort!.isNotEmpty) {
      client.findProxy = (uri) => 'PROXY $proxyHostPort; DIRECT';
    }
    return client;
  }
}
