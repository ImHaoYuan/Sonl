/// 服务端 `POST /api/files` 返回的文件元数据（docs/protocol.md §2.6）。
class UploadedFile {
  const UploadedFile({
    required this.fileId,
    required this.url,
    required this.name,
    required this.size,
    required this.mime,
    required this.createdAt,
  });

  final String fileId;
  final String url;
  final String name;
  final int size;
  final String mime;
  final int createdAt;

  factory UploadedFile.fromJson(Map<String, dynamic> json) {
    return UploadedFile(
      fileId: json['fileId'] as String? ?? '',
      url: json['url'] as String? ?? '',
      name: json['name'] as String? ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
      mime: json['mime'] as String? ?? '',
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}
