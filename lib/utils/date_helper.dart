/// Mengubah [isoDate] (ISO-8601) menjadi waktu relatif, mis. `2 hari lalu`.
///
/// Mengembalikan `-` jika kosong atau tidak valid. Waktu di masa depan (jam
/// perangkat terlambat) dianggap `Baru saja`. [now] hanya untuk test.
String formatRelativeTime(String isoDate, {DateTime? now}) {
  final parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return '-';

  final age = (now ?? DateTime.now()).difference(parsed);
  if (age.inHours < 1) return 'Baru saja';
  if (age.inHours < 24) return '${age.inHours} jam lalu';
  return '${age.inDays} hari lalu';
}
