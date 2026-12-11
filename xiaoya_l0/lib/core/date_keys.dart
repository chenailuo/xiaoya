String todayKey([DateTime? now]) {
  final n = now ?? DateTime.now();
  return '${n.year.toString().padLeft(4, '0')}-'
      '${n.month.toString().padLeft(2, '0')}-'
      '${n.day.toString().padLeft(2, '0')}';
}

String shiftDayKey(String ymd, int delta) {
  final parts = ymd.split('-').map(int.parse).toList();
  final d =
      DateTime(parts[0], parts[1], parts[2]).add(Duration(days: delta));
  return todayKey(d);
}
