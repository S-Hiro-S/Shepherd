enum AppMode {
  standaloneLocal,
  cloudSync,
}

extension AppModeExtension on AppMode {
  String get label {
    switch (this) {
      case AppMode.standaloneLocal:
        return 'スタンドアロン・ローカル';
      case AppMode.cloudSync:
        return 'クラウド同期';
    }
  }

  String get description {
    switch (this) {
      case AppMode.standaloneLocal:
        return 'データはデバイス内にのみ保存されます。完全にオフラインで動作し、アカウントは不要です。';
      case AppMode.cloudSync:
        return 'SupabaseとPowerSyncを使用して、複数のデバイス間でデータを同期します。バックアップと共有が可能です。';
    }
  }
}
