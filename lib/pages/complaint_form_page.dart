import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../models/complaint.dart';
import '../models/complaint_action_result.dart';
import '../models/complaint_options.dart';
import '../utils/wita_date.dart';
import '../widgets/status_badge.dart';

/// Form pengaduan: Create jika [initialData] null, selain itu Edit.
class ComplaintFormPage extends StatefulWidget {
  const ComplaintFormPage({
    super.key,
    this.initialData,
    this.existingComplaints = const [],
  });

  final Complaint? initialData;

  /// Dipakai saat Create agar `id` dan `ticketCode` baru tidak bentrok.
  final List<Complaint> existingComplaints;

  @override
  State<ComplaintFormPage> createState() => _ComplaintFormPageState();
}

class _ComplaintFormPageState extends State<ComplaintFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _locationController;

  String? _category;
  late String _priority;
  late String _status;

  bool get _isEdit => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    final data = widget.initialData;
    _titleController = TextEditingController(text: data?.title);
    _descriptionController = TextEditingController(text: data?.description);
    _nameController = TextEditingController(text: data?.reporter.name);
    _phoneController = TextEditingController(text: data?.reporter.phone);
    _locationController = TextEditingController(text: data?.reporter.location);
    _category = data?.category;
    _priority = data?.priority ?? 'medium';
    _status = data?.status ?? 'open';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final data = widget.initialData;
    Navigator.of(context).pop(
      data == null
          ? ComplaintActionResult.created(_buildNew())
          : ComplaintActionResult.updated(_buildUpdated(data)),
    );
  }

  Complaint _buildNew() {
    final now = DateTime.now();
    final timestamp = toWitaIso(now);
    return Complaint(
      id: _nextId(),
      ticketCode: _nextTicketCode(timestamp.substring(0, 4)),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category!,
      status: _status,
      priority: _priority,
      rating: 0,
      reporter: Reporter(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        location: _normalizedLocation(),
      ),
      images: const [],
      createdAt: timestamp,
      updatedAt: timestamp,
    );
  }

  Complaint _buildUpdated(Complaint data) {
    return data.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      status: _status,
      priority: _priority,
      reporter: data.reporter.copyWith(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        location: _normalizedLocation(),
      ),
      updatedAt: toWitaIso(DateTime.now()),
    );
  }

  int _nextId() => widget.existingComplaints.map((c) => c.id).fold(0, max) + 1;

  /// Nomor urut terbesar pada tahun berjalan + 1, contoh: BPD-2026-016.
  String _nextTicketCode(String year) {
    final prefix = 'BPD-$year-';
    final lastNumber = widget.existingComplaints
        .where((c) => c.ticketCode.startsWith(prefix))
        .map((c) => int.tryParse(c.ticketCode.substring(prefix.length)) ?? 0)
        .fold(0, max);
    return '$prefix${(lastNumber + 1).toString().padLeft(3, '0')}';
  }

  /// Menyamakan format dengan data: "Kuta Utara" -> "Kuta Utara, Badung".
  String _normalizedLocation() {
    final location = _locationController.text.trim();
    return location.contains(',') ? location : '$location, Badung';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? AppStrings.editComplaint : AppStrings.createComplaint,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // Bukan ListView: semua field harus tetap ter-mount agar tervalidasi.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                _buildTextField(_titleController, AppStrings.title),
                _buildTextField(
                  _descriptionController,
                  AppStrings.description,
                  maxLines: 4,
                ),
                _buildDropdown(
                  label: AppStrings.category,
                  value: _category,
                  options: complaintCategories,
                  onChanged: (value) => _category = value,
                ),
                _buildDropdown(
                  label: AppStrings.priority,
                  value: _priority,
                  options: complaintPriorities,
                  labelOf: complaintPriorityLabel,
                  onChanged: (value) => _priority = value,
                ),
                if (_isEdit)
                  _buildDropdown(
                    label: AppStrings.status,
                    value: _status,
                    options: complaintStatuses,
                    labelOf: complaintStatusLabel,
                    onChanged: (value) => _status = value,
                  ),
                _buildTextField(
                  _nameController,
                  AppStrings.reporterName,
                  capitalization: TextCapitalization.words,
                ),
                _buildTextField(
                  _phoneController,
                  AppStrings.phone,
                  keyboardType: TextInputType.phone,
                ),
                _buildTextField(
                  _locationController,
                  AppStrings.district,
                  capitalization: TextCapitalization.words,
                ),
                FilledButton(
                  onPressed: _submit,
                  child: Text(
                    _isEdit
                        ? AppStrings.saveChanges
                        : AppStrings.submitComplaint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.sentences,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      textInputAction: maxLines == 1 ? TextInputAction.next : null,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        border: const OutlineInputBorder(),
      ),
      validator: (value) =>
          (value ?? '').trim().isEmpty ? AppStrings.fieldRequired(label) : null,
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String> onChanged,
    String Function(String)? labelOf,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        // Nilai lama di luar opsi baku tetap disertakan agar Edit tidak crash.
        for (final option in {...options, ?value})
          DropdownMenuItem(
            value: option,
            child: Text(labelOf?.call(option) ?? option),
          ),
      ],
      onChanged: (selected) {
        if (selected != null) onChanged(selected);
      },
      validator: (selected) =>
          selected == null ? AppStrings.choiceRequired(label) : null,
    );
  }
}
