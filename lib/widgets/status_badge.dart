import 'package:material_ui/material_ui.dart';

/// Label tampilan untuk nilai status dari data.
String complaintStatusLabel(String status) => switch (status) {
  'open' => 'Baru',
  'in_progress' => 'Diproses',
  'resolved' => 'Selesai',
  'rejected' => 'Ditolak',
  _ => status,
};

/// Label berwarna yang menunjukkan status pengaduan.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final MaterialColor color = switch (status) {
      'open' => Colors.blue,
      'in_progress' => Colors.orange,
      'resolved' => Colors.green,
      'rejected' => Colors.red,
      _ => Colors.grey,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        complaintStatusLabel(status),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color.shade900, fontWeight: FontWeight.w600),
      ),
    );
  }
}
