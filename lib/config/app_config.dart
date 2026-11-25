class AppConfig {
  const AppConfig._();

  static const String brandName = 'Oryvex';
  static const String appName = 'Oryvex Discord Fake Game Launcher';
  static const String shortName = 'Oryvex Launcher';
  static const String supportEmail = 'oryvex_official@proton.me';

  /// Build-time version injected by GitHub Actions via --dart-define=APP_VERSION=x.y.z
  static const String appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );

  /// GitHub repository used for auto-update checks
  static const String githubOwner = 'oryvexofficial';
  static const String githubRepo = 'oryvex-discord-fake-game-launcher';

  static const String discordDetectableUrl =
      'https://discord.com/api/applications/detectable';

  static String get githubLatestReleaseApi =>
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  static String get githubReleasesPage =>
      'https://github.com/$githubOwner/$githubRepo/releases';
}
