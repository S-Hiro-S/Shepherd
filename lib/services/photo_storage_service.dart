import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:file_picker/file_picker.dart';

class PhotoStorageService {
  static const String _photoFolder = 'member_photos';

  /// アプリの写真保存ディレクトリを取得
  static Future<Directory> _getPhotoDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final photoDir = Directory(p.join(docsDir.path, _photoFolder));
    if (!await photoDir.exists()) {
      await photoDir.create(recursive: true);
    }
    return photoDir;
  }

  /// ファイル選択ダイアログを開き、画像を選択
  static Future<File?> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.single.path != null) {
      return File(result.files.single.path!);
    }
    return null;
  }

  /// 画像をアプリのドキュメントフォルダにコピーして保存
  /// 返り値: 保存先のパス（データベース保存用）
  static Future<String?> savePhoto(File sourceFile, int memberId) async {
    try {
      final photoDir = await _getPhotoDirectory();
      final extension = p.extension(sourceFile.path);
      final fileName = 'member_${memberId}_${DateTime.now().millisecondsSinceEpoch}$extension';
      final destPath = p.join(photoDir.path, fileName);
      
      // 既存の写真があれば削除
      await deletePhotosForMember(memberId);
      
      // ファイルをコピー
      await sourceFile.copy(destPath);
      
      return destPath;
    } catch (e) {
      return null;
    }
  }

  /// メンバーの既存写真を削除
  static Future<void> deletePhotosForMember(int memberId) async {
    try {
      final photoDir = await _getPhotoDirectory();
      final files = photoDir.listSync();
      for (final file in files) {
        if (file is File && p.basename(file.path).startsWith('member_${memberId}_')) {
          await file.delete();
        }
      }
    } catch (_) {
      // 削除失敗は無視
    }
  }

  /// パスがローカルファイルかどうかを判定
  static bool isLocalPath(String? path) {
    if (path == null || path.isEmpty) return false;
    return !path.startsWith('http://') && !path.startsWith('https://') && !path.startsWith('#');
  }

  /// パスがカラーコードかどうかを判定
  static bool isColorCode(String? path) {
    if (path == null || path.isEmpty) return false;
    return path.startsWith('#') && path.length >= 7;
  }

  /// パスがプリセットアバターかどうかを判定
  static bool isPresetAvatar(String? path) {
    if (path == null || path.isEmpty) return false;
    return path.startsWith('asset:');
  }
}
