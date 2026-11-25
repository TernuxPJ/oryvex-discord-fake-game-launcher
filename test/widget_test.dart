import 'package:flutter_test/flutter_test.dart';
import 'package:oryvex_discord_fake_game_launcher/config/app_config.dart';

void main() {
  test('AppConfig exposes expected branding and GitHub repo', () {
    expect(AppConfig.brandName, 'Oryvex');
    expect(AppConfig.githubOwner, 'TernuxPJ');
    expect(AppConfig.githubRepo, 'oryvex-discord-fake-game-launcher');
  });
}
