import 'package:fluent_ui/fluent_ui.dart';

import '../features/catalog/presentation/home_screen.dart';
import 'theme.dart';

class KayCastApp extends StatelessWidget {
  const KayCastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FluentApp(
      title: 'KayCast',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const HomeScreen(),
    );
  }
}
