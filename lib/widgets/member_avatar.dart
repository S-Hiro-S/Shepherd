import 'dart:io';
import 'package:flutter/material.dart';
import '../services/photo_storage_service.dart';
import '../models/preset_avatar.dart';
import '../theme/app_colors.dart';

class MemberAvatar extends StatelessWidget {
  final String? photoUrl;
  final String name;
  final double radius;
  final File? selectedFile; // 編集中の未保存ファイル用

  const MemberAvatar({
    super.key,
    required this.photoUrl,
    required this.name,
    this.radius = 32,
    this.selectedFile,
  });

  @override
  Widget build(BuildContext context) {
    // 1. 選択された未保存ファイルがあれば最優先
    if (selectedFile != null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(selectedFile!),
      );
    }

    if (photoUrl == null || photoUrl!.isEmpty) {
      return _buildDefaultAvatar();
    }

    // 2. ローカルパスの場合
    if (PhotoStorageService.isLocalPath(photoUrl)) {
      final file = File(photoUrl!);
      if (file.existsSync()) {
        return CircleAvatar(
          radius: radius,
          backgroundImage: FileImage(file),
        );
      }
    }

    // 3. プリセットアバターの場合
    if (PhotoStorageService.isPresetAvatar(photoUrl)) {
      final preset = PresetAvatar.fromDbValue(photoUrl);
      if (preset != null) {
        return CircleAvatar(
          radius: radius,
          backgroundImage: AssetImage(preset.assetPath),
        );
      }
    }

    // 4. カラーコードの場合
    if (PhotoStorageService.isColorCode(photoUrl)) {
      final colorValue = int.tryParse(photoUrl!.substring(1), radix: 16);
      if (colorValue != null) {
        return CircleAvatar(
          radius: radius,
          backgroundColor: Color(0xFF000000 | colorValue),
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: TextStyle(
              color: Colors.white,
              fontSize: radius * 0.75,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }

    // 5. ネットワークURLの場合
    if (photoUrl!.startsWith('http')) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(photoUrl!),
        onBackgroundImageError: (_, __) {
          // エラー時はフォールバックが表示される
        },
        backgroundColor: AppColors.outline,
      );
    }

    // 6. デフォルト（フォールバック）
    return _buildDefaultAvatar();
  }

  Widget _buildDefaultAvatar() {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.75,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
