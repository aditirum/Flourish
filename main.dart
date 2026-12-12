import 'package:flutter/material.dart';
import 'screens/flourish_tabs.dart';
void main() { WidgetsFlutterBinding.ensureInitialized(); runApp(const FlourishApp()); }
class FlourishApp extends StatelessWidget {
  const FlourishApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Flourish · Pathwise', debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF759879), surface: const Color(0xFFF8F8F1)),
      scaffoldBackgroundColor: const Color(0xFFF8F8F1),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFFFF9EF), foregroundColor: Color(0xFF315041)),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF779B82))),
    ),
    home: const FlourishTabs(),
  );
}
