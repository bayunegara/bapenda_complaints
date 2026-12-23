import 'package:bapenda_complaints/models/complaint.dart';
import 'package:bapenda_complaints/pages/complaint_list_page.dart';
import 'package:bapenda_complaints/services/complaint_service.dart';
import 'package:bapenda_complaints/utils/wita_date.dart';
import 'package:bapenda_complaints/widgets/complaint_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeService extends ComplaintService {
  @override
  Future<List<Complaint>> fetchComplaints() async => [
    for (final (id, status) in [(1, 'open'), (7, 'resolved')])
      Complaint.fromJson({
        'id': id,
        'ticketCode': 'BPD-${toWitaIso(DateTime.now()).substring(0, 4)}-00$id',
        'title': 'Judul $id',
        'description': 'Deskripsi $id',
        'category': 'BPHTB',
        'status': status,
        'priority': 'high',
        'rating': 4,
        'reporter': {
          'name': 'Pelapor $id',
          'phone': '+62811',
          'location': 'Mengwi, Badung',
        },
        'createdAt': '2026-12-22T08:15:00+08:00',
        'updatedAt': '2026-12-22T08:15:00+08:00',
      }),
  ];
}

Future<void> _pumpPage(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(home: ComplaintListPage(service: _FakeService())),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, String label, String text) =>
    tester.enterText(find.widgetWithText(TextFormField, label), text);

void main() {
  test('format tanggal WITA', () {
    final iso = toWitaIso(DateTime.utc(2026, 12, 31, 17, 5));
    expect(iso, '2027-01-01T01:05:00+08:00');
    expect(formatWita(iso), '1 Jan 2027, 01:05 WITA');
    expect(formatWita(''), '-');
  });

  testWidgets('create: validasi, nomor tiket, dan reset filter', (
    tester,
  ) async {
    await _pumpPage(tester);
    await _tap(tester, find.widgetWithText(ChoiceChip, 'Selesai'));
    await _tap(tester, find.byType(FloatingActionButton));

    expect(find.text('Status'), findsNothing);
    await _tap(tester, find.text('Kirim Pengaduan'));
    for (final label in [
      'Judul',
      'Deskripsi',
      'Nama pelapor',
      'Telepon',
      'Lokasi kecamatan',
    ]) {
      expect(find.text('$label wajib diisi'), findsOneWidget);
    }
    expect(find.text('Kategori wajib dipilih'), findsOneWidget);

    await _fill(tester, 'Judul', 'Pengaduan baru');
    await _fill(tester, 'Deskripsi', 'Isi');
    await _fill(tester, 'Nama pelapor', 'Wayan');
    await _fill(tester, 'Telepon', '0811');
    await _fill(tester, 'Lokasi kecamatan', 'Petang');
    await _tap(tester, find.text('Kategori'));
    await _tap(tester, find.text('PBB-P2').last);
    await _tap(tester, find.text('Kirim Pengaduan'));

    // Status 'open' tidak lolos filter 'Selesai'.
    expect(find.text('Pengaduan baru'), findsNothing);
    expect(find.textContaining('tersembunyi oleh filter'), findsOneWidget);
    await _tap(tester, find.widgetWithText(SnackBarAction, 'Reset Filter'));

    final card = tester.widget<ComplaintCard>(find.byType(ComplaintCard).first);
    expect(card.complaint.title, 'Pengaduan baru');
    expect(card.complaint.id, 8);
    expect(card.complaint.ticketCode, endsWith('-008'));
    expect(card.complaint.reporter.location, 'Petang, Badung');
  });

  testWidgets('edit: status berubah dan daftar ikut sinkron', (tester) async {
    await _pumpPage(tester);
    await _tap(tester, find.text('Judul 1'));
    expect(find.text('22 Des 2026, 08:15 WITA'), findsWidgets);
    await _tap(tester, find.text('Edit'));

    await _fill(tester, 'Judul', 'Judul diubah');
    await _tap(tester, find.text('Baru'));
    await _tap(tester, find.text('Ditolak').last);
    await _tap(tester, find.text('Simpan Perubahan'));

    expect(find.byType(ComplaintCard), findsNWidgets(2));
    final updated = tester
        .widget<ComplaintCard>(find.byType(ComplaintCard).first)
        .complaint;
    expect(updated.id, 1);
    expect(updated.title, 'Judul diubah');
    expect(updated.status, 'rejected');
    expect(updated.rating, 4);
    expect(updated.createdAt, '2026-12-22T08:15:00+08:00');
    expect(updated.updatedAt, isNot(updated.createdAt));
    expect(find.widgetWithText(SnackBarAction, 'Reset Filter'), findsNothing);
  });

  testWidgets('hapus: batal lalu konfirmasi', (tester) async {
    await _pumpPage(tester);
    await _tap(tester, find.text('Judul 1'));

    await _tap(tester, find.text('Hapus'));
    await _tap(tester, find.text('Batal'));
    expect(find.text('Hapus'), findsOneWidget);

    await _tap(tester, find.text('Hapus'));
    await _tap(tester, find.text('Ya, Hapus'));
    expect(find.text('Judul 1'), findsNothing);
    expect(find.byType(ComplaintCard), findsOneWidget);
    expect(find.textContaining('berhasil dihapus'), findsOneWidget);
  });
}
