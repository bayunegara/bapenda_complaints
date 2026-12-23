import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../models/complaint.dart';
import '../models/complaint_action_result.dart';
import '../services/complaint_service.dart';
import '../widgets/complaint_card.dart';
import '../widgets/complaint_summary_dashboard.dart';
import '../widgets/status_filter_chips.dart';
import 'complaint_detail_page.dart';
import 'complaint_form_page.dart';

/// Halaman utama: daftar pengaduan dengan pencarian dan filter status.
class ComplaintListPage extends StatefulWidget {
  const ComplaintListPage({super.key, this.service});

  /// Opsional, agar service bisa diganti saat test.
  final ComplaintService? service;

  @override
  State<ComplaintListPage> createState() => _ComplaintListPageState();
}

class _ComplaintListPageState extends State<ComplaintListPage> {
  final TextEditingController _searchController = TextEditingController();
  late final ComplaintService _service = widget.service ?? ComplaintService();

  bool _isLoading = true;
  String? _errorMessage;
  List<Complaint> _allComplaints = [];
  String _selectedStatus = StatusFilterChips.all;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadComplaints() async {
    try {
      final complaints = await _service.fetchComplaints();
      if (!mounted) return;
      setState(() {
        _allComplaints = complaints;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    _loadComplaints();
  }

  void _selectStatus(String status) => setState(() => _selectedStatus = status);

  void _resetFilter() {
    setState(() {
      _searchController.clear();
      _selectedStatus = StatusFilterChips.all;
    });
  }

  Future<void> _openCreateForm() =>
      _openPage(ComplaintFormPage(existingComplaints: _allComplaints));

  Future<void> _openDetail(Complaint complaint) =>
      _openPage(ComplaintDetailPage(complaint: complaint));

  Future<void> _openPage(Widget page) async {
    // Agar keyboard pencarian tidak muncul lagi saat kembali ke halaman ini.
    FocusScope.of(context).unfocus();
    final result = await Navigator.of(context)
        .push<ComplaintActionResult>(MaterialPageRoute(builder: (_) => page));
    if (result == null || !mounted) return;
    _applyResult(result);
  }

  /// Menyinkronkan daftar dengan hasil create/edit/hapus.
  void _applyResult(ComplaintActionResult result) {
    final changed = result.complaint;

    setState(() {
      _allComplaints = switch (result.type) {
        ComplaintActionType.created => [changed, ..._allComplaints],
        ComplaintActionType.updated => [
          for (final c in _allComplaints) c.id == changed.id ? changed : c,
        ],
        ComplaintActionType.deleted => [
          for (final c in _allComplaints)
            if (c.id != changed.id) c,
        ],
      };
    });

    // Data tersimpan tetapi tidak lolos filter/pencarian aktif: beri tahu
    // pengguna supaya tidak dikira hilang.
    final isHidden =
        result.type != ComplaintActionType.deleted &&
        !_filteredComplaints.any((c) => c.id == changed.id);
    final message = switch (result.type) {
      ComplaintActionType.created => AppStrings.complaintCreated(
        changed.ticketCode,
      ),
      ComplaintActionType.updated => AppStrings.complaintUpdated(
        changed.ticketCode,
      ),
      ComplaintActionType.deleted => AppStrings.complaintDeleted(
        changed.ticketCode,
      ),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppStrings.actionResult(message, isHidden: isHidden)),
          // Tetap tertutup otomatis walaupun punya tombol aksi.
          persist: false,
          action: isHidden
              ? SnackBarAction(
                  label: AppStrings.resetFilter,
                  onPressed: _resetFilter,
                )
              : null,
        ),
      );
  }

  /// Dihitung dari data asli + filter aktif, jadi tidak perlu state tambahan.
  List<Complaint> get _filteredComplaints {
    final query = _searchController.text.trim().toLowerCase();

    return _allComplaints.where((complaint) {
      final matchesStatus =
          _selectedStatus == StatusFilterChips.all ||
          complaint.status == _selectedStatus;
      final matchesQuery = [
        complaint.ticketCode,
        complaint.title,
        complaint.category,
        complaint.reporter.location,
      ].any((field) => field.toLowerCase().contains(query));

      return matchesStatus && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appTitle)),
      body: SafeArea(child: _buildBody()),
      floatingActionButton: _isLoading || _errorMessage != null
          ? null
          : FloatingActionButton.extended(
              onPressed: _openCreateForm,
              icon: const Icon(Icons.add),
              label: const Text(AppStrings.createComplaint),
            ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final errorMessage = _errorMessage;
    if (errorMessage != null) {
      return _MessageView(
        icon: Icons.error_outline,
        title: AppStrings.loadErrorTitle,
        message: errorMessage,
        actionLabel: AppStrings.retry,
        onAction: _retry,
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: ComplaintSummaryDashboard(
            complaints: _allComplaints,
            selectedStatus: _selectedStatus,
            onSelected: _selectStatus,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: _buildSearchField(),
        ),
        StatusFilterChips(
          selectedStatus: _selectedStatus,
          onSelected: _selectStatus,
        ),
        const SizedBox(height: 8),
        Expanded(child: _buildList()),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: AppStrings.searchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                tooltip: AppStrings.clearSearch,
                icon: const Icon(Icons.clear),
                onPressed: () => setState(_searchController.clear),
              ),
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildList() {
    final complaints = _filteredComplaints;
    if (complaints.isEmpty) {
      return _MessageView(
        icon: Icons.search_off,
        title: AppStrings.emptyTitle,
        message: AppStrings.emptyMessage,
        actionLabel: AppStrings.resetFilter,
        onAction: _resetFilter,
      );
    }

    return ListView.separated(
      // Ruang bawah agar kartu terakhir tidak tertutup tombol Buat Pengaduan.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: complaints.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) => ComplaintCard(
        key: ValueKey(complaints[index].id),
        complaint: complaints[index],
        onTap: () => _openDetail(complaints[index]),
      ),
    );
  }
}

/// Tampilan pesan di tengah layar dengan satu aksi (error dan empty state).
class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      // Bisa di-scroll agar tidak overflow saat keyboard terbuka.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
