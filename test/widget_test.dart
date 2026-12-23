import 'package:bapenda_complaints/models/complaint.dart';
import 'package:bapenda_complaints/pages/complaint_list_page.dart';
import 'package:bapenda_complaints/services/complaint_service.dart';
import 'package:bapenda_complaints/widgets/complaint_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeService extends ComplaintService {
  _FakeService({this.failFirst = false});

  bool failFirst;

  @override
  Future<List<Complaint>> fetchComplaints() async {
    await Future<void>.delayed(ComplaintService.networkDelay);
    if (failFirst) {
      failFirst = false;
      throw Exception('Berkas rusak');
    }
    return [
      _complaint(1, 'NJOP tidak sesuai', 'PBB-P2', 'open', 'Kuta Utara'),
      _complaint(2, 'Validasi tertahan', 'BPHTB', 'resolved', 'Mengwi', [
        'https://example.com/a.jpg',
      ]),
    ];
  }
}

Complaint _complaint(
  int id,
  String title,
  String category,
  String status,
  String district, [
  List<String> images = const [],
]) => Complaint.fromJson({
  'id': id,
  'ticketCode': 'BPD-00$id',
  'title': title,
  'category': category,
  'status': status,
  'reporter': {'location': '$district, Badung'},
  'images': images,
});

Future<void> _pumpPage(WidgetTester tester, {bool failFirst = false}) async {
  // Layar sempit agar overflow ikut terdeteksi.
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: ComplaintListPage(service: _FakeService(failFirst: failFirst)),
    ),
  );
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menampilkan kartu dan fallback thumbnail', (tester) async {
    await _pumpPage(tester);

    expect(find.byType(ComplaintCard), findsNWidgets(2));
    expect(find.text('PBB-P2 • Kuta Utara'), findsOneWidget);
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    // HTTP di widget test selalu gagal, sehingga errorBuilder terpakai.
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
  });

  testWidgets('mencari di keempat field', (tester) async {
    await _pumpPage(tester);

    for (final query in ['bpd-002', 'TERTAHAN', 'bphtb', 'mengwi']) {
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
      expect(find.byType(ComplaintCard), findsOneWidget, reason: query);
      expect(find.text('Validasi tertahan'), findsOneWidget, reason: query);
    }
  });

  testWidgets('filter status, empty state, lalu reset', (tester) async {
    await _pumpPage(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Baru'));
    await tester.pumpAndSettle();
    expect(find.text('NJOP tidak sesuai'), findsOneWidget);
    expect(find.byType(ComplaintCard), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'mengwi');
    await tester.pumpAndSettle();
    expect(find.byType(ComplaintCard), findsNothing);

    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();
    expect(find.byType(ComplaintCard), findsNWidgets(2));
    expect(find.text('mengwi'), findsNothing);
  });

  testWidgets('error state bisa dicoba lagi', (tester) async {
    await _pumpPage(tester, failFirst: true);
    expect(find.text('Berkas rusak'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(ComplaintCard), findsNWidgets(2));
  });
}
