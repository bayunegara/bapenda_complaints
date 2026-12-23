import 'package:material_ui/material_ui.dart';

import '../models/complaint.dart';
import '../models/complaint_options.dart';
import 'complaint_age.dart';
import 'complaint_badges.dart';
import 'complaint_image.dart';

/// Ringkasan satu pengaduan pada daftar.
class ComplaintCard extends StatelessWidget {
  const ComplaintCard({super.key, required this.complaint, this.onTap});

  final Complaint complaint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // Format lokasi: "Kuta Utara, Badung" -> "Kuta Utara".
    final district = complaint.reporter.location.split(',').first.trim();
    final isUrgent = isUrgentComplaint(complaint.status, complaint.priority);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          // Garis merah di sisi kiri untuk tiket mendesak.
          foregroundDecoration: isUrgent
              ? BoxDecoration(
                  border: Border(
                    left: BorderSide(color: Colors.red.shade700, width: 4),
                  ),
                )
              : null,
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              ComplaintImage(
                url: complaint.images.firstOrNull,
                width: 80,
                height: 80,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        Text(complaint.ticketCode, style: mutedStyle),
                        ComplaintAge(createdAt: complaint.createdAt),
                      ],
                    ),
                    Text(
                      complaint.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      '${complaint.category} • $district',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mutedStyle,
                    ),
                    ComplaintBadges(complaint: complaint),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
