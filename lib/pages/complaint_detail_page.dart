import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../models/complaint.dart';
import '../models/complaint_action_result.dart';
import '../models/complaint_options.dart';
import '../utils/wita_date.dart';
import '../widgets/complaint_age.dart';
import '../widgets/complaint_badges.dart';
import '../widgets/complaint_image.dart';
import '../widgets/masked_phone_text.dart';
import 'complaint_form_page.dart';

/// Detail satu pengaduan. Hasil edit/hapus dikirim ke halaman pemanggil
/// sebagai [ComplaintActionResult].
class ComplaintDetailPage extends StatelessWidget {
  const ComplaintDetailPage({super.key, required this.complaint});

  final Complaint complaint;

  Future<void> _edit(BuildContext context) async {
    final result = await Navigator.of(context).push<ComplaintActionResult>(
      MaterialPageRoute(
        builder: (_) => ComplaintFormPage(initialData: complaint),
      ),
    );
    if (result == null || !context.mounted) return;
    // Teruskan ke daftar, karena halaman ini tidak menyimpan state.
    Navigator.of(context).pop(result);
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.deleteDialogTitle),
        content: Text(AppStrings.deleteDialogMessage(complaint.ticketCode)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: const Text(AppStrings.confirmDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    Navigator.of(context).pop(ComplaintActionResult.deleted(complaint));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final images = complaint.images;

    return Scaffold(
      appBar: AppBar(title: Text(complaint.ticketCode)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (images.isEmpty)
            const ComplaintImage(
              url: null,
              width: double.infinity,
              height: 200,
            ),
          for (final (index, url) in images.indexed)
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
              child: ComplaintImage(
                url: url,
                width: double.infinity,
                height: 200,
              ),
            ),
          const SizedBox(height: 16),
          ComplaintBadges(complaint: complaint),
          const SizedBox(height: 8),
          Text(complaint.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            complaint.description.isEmpty
                ? AppStrings.noDescription
                : complaint.description,
          ),
          const Divider(height: 32),
          _InfoRow(AppStrings.category, complaint.category),
          _InfoRow(
            AppStrings.priority,
            complaintPriorityLabel(complaint.priority),
          ),
          _InfoRow(
            AppStrings.rating,
            complaint.rating > 0
                ? AppStrings.ratingValue(complaint.rating)
                : AppStrings.noRating,
          ),
          _InfoRow(
            AppStrings.createdAt,
            formatWita(complaint.createdAt),
            trailing: ComplaintAge(createdAt: complaint.createdAt),
          ),
          _InfoRow(AppStrings.updatedAt, formatWita(complaint.updatedAt)),
          const Divider(height: 32),
          Text(AppStrings.reporter, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          _InfoRow(AppStrings.name, complaint.reporter.name),
          _InfoRow.custom(
            AppStrings.phone,
            child: MaskedPhoneText(
              phone: complaint.reporter.phone,
              compact: true,
            ),
          ),
          _InfoRow(AppStrings.location, complaint.reporter.location),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _delete(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text(AppStrings.delete),
                ),
              ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _edit(context),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text(AppStrings.edit),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, String this.value, {this.trailing}) : child = null;

  /// Baris dengan widget sendiri sebagai nilai, sejajar tengah dengan label.
  const _InfoRow.custom(this.label, {required Widget this.child})
    : value = null,
      trailing = null;

  final String label;
  final String? value;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: child == null
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [child ?? Text(value ?? ''), ?trailing],
            ),
          ),
        ],
      ),
    );
  }
}
