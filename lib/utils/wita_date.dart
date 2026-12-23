/// Tanggal dalam WITA (UTC+8), mengikuti format data: 2026-12-22T08:15:00+08:00.
library;

const Duration _witaOffset = Duration(hours: 8);

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Mengubah [date] menjadi string ISO-8601 dengan offset +08:00.
String toWitaIso(DateTime date) {
  final wita = date.toUtc().add(_witaOffset);
  return '${wita.toIso8601String().substring(0, 19)}+08:00';
}

/// Contoh: `22 Des 2026, 08:15 WITA`. Mengembalikan `-` jika tidak valid.
String formatWita(String isoDate) {
  final parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return '-';

  final wita = parsed.toUtc().add(_witaOffset);
  final hour = wita.hour.toString().padLeft(2, '0');
  final minute = wita.minute.toString().padLeft(2, '0');
  return '${wita.day} ${_months[wita.month - 1]} ${wita.year}, '
      '$hour:$minute WITA';
}
