import 'dart:io';

import 'package:path/path.dart' as p;

/// 客户端图片预校验：与服务端一致（jpg/png/webp/gif，≤5MB）。
const int kMaxChatImageBytes = 5 * 1024 * 1024;
const Set<String> kAllowedChatImageExts = {'jpg', 'jpeg', 'png', 'webp', 'gif'};

/// 返回可读错误文案；合法时返回 null。
String? validateChatImageFile(File file) {
  final ext = p.extension(file.path).replaceFirst('.', '').toLowerCase();
  if (!kAllowedChatImageExts.contains(ext)) {
    return '仅支持 jpg、png、webp、gif 图片';
  }
  if (!file.existsSync()) {
    return '图片文件不存在';
  }
  final size = file.lengthSync();
  if (size <= 0) {
    return '图片内容为空';
  }
  if (size > kMaxChatImageBytes) {
    return '图片大小不能超过 5MB';
  }
  return null;
}
