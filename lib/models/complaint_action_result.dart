import 'complaint.dart';

enum ComplaintActionType { created, updated, deleted }

/// Hasil aksi yang dikirim balik lewat `Navigator.pop`.
///
/// Jika pengguna kembali tanpa melakukan apa pun, hasilnya `null`.
class ComplaintActionResult {
  const ComplaintActionResult.created(this.complaint)
    : type = ComplaintActionType.created;

  const ComplaintActionResult.updated(this.complaint)
    : type = ComplaintActionType.updated;

  const ComplaintActionResult.deleted(this.complaint)
    : type = ComplaintActionType.deleted;

  final ComplaintActionType type;

  /// Data terbaru; untuk `deleted`, data yang dihapus.
  final Complaint complaint;
}
