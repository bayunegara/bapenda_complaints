import 'package:bapenda_complaints/models/complaint.dart';
import 'package:bapenda_complaints/pages/complaint_detail_page.dart';
import 'package:bapenda_complaints/pages/complaint_list_page.dart';
import 'package:bapenda_complaints/services/complaint_service.dart';
import 'package:bapenda_complaints/utils/date_helper.dart';
import 'package:bapenda_complaints/widgets/complaint_card.dart';
import 'package:bapenda_complaints/widgets/complaint_summary_dashboard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Complaint _complaint(int id, String status, String priority) =>
    Complaint.fromJson({
      'id': id,
      'ticketCode': 'BPD-2026-00$id',
      'title': 'Judul $id',
      'status': status,
      'priority': priority,
      'createdAt': DateTime.now()
          .subtract(const Duration(days: 2, hours: 1))
          .toUtc()
          .toIso8601String(),
    });

class _FakeService extends ComplaintService {
  @override
  Future<List<Complaint>> fetchComplaints() async => [
    _complaint(1, 'open', 'high'),
    _complaint(2, 'in_progress', 'high'),
    _complaint(3, 'resolved', 'low'),
    _complaint(4, 'rejected', 'medium'),
  ];
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(320, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: home));
  await tester.pumpAndSettle();
}

/// Angka pada dashboard, urut: total, baru, in progress, resolved.
List<String?> _counts(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(ComplaintSummaryDashboard),
        matching: find.byType(Text),
      ),
    )
    .map((text) => text.data)
    .where((data) => int.tryParse(data ?? '') != null)
    .toList();

void main() {
  test('waktu relatif', () {
    final now = DateTime.parse('2026-12-23T10:00:00+08:00');
    String format(String iso) => formatRelativeTime(iso, now: now);

    expect(format('2026-12-23T09:01:00+08:00'), 'Baru saja');
    expect(format('2026-12-23T09:00:00+08:00'), '1 jam lalu');
    expect(format('2026-12-22T10:01:00+08:00'), '23 jam lalu');
    expect(format('2026-12-22T10:00:00+08:00'), '1 hari lalu');
    expect(format('2026-12-23T12:00:00+08:00'), 'Baru saja');
    expect(format(''), '-');
    expect(format('bukan tanggal'), '-');
  });

  testWidgets('kartu dashboard mengubah filter, angka tetap total', (
    tester,
  ) async {
    await _pump(tester, ComplaintListPage(service: _FakeService()));
    expect(_counts(tester), ['4', '1', '1', '1']);

    for (final (label, title) in [
      ('Baru', 'Judul 1'),
      ('In Progress', 'Judul 2'),
      ('Resolved', 'Judul 3'),
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(ComplaintSummaryDashboard),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ComplaintCard), findsOneWidget);
      expect(find.text(title), findsOneWidget);
      expect(_counts(tester), ['4', '1', '1', '1']);
    }

    await tester.tap(find.text('Total Tiket'));
    await tester.pumpAndSettle();
    expect(find.byType(ComplaintCard), findsNWidgets(4));
  });

  testWidgets('angka dashboard ikut berubah setelah hapus', (tester) async {
    await _pump(tester, ComplaintListPage(service: _FakeService()));
    await tester.tap(find.text('Judul 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya, Hapus'));
    await tester.pumpAndSettle();
    expect(_counts(tester), ['3', '0', '1', '1']);
  });

  testWidgets('hanya tiket open + high yang mendesak', (tester) async {
    await _pump(tester, ComplaintListPage(service: _FakeService()));
    expect(find.text('Mendesak'), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(ComplaintCard, 'Judul 1'),
        matching: find.text('Mendesak'),
      ),
      findsOneWidget,
    );
    expect(find.text('Tinggi'), findsNWidgets(2));
    expect(find.text('2 hari lalu'), findsNWidgets(4));
  });

  testWidgets('detail menampilkan badge dan umur tiket', (tester) async {
    await _pump(
      tester,
      ComplaintDetailPage(complaint: _complaint(1, 'open', 'high')),
    );
    expect(find.text('Mendesak'), findsOneWidget);
    expect(find.byIcon(Icons.flag), findsOneWidget);
    expect(find.text('2 hari lalu'), findsOneWidget);
  });
}
