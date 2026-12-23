import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../models/complaint_options.dart';
import 'status_badge.dart';

/// Deretan chip horizontal untuk memilih filter status.
class StatusFilterChips extends StatelessWidget {
  const StatusFilterChips({
    super.key,
    required this.selectedStatus,
    required this.onSelected,
  });

  /// Nilai filter yang berarti "tampilkan semua status".
  static const String all = 'all';

  static const List<String> statuses = [all, ...complaintStatuses];

  final String selectedStatus;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          for (final status in statuses)
            ChoiceChip(
              label: Text(
                status == all
                    ? AppStrings.filterAll
                    : complaintStatusLabel(status),
              ),
              selected: status == selectedStatus,
              onSelected: (_) => onSelected(status),
            ),
        ],
      ),
    );
  }
}
