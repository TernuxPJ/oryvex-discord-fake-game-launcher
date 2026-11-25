import 'package:flutter_test/flutter_test.dart';
import 'package:oryvex_discord_fake_game_launcher/config/app_config.dart';
import 'package:oryvex_discord_fake_game_launcher/services/net_client.dart';

void main() {
  test('AppConfig exposes expected branding and GitHub repo', () {
    expect(AppConfig.brandName, 'Oryvex');
    expect(AppConfig.githubOwner, 'TernuxPJ');
    expect(AppConfig.githubRepo, 'oryvex-discord-fake-game-launcher');
  });

  test('NetClient parses Windows ProxyServer registry formats', () {
    expect(NetClient.parseProxyServerValue('127.0.0.1:10809'), '127.0.0.1:10809');
    expect(
      NetClient.parseProxyServerValue('http=127.0.0.1:10808;https=127.0.0.1:10809'),
      '127.0.0.1:10809',
    );
    expect(NetClient.parseProxyServerValue('http://127.0.0.1:2080'), '127.0.0.1:2080');
    expect(NetClient.parseProxyServerValue(''), isNull);
  });
}
