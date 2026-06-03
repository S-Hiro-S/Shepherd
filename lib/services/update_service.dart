import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../config/app_config.dart';

class UpdateService {
  /// Google Drive 共有URLから直リンクへの変換
  String convertToDirectLink(String url) {
    if (url.contains('drive.google.com') || url.contains('docs.google.com')) {
      // パターン1: /file/d/FILE_ID/view...
      final regExp1 = RegExp(r'/file/d/([^/]+)');
      final match1 = regExp1.firstMatch(url);
      if (match1 != null && match1.groupCount >= 1) {
        return 'https://drive.google.com/uc?export=download&id=${match1.group(1)}';
      }

      // パターン2: ?id=FILE_ID
      final regExp2 = RegExp(r'[?&]id=([^&]+)');
      final match2 = regExp2.firstMatch(url);
      if (match2 != null && match2.groupCount >= 1) {
        return 'https://drive.google.com/uc?export=download&id=${match2.group(1)}';
      }
    }
    return url;
  }

  /// 最新バージョンのチェック
  Future<UpdateInfo?> checkUpdate() async {
    try {
      final response = await http.get(Uri.parse(AppConfig.updateCheckUrl)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final latestVersion = data['version'] as String;
        final downloadUrl = convertToDirectLink(data['url'] as String);
        final changelog = data['changelog'] as String? ?? '';

        if (hasUpdate(AppConfig.currentVersion, latestVersion)) {
          return UpdateInfo(
            latestVersion: latestVersion,
            downloadUrl: downloadUrl,
            changelog: changelog,
          );
        }
      }
    } catch (e) {
      debugPrint('Update check failed: $e');
    }
    return null;
  }

  /// セマンティックバージョニングによるバージョン比較 (latest > current であれば true)
  bool hasUpdate(String current, String latest) {
    try {
      final currentParts = current.split('.').map(int.parse).toList();
      final latestParts = latest.split('.').map(int.parse).toList();
      
      // パーツ数が3つ（major.minor.patch）未満の場合は補完
      while (currentParts.length < 3) {
        currentParts.add(0);
      }
      while (latestParts.length < 3) {
        latestParts.add(0);
      }

      for (var i = 0; i < 3; i++) {
        if (latestParts[i] > currentParts[i]) return true;
        if (latestParts[i] < currentParts[i]) return false;
      }
    } catch (e) {
      debugPrint('Version parse error: $e');
    }
    return false;
  }

  /// アップデートファイルのダウンロードと実行
  Future<void> executeUpdate(UpdateInfo info, Function(double) onProgress) async {
    final response = await http.Client().send(http.Request('GET', Uri.parse(info.downloadUrl)));
    final total = response.contentLength ?? 0;
    var received = 0;

    final tempDir = await getTemporaryDirectory();
    final tempFile = File(p.join(tempDir.path, 'shepherd_setup.exe'));
    final sink = tempFile.openWrite();

    await response.stream.map((chunk) {
      received += chunk.length;
      if (total > 0) {
        onProgress(received / total);
      }
      return chunk;
    }).pipe(sink);

    await sink.close();

    // Windowsでインストーラーをバックグラウンド実行してアプリを即座に終了
    if (Platform.isWindows) {
      await Process.start(
        tempFile.path,
        [],
        runInShell: true,
        mode: ProcessStartMode.detached,
      );
      exit(0);
    }
  }
}

class UpdateInfo {
  final String latestVersion;
  final String downloadUrl;
  final String changelog;

  UpdateInfo({
    required this.latestVersion,
    required this.downloadUrl,
    required this.changelog,
  });
}

final updateServiceProvider = Provider<UpdateService>((ref) {
  return UpdateService();
});
