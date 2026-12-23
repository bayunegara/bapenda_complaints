import 'package:bapenda_complaints/models/complaint.dart';
import 'package:bapenda_complaints/pages/complaint_detail_page.dart';
import 'package:bapenda_complaints/utils/phone_helper.dart';
import 'package:bapenda_complaints/widgets/masked_phone_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _phone = '+6281234567890';
const _masked = '+62812****7890';

Future<void> _pumpText(
  WidgetTester tester,
  String phone, {
  bool compact = false,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 120,
          child: MaskedPhoneText(phone: phone, compact: compact),
        ),
      ),
    ),
  ),
);

void main() {
  test('maskPhone', () {
    expect(PhoneHelper.maskPhone(_phone), _masked);
    expect(PhoneHelper.maskPhone('  $_phone '), _masked);
    expect(PhoneHelper.maskPhone('081234567890'), '08********90');
    expect(PhoneHelper.maskPhone('0361123'), '03***23');
    for (final short in ['', '   ', '-', '0811', '+62811']) {
      expect(PhoneHelper.maskPhone(short), '****');
    }
  });

  testWidgets('detail: nomor tersamar, lalu show/hide', (tester) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: ComplaintDetailPage(
          complaint: Complaint.fromJson({
            'id': 1,
            'ticketCode': 'BPD-2026-001',
            'reporter': {'name': 'Wayan', 'phone': _phone},
          }),
        ),
      ),
    );
    expect(find.text(_masked), findsOneWidget);
    expect(find.text(_phone), findsNothing);

    await tester.tap(find.byTooltip('Tampilkan nomor'));
    await tester.pump();
    expect(find.text(_phone), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    await tester.tap(find.byTooltip('Sembunyikan nomor'));
    await tester.pump();
    expect(find.text(_masked), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
  });

  testWidgets('nomor panjang tidak overflow', (tester) async {
    for (final compact in [false, true]) {
      await _pumpText(tester, '+62812345678901234567890', compact: compact);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('nomor baru kembali tersamar', (tester) async {
    await _pumpText(tester, _phone);
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(find.text(_phone), findsOneWidget);

    await _pumpText(tester, '+6281987654321');
    expect(find.text('+62819****4321'), findsOneWidget);
  });

  testWidgets('tanpa nomor tidak ada tombol', (tester) async {
    await _pumpText(tester, '-');
    expect(find.text('-'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
  });
}
