import 'package:material_ui/material_ui.dart';

import 'pages/complaint_list_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pengaduan Bapenda Badung',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.teal)),
      home: const ComplaintListPage(),
    );
  }
}
