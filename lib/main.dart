import 'package:material_ui/material_ui.dart';
import 'collector_screen.dart';

void main() => runApp(const CardArenaCollectorApp());

class CardArenaCollectorApp extends StatelessWidget {
  const CardArenaCollectorApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CardArena TCG Collector',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF9B6BFF), brightness: Brightness.dark),
      scaffoldBackgroundColor: const Color(0xFF080B18),
    ),
    home: const CollectorScreen(),
  );
}
