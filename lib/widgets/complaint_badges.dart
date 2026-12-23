import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../models/complaint.dart';
import '../models/complaint_options.dart';
import 'color_badge.dart';
import 'status_badge.dart';

/// Badge status, prioritas, dan "Mendesak" (jika perlu) untuk satu pengaduan.
class ComplaintBadges extends StatelessWidget {
  const ComplaintBadges({super.key, required this.complaint});

  final Complaint complaint;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        StatusBadge(status: complaint.status),
        PriorityBadge(priority: complaint.priority),
        if (isUrgentComplaint(complaint.status, complaint.priority))
          const ColorBadge(
            label: AppStrings.urgent,
            color: Colors.red,
            icon: Icons.priority_high,
            filled: true,
          ),
      ],
    );
  }
}

/// Label berwarna yang menunjukkan prioritas pengaduan.
class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final String priority;

  @override
  Widget build(BuildContext context) {
    return ColorBadge(
      label: complaintPriorityLabel(priority),
      // Ikon membedakannya dari badge status yang warnanya bisa sama.
      icon: Icons.flag,
      color: switch (priority) {
        'high' => Colors.red,
        'medium' => Colors.orange,
        _ => Colors.grey,
      },
    );
  }
}
