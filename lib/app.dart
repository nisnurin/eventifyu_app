import 'package:material_ui/material_ui.dart';

import 'core/routes.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/feedback.dart';
import 'screens/root/app_root.dart';

class EventifyUApp extends StatelessWidget {
  const EventifyUApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EventifyU',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      scaffoldMessengerKey: rootMessengerKey,
      home: const AppRoot(),
      onGenerateRoute: AppRoutes.onGenerate,
    );
  }
}
