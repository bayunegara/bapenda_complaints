/// Seluruh teks yang ditampilkan ke pengguna.
///
/// Nilai internal data (`open`, `high`, dll.) sengaja tidak ditaruh di sini.
abstract final class AppStrings {
  // Judul halaman
  static const String appTitle = 'Pengaduan Bapenda Badung';
  static const String createComplaint = 'Buat Pengaduan';
  static const String editComplaint = 'Edit Pengaduan';

  // Pencarian dan filter
  static const String searchHint = 'Cari tiket, judul, kategori, lokasi';
  static const String clearSearch = 'Hapus pencarian';
  static const String filterAll = 'Semua';
  static const String resetFilter = 'Reset Filter';

  // Tombol
  static const String retry = 'Coba Lagi';
  static const String edit = 'Edit';
  static const String delete = 'Hapus';
  static const String cancel = 'Batal';
  static const String submitComplaint = 'Kirim Pengaduan';
  static const String saveChanges = 'Simpan Perubahan';

  // Dashboard
  static const String totalTickets = 'Total Tiket';

  // Label status
  static const String statusOpen = 'Baru';
  static const String statusInProgress = 'Diproses';
  static const String statusResolved = 'Selesai';
  static const String statusRejected = 'Ditolak';

  // Label prioritas
  static const String priorityLow = 'Rendah';
  static const String priorityMedium = 'Sedang';
  static const String priorityHigh = 'Tinggi';
  static const String urgent = 'Mendesak';

  // Pesan error dan empty state
  static const String loadErrorTitle = 'Gagal memuat data';
  static const String emptyTitle = 'Pengaduan tidak ditemukan';
  static const String emptyMessage = 'Coba ubah kata kunci atau filter status.';

  // Label field pada detail dan form
  static const String title = 'Judul';
  static const String description = 'Deskripsi';
  static const String category = 'Kategori';
  static const String priority = 'Prioritas';
  static const String status = 'Status';
  static const String rating = 'Rating';
  static const String createdAt = 'Dibuat';
  static const String updatedAt = 'Diperbarui';
  static const String reporter = 'Pelapor';
  static const String name = 'Nama';
  static const String phone = 'Telepon';
  static const String location = 'Lokasi';
  static const String reporterName = 'Nama pelapor';
  static const String district = 'Lokasi kecamatan';

  // Pengganti nilai kosong
  static const String noDescription = 'Tidak ada deskripsi.';
  static const String noRating = 'Belum ada';
  static const String noDate = '-';
  static const String noPhone = '-';

  // Privasi nomor telepon
  static const String showPhoneTooltip = 'Tampilkan nomor';
  static const String hidePhoneTooltip = 'Sembunyikan nomor';

  static String ratingValue(double rating) =>
      '${rating.toStringAsFixed(1)} / 5';

  // Dialog hapus
  static const String deleteDialogTitle = 'Hapus pengaduan?';
  static const String confirmDelete = 'Ya, Hapus';

  static String deleteDialogMessage(String ticketCode) =>
      'Pengaduan $ticketCode akan dihapus dari daftar.';

  // SnackBar hasil create/edit/hapus
  static String complaintCreated(String ticketCode) =>
      '$ticketCode berhasil dibuat';
  static String complaintUpdated(String ticketCode) =>
      '$ticketCode berhasil diperbarui';
  static String complaintDeleted(String ticketCode) =>
      '$ticketCode berhasil dihapus';

  /// Melengkapi [message] dengan keterangan jika data tidak lolos filter.
  static String actionResult(String message, {required bool isHidden}) =>
      isHidden
      ? '$message, tetapi tersembunyi oleh filter aktif.'
      : '$message.';

  // Validasi form
  static String fieldRequired(String label) => '$label wajib diisi';
  static String choiceRequired(String label) => '$label wajib dipilih';

  // Waktu relatif
  static const String justNow = 'Baru saja';

  static String hoursAgo(int hours) => '$hours jam lalu';
  static String daysAgo(int days) => '$days hari lalu';
}
