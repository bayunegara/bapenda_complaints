import 'package:material_ui/material_ui.dart';

import 'constants/app_strings.dart';
import 'pages/complaint_list_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.teal)),
      home: const ComplaintListPage(),
    );
  }
}
