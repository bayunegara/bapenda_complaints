import 'package:material_ui/material_ui.dart';

import '../utils/date_helper.dart';

/// Umur tiket: ikon jam dan waktu relatif, mis. "2 hari lalu".
class ComplaintAge extends StatelessWidget {
  const ComplaintAge({super.key, required this.createdAt});

  /// Tanggal pembuatan tiket dalam ISO-8601.
  final String createdAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(Icons.schedule, size: 14, color: color),
        Flexible(
          child: Text(
            formatRelativeTime(createdAt),
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
