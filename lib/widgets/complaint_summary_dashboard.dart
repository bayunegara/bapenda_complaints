import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../models/complaint.dart';
import 'status_badge.dart';
import 'status_filter_chips.dart';

/// Ringkasan jumlah tiket. Menekan kartu memilih filter status terkait.
class ComplaintSummaryDashboard extends StatelessWidget {
  const ComplaintSummaryDashboard({
    super.key,
    required this.complaints,
    required this.selectedStatus,
    required this.onSelected,
  });

  /// Seluruh pengaduan, bukan hasil filter.
  final List<Complaint> complaints;
  final String selectedStatus;
  final ValueChanged<String> onSelected;

  static const List<(String, String)> _items = [
    (StatusFilterChips.all, AppStrings.totalTickets),
    ('open', AppStrings.statusOpen),
    ('in_progress', AppStrings.statusInProgress),
    ('resolved', AppStrings.statusResolved),
  ];

  int _count(String status) => status == StatusFilterChips.all
      ? complaints.length
      : complaints.where((c) => c.status == status).length;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        for (final (status, label) in _items)
          Expanded(
            child: _SummaryCard(
              label: label,
              count: _count(status),
              color: status == StatusFilterChips.all
                  ? Colors.teal
                  : complaintStatusColor(status),
              isSelected: status == selectedStatus,
              onTap: () => onSelected(status),
            ),
          ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.count,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final MaterialColor color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: color.shade50,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? color.shade700 : color.shade100,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Column(
              children: [
                _fit(
                  Text(
                    '$count',
                    style: textTheme.titleLarge?.copyWith(
                      color: color.shade900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _fit(
                  Text(
                    label,
                    style: textTheme.labelSmall?.copyWith(
                      color: color.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Mengecilkan teks agar tetap satu baris pada layar sempit.
  Widget _fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, child: child);
}
