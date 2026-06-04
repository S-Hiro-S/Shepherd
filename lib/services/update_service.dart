import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../config/app_config.dart';
import 'package:archive/archive.dart';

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

  /// Google Drive 直ダウンロードURLからWebプレビューURLへの変換
  String convertToPreviewLink(String url) {
    if (url.contains('drive.google.com') || url.contains('docs.google.com')) {
      // uc?export=download&id=FILE_ID などを file/d/FILE_ID/view に変換
      final regExpId = RegExp(r'[?&]id=([^&]+)');
      final matchId = regExpId.firstMatch(url);
      if (matchId != null && matchId.groupCount >= 1) {
        return 'https://drive.google.com/file/d/${matchId.group(1)}/view?usp=sharing';
      }
      
      // すでに /file/d/ のパスが含まれている場合はそのまま返す
      if (url.contains('/file/d/')) {
        return url;
      }
    }
    return url;
  }

  /// GistのRaw URLからコミットハッシュ部分を除去して最新を指すようにクレンジングする
  String sanitizeGistRawUrl(String url) {
    if (url.contains('gist.githubusercontent.com')) {
      final regExp = RegExp(r'/raw/[a-f0-9]{40}/');
      if (regExp.hasMatch(url)) {
        return url.replaceFirst(regExp, '/raw/');
      }
    }
    return url;
  }

  /// 最新バージョンのチェック
  Future<UpdateCheckResult> checkUpdate(String url, {String? currentVersion}) async {
    try {
      final sanitizedUrl = sanitizeGistRawUrl(url);
      if (sanitizedUrl.trim().isEmpty) {
        return UpdateCheckResult(isSuccess: false, errorMessage: '更新プログラム確認用URLが設定されていません。');
      }
      final response = await http.get(Uri.parse(sanitizedUrl)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        dynamic data;
        try {
          data = jsonDecode(response.body);
        } catch (e) {
          String additionalHint = '';
          if (url.contains('gist.github.com') && !url.contains('gist.githubusercontent.com')) {
            additionalHint = '\n\n【ヒント】設定されているURLはGistの通常のページURLの可能性があります。Gistページの「Raw」ボタンをクリックして表示される、「https://gist.githubusercontent.com/...」で始まるRaw URLを設定画面で指定してください。';
          }
          return UpdateCheckResult(
            isSuccess: false,
            errorMessage: '取得したデータの解析に失敗しました。URLが正しいJSONファイルを指しているか確認してください。$additionalHint\nエラー: $e',
          );
        }

        if (data is! Map<String, dynamic>) {
          return UpdateCheckResult(
            isSuccess: false,
            errorMessage: '取得したデータが不正な形式です（JSONオブジェクトではありません）。',
          );
        }

        final latestVersion = data['version'] as String?;
        String? downloadUrlStr;
        if (kIsWeb) {
          downloadUrlStr = (data['url'] ?? data['url_windows'] ?? data['url_android']) as String?;
        } else if (Platform.isWindows) {
          downloadUrlStr = (data['url_windows'] ?? data['url'] ?? data['url_android']) as String?;
        } else if (Platform.isAndroid) {
          downloadUrlStr = (data['url_android'] ?? data['url'] ?? data['url_windows']) as String?;
        } else {
          downloadUrlStr = (data['url'] ?? data['url_windows'] ?? data['url_android']) as String?;
        }
        final changelog = data['changelog'] as String? ?? '';

        if (latestVersion == null || downloadUrlStr == null) {
          return UpdateCheckResult(
            isSuccess: false,
            errorMessage: 'JSONデータに必要なフィールド（"version" または "url / url_windows / url_android"）が見つかりません。JSONの内容を確認してください。',
          );
        }

        final downloadUrl = convertToDirectLink(downloadUrlStr);

        final currentVer = currentVersion ?? AppConfig.currentVersion;
        if (hasUpdate(currentVer, latestVersion)) {
          return UpdateCheckResult(
            isSuccess: true,
            updateInfo: UpdateInfo(
              latestVersion: latestVersion,
              downloadUrl: downloadUrl,
              changelog: changelog,
            ),
          );
        } else {
          return UpdateCheckResult(isSuccess: true, updateInfo: null);
        }
      } else {
        String additionalHint = '';
        if (response.statusCode == 404 && url.contains('gist.github.com') && !url.contains('gist.githubusercontent.com')) {
          additionalHint = '\n\n【ヒント】設定されているURLはGistの通常のページURLの可能性があります。Gistページの「Raw」ボタンをクリックして表示される、「https://gist.githubusercontent.com/...」で始まるRaw URLを設定画面で指定してください。';
        }
        return UpdateCheckResult(
          isSuccess: false,
          errorMessage: 'サーバーからエラー応答が返されました (ステータスコード: ${response.statusCode})$additionalHint',
        );
      }
    } catch (e) {
      debugPrint('Update check failed: $e');
      String additionalHint = '';
      if (url.contains('gist.github.com') && !url.contains('gist.githubusercontent.com')) {
        additionalHint = '\n\n【ヒント】設定されているURLはGistの通常のページURLの可能性があります。Gistページの「Raw」ボタンをクリックして表示される、「https://gist.githubusercontent.com/...」で始まるRaw URLを設定画面で指定してください。';
      }
      return UpdateCheckResult(
        isSuccess: false,
        errorMessage: '更新サーバーに接続できませんでした。ネットワーク接続またはURL設定を確認してください。$additionalHint\nエラー: $e',
      );
    }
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
    var downloadUrl = info.downloadUrl;
    
    // 1回目のダウンロード試行（タイムアウト30秒を追加）
    var response = await http.Client()
        .send(http.Request('GET', Uri.parse(downloadUrl)))
        .timeout(const Duration(seconds: 30));
    final contentType = response.headers['content-type'] ?? '';
    
    if (contentType.contains('text/html')) {
      // HTMLだった場合は中身を解析してconfirmトークンを探す
      final bytes = await response.stream.toBytes();
      final htmlContent = utf8.decode(bytes, allowMalformed: true);
      
      // confirmトークンを抽出する正規表現（ハイフンも考慮）
      final confirmRegExp = RegExp(r'confirm=([a-zA-Z0-9_-]+)');
      final match = confirmRegExp.firstMatch(htmlContent);
      
      if (match != null && match.groupCount >= 1) {
        final token = match.group(1);
        // fileIdを抽出
        final idRegExp = RegExp(r'id=([a-zA-Z0-9_-]+)');
        final idMatch = idRegExp.firstMatch(downloadUrl);
        final fileId = idMatch != null && idMatch.groupCount >= 1 ? (idMatch.group(1) ?? '') : '';
        
        if (fileId.isNotEmpty) {
          downloadUrl = 'https://drive.google.com/uc?export=download&id=$fileId&confirm=$token';
          final request = http.Request('GET', Uri.parse(downloadUrl));
          final rawCookie = response.headers['set-cookie'];
          if (rawCookie != null) {
            // set-cookie ヘッダーからクッキーのキーと値のみを抽出して整形
            final cookies = rawCookie
                .split(',')
                .map((c) => c.split(';').first.trim())
                .where((c) => c.isNotEmpty)
                .join('; ');
            request.headers['cookie'] = cookies;
          }
          
          // 再ダウンロード実行（タイムアウト30秒を追加）
          response = await http.Client()
              .send(request)
              .timeout(const Duration(seconds: 30));
          
          // 再ダウンロードしたストリームから読み込む
          final total = response.contentLength ?? 0;
          var received = 0;
          
          final tempDir = await getTemporaryDirectory();
          final tempFile = File(p.join(tempDir.path, 'shepherd_setup.exe'));
          final sink = tempFile.openWrite();
          
          await response.stream.map((chunk) {
            received += chunk.length;
            if (total > 0) {
              onProgress(received / total);
            } else {
              onProgress(-1.0); // 進捗率が不明な場合は -1.0 を渡して indeterminate 表示にする
            }
            return chunk;
          }).pipe(sink);
          await sink.close();
        } else {
          // トークンはあるがIDが抽出できない場合は元のHTMLデータを書き込む（後でエラーになる）
          await _writeBytesToFile(bytes, onProgress);
        }
      } else {
        // トークンが見つからなかった場合（認証エラーやその他のHTML）
        await _writeBytesToFile(bytes, onProgress);
      }
    } else {
      // 最初から通常のバイナリデータが返ってきた場合
      final total = response.contentLength ?? 0;
      var received = 0;
      
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(p.join(tempDir.path, 'shepherd_setup.exe'));
      final sink = tempFile.openWrite();
      
      await response.stream.map((chunk) {
        received += chunk.length;
        if (total > 0) {
          onProgress(received / total);
        } else {
          onProgress(-1.0);
        }
        return chunk;
      }).pipe(sink);
      await sink.close();
    }

    // ダウンロードされたファイルの検証と実行 (Windowsの場合)
    if (Platform.isWindows) {
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(p.join(tempDir.path, 'shepherd_setup.exe'));
      
      final raf = await tempFile.open();
      List<int> headerBytes;
      try {
        headerBytes = await raf.read(2);
      } finally {
        await raf.close();
      }
      
      final isExe = headerBytes.length >= 2 && headerBytes[0] == 0x4D && headerBytes[1] == 0x5A;
      final isZip = headerBytes.length >= 2 && headerBytes[0] == 0x50 && headerBytes[1] == 0x4B;
      
      if (isZip) {
        // ZIPファイルの場合は展開して中の.exeを起動する
        final bytes = await tempFile.readAsBytes();
        final archive = ZipDecoder().decodeBytes(bytes);
        
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final extractDir = Directory(p.join(tempDir.path, 'shepherd_extracted_$timestamp'));
        await extractDir.create(recursive: true);
        
        String? exePath;
        for (final file in archive) {
          final filename = file.name;
          if (file.isFile) {
            final data = file.content as List<int>;
            final outFile = File(p.join(extractDir.path, filename));
            await outFile.parent.create(recursive: true);
            await outFile.writeAsBytes(data);
            
            // 拡張子が.exeのファイルのパスを保持する
            if (filename.toLowerCase().endsWith('.exe')) {
              exePath = outFile.path;
            }
          }
        }
        
        if (exePath == null) {
          throw const FormatException(
            'ダウンロードされたZIPアーカイブ内に有効な Windows 実行ファイル（.exe）が見つかりません。'
          );
        }
        
        // 展開されたインストーラーを実行
        await Process.start(
          exePath,
          [],
          runInShell: false,
          mode: ProcessStartMode.detached,
        );
        exit(0);
      } else if (isExe) {
        // 直接実行ファイルの場合はそのまま起動
        await Process.start(
          tempFile.path,
          [],
          runInShell: false,
          mode: ProcessStartMode.detached,
        );
        exit(0);
      } else {
        throw const FormatException(
          'ダウンロードされたファイルが有効な Windows 実行ファイル（またはZIPアーカイブ）ではありません。\n'
          'Google Drive 側で認証エラー画面などの HTML がダウンロードされた可能性があります。\n'
          'お手数ですが、ブラウザから直接ダウンロードして適用するか、配布ファイルのホスティング場所を変更してください。'
        );
      }
    }
  }

  Future<void> _writeBytesToFile(List<int> bytes, Function(double) onProgress) async {
    final tempDir = await getTemporaryDirectory();
    final tempFile = File(p.join(tempDir.path, 'shepherd_setup.exe'));
    await tempFile.writeAsBytes(bytes);
    onProgress(1.0);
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

class UpdateCheckResult {
  final UpdateInfo? updateInfo;
  final String? errorMessage;
  final bool isSuccess;

  UpdateCheckResult({
    this.updateInfo,
    this.errorMessage,
    required this.isSuccess,
  });
}

final updateCheckUrlProvider = Provider<String>((ref) {
  return AppConfig.updateCheckUrl;
});
