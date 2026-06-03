class AppConfig {
  static const String currentVersion = '0.2.4';
  static const int buildNumber = 1; // pubspec.yamlに対応するビルド番号

  // 更新プログラム確認用 Gist の version.json の Raw URL
  // (リリース時は本番の Gist の Raw URL に書き換えてください)
  static const String updateCheckUrl = 'https://gist.githubusercontent.com/sasak/dummy/raw/version.json';
}
