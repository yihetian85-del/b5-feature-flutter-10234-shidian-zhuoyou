library;

String _pad(int value) => value.toString().padLeft(2, '0');

String formatDate(DateTime value) {
  final utc = value.toUtc();
  return '${utc.year}-${_pad(utc.month)}-${_pad(utc.day)}';
}
