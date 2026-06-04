import 'package:flutter_test/flutter_test.dart';
import 'package:shepherd/services/update_service.dart';

void main() {
  late UpdateService updateService;

  setUp(() {
    updateService = UpdateService();
  });

  group('UpdateService Tests', () {
    test('hasUpdate should compare version strings correctly', () {
      // メジャーアップデート
      expect(updateService.hasUpdate('0.2.4', '1.0.0'), isTrue);
      // マイナーアップデート
      expect(updateService.hasUpdate('0.2.4', '0.3.0'), isTrue);
      // パッチアップデート
      expect(updateService.hasUpdate('0.2.4', '0.2.5'), isTrue);

      // 同一バージョン
      expect(updateService.hasUpdate('0.2.4', '0.2.4'), isFalse);
      // 古いバージョン
      expect(updateService.hasUpdate('0.2.4', '0.2.3'), isFalse);
      expect(updateService.hasUpdate('0.2.4', '0.1.9'), isFalse);

      // 不正な文字が含まれる場合は安全にfalseを返す
      expect(updateService.hasUpdate('0.2.4', 'invalid_version'), isFalse);
    });

    test('convertToDirectLink should parse Google Drive share links correctly', () {
      // パターン1: 通常共有リンク
      const shareUrl1 = 'https://drive.google.com/file/d/1AbCdEfGhIjKlMnOpQrStUvWxYz/view?usp=sharing';
      expect(
        updateService.convertToDirectLink(shareUrl1),
        'https://drive.google.com/uc?export=download&id=1AbCdEfGhIjKlMnOpQrStUvWxYz',
      );

      // パターン2: クエリパラメータ形式の共有リンク
      const shareUrl2 = 'https://drive.google.com/open?id=12345XYZabcde&authuser=0';
      expect(
        updateService.convertToDirectLink(shareUrl2),
        'https://drive.google.com/uc?export=download&id=12345XYZabcde',
      );

      // パターン3: usp=drive_fs パラメータ形式の共有リンク (Windows用)
      const shareUrl3 = 'https://drive.google.com/open?id=12ejxXGbc70kfvy3cUD4gBJkh0hianv8K&usp=drive_fs';
      expect(
        updateService.convertToDirectLink(shareUrl3),
        'https://drive.google.com/uc?export=download&id=12ejxXGbc70kfvy3cUD4gBJkh0hianv8K',
      );

      // パターン4: usp=drive_fs パラメータ形式の共有リンク (Android用)
      const shareUrl4 = 'https://drive.google.com/open?id=1FGYTj5HoKW7QxRtLm2Euk-JP5WmrtcVi&usp=drive_fs';
      expect(
        updateService.convertToDirectLink(shareUrl4),
        'https://drive.google.com/uc?export=download&id=1FGYTj5HoKW7QxRtLm2Euk-JP5WmrtcVi',
      );

      // その他のURLは変換せずそのまま返す
      const normalUrl = 'https://example.com/setup.exe';
      expect(updateService.convertToDirectLink(normalUrl), normalUrl);
    });

    test('sanitizeGistRawUrl should remove commit hash from Gist Raw URL', () {
      // コミットハッシュ付き Raw URL
      const rawUrlWithHash = 'https://gist.githubusercontent.com/S-Hiro-S/a9a0d86e9a7cef21b939e4b577a57ea4/raw/5e9c9c83b68310a375cca141e3e05add450c95f7/sh_version.json';
      expect(
        updateService.sanitizeGistRawUrl(rawUrlWithHash),
        'https://gist.githubusercontent.com/S-Hiro-S/a9a0d86e9a7cef21b939e4b577a57ea4/raw/sh_version.json',
      );

      // ハッシュなし Raw URL (すでにクレンジング済みのもの)
      const rawUrlWithoutHash = 'https://gist.githubusercontent.com/S-Hiro-S/a9a0d86e9a7cef21b939e4b577a57ea4/raw/sh_version.json';
      expect(
        updateService.sanitizeGistRawUrl(rawUrlWithoutHash),
        'https://gist.githubusercontent.com/S-Hiro-S/a9a0d86e9a7cef21b939e4b577a57ea4/raw/sh_version.json',
      );

      // 通常のGist URL
      const normalGistUrl = 'https://gist.github.com/S-Hiro-S/a9a0d86e9a7cef21b939e4b577a57ea4';
      expect(
        updateService.sanitizeGistRawUrl(normalGistUrl),
        'https://gist.github.com/S-Hiro-S/a9a0d86e9a7cef21b939e4b577a57ea4',
      );
    });

    test('convertToPreviewLink should convert Google Drive URLs back to preview view URL', () {
      // 直ダウンロードリンクをプレビューリンクに
      const directUrl = 'https://drive.google.com/uc?export=download&id=1AbCdEfGhIjKlMnOpQrStUvWxYz';
      expect(
        updateService.convertToPreviewLink(directUrl),
        'https://drive.google.com/file/d/1AbCdEfGhIjKlMnOpQrStUvWxYz/view?usp=sharing',
      );

      // 通常共有リンクはそのまま
      const shareUrl = 'https://drive.google.com/file/d/1AbCdEfGhIjKlMnOpQrStUvWxYz/view?usp=sharing';
      expect(
        updateService.convertToPreviewLink(shareUrl),
        shareUrl,
      );

      // その他のURLはそのまま
      const normalUrl = 'https://example.com/setup.exe';
      expect(updateService.convertToPreviewLink(normalUrl), normalUrl);
    });
  });
}
