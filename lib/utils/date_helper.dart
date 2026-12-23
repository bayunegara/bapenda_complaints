import '../constants/app_strings.dart';

/// Mengubah [isoDate] (ISO-8601) menjadi waktu relatif, mis. `2 hari lalu`.
///
/// Mengembalikan `-` jika kosong atau tidak valid. Waktu di masa depan (jam
/// perangkat terlambat) dianggap `Baru saja`. [now] hanya untuk test.
String formatRelativeTime(String isoDate, {DateTime? now}) {
  final parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return AppStrings.noDate;

  final age = (now ?? DateTime.now()).difference(parsed);
  if (age.inHours < 1) return AppStrings.justNow;
  if (age.inHours < 24) return AppStrings.hoursAgo(age.inHours);
  return AppStrings.daysAgo(age.inDays);
}
