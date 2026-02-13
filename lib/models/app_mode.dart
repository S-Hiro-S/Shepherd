enum AppMode {
  standaloneLocal,
  googleDriveSync,
}

extension AppModeExtension on AppMode {
  String get label {
    switch (this) {
      case AppMode.standaloneLocal:
        return 'スタンドアロン・ローカル';
      case AppMode.googleDriveSync:
        return 'Google Drive同期';
    }
  }

  String get description {
    switch (this) {
      case AppMode.standaloneLocal:
        return 'データはデバイス内にのみ保存されます。完全にオフラインで動作し、アカウントは不要です。';
      case AppMode.googleDriveSync:
        return 'Google Driveを使用して、複数のデバイス間でデータを同期します。Googleアカウントが必要です。';
    }
  }
  
  /// このモードが同期機能を持つかどうか
  bool get hasSyncCapability {
    return this == AppMode.googleDriveSync;
  }
}
