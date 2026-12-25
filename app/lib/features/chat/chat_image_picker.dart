import 'dart:io';

import 'package:image_picker/image_picker.dart';

typedef ChatImagePicker = Future<File?> Function();

/// 从系统相册选择一张图片（限制压缩尺寸，类型与 5MB 上限在上传前再校验）。
Future<File?> pickChatImageFromGallery() async {
  final picker = ImagePicker();
  final picked = await picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 2048,
    maxHeight: 2048,
    imageQuality: 88,
  );
  if (picked == null) return null;
  return File(picked.path);
}
