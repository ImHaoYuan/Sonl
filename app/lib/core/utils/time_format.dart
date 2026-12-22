/// 会话列表时间格式：今天显示 HH:mm，昨天显示「昨天」，更早显示日期。
String formatMessageTime(int timestampMs) {
  if (timestampMs <= 0) {
    return '';
  }
  final DateTime time = DateTime.fromMillisecondsSinceEpoch(timestampMs);
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime messageDay = DateTime(time.year, time.month, time.day);
  final int dayDiff = today.difference(messageDay).inDays;

  if (dayDiff == 0) {
    return '${_two(time.hour)}:${_two(time.minute)}';
  }
  if (dayDiff == 1) {
    return '昨天';
  }
  if (time.year == now.year) {
    return '${time.month}/${time.day}';
  }
  return '${time.year}/${time.month}/${time.day}';
}

String _two(int value) => value.toString().padLeft(2, '0');
