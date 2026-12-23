/// Pilihan nilai tetap untuk pengaduan, dipakai oleh form dan filter.
library;

const List<String> complaintCategories = [
  'PBB-P2',
  'BPHTB',
  'Pajak Hotel & Restoran',
  'Sistem E-Pajak',
  'Pelayanan Loket',
];

const List<String> complaintPriorities = ['low', 'medium', 'high'];

const List<String> complaintStatuses = [
  'open',
  'in_progress',
  'resolved',
  'rejected',
];

/// Label tampilan untuk nilai prioritas dari data.
String complaintPriorityLabel(String priority) => switch (priority) {
  'low' => 'Rendah',
  'medium' => 'Sedang',
  'high' => 'Tinggi',
  _ => priority,
};

/// Tiket mendesak: prioritas tinggi yang belum ditangani.
bool isUrgentComplaint(String status, String priority) =>
    status == 'open' && priority == 'high';
