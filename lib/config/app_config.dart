class AppConfig {
  static const String currentVersion = '0.2.8';
  static const int buildNumber = 1; // pubspec.yamlに対応するビルド番号

  // 更新プログラム確認用 Gist の version.json の Raw URL プレースホルダー
  // Gistが作成されたら、Raw URLを設定画面またはこの定数に指定してください
  static const String updateCheckUrl = 'https://gist.githubusercontent.com/S-Hiro-S/YOUR_GIST_ID/raw/version.json';
}
