import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import 'color_badge.dart';

/// Label tampilan untuk nilai status dari data.
String complaintStatusLabel(String status) => switch (status) {
  'open' => AppStrings.statusOpen,
  'in_progress' => AppStrings.statusInProgress,
  'resolved' => AppStrings.statusResolved,
  'rejected' => AppStrings.statusRejected,
  _ => status,
};

/// Warna aksen untuk nilai status dari data.
MaterialColor complaintStatusColor(String status) => switch (status) {
  'open' => Colors.blue,
  'in_progress' => Colors.orange,
  'resolved' => Colors.green,
  'rejected' => Colors.red,
  _ => Colors.grey,
};

/// Label berwarna yang menunjukkan status pengaduan.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return ColorBadge(
      label: complaintStatusLabel(status),
      color: complaintStatusColor(status),
    );
  }
}
