import 'package:flutter/material.dart';
import 'screens/home_screens.dart';

class GemaColors {
  static const Color primaryYellow = Color(0xFFFFD43B); // Kuning utama
  static const Color lightYellow = Color(0xFFFFF5CC); // Kuning muda
  static const Color darkText = Color(0xFF263449);
  static const Color secondaryText = Color(0xFF7A8493);
  static const Color background = Color(0xFFFFFFFF); // Putih

  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'beasiswa':
        return const Color(0xFFE8F0FF);
      case 'lomba':
        return const Color(0xFFFFF0D9);
      case 'ukm':
        return const Color(0xFFE6F6EC);
      case 'workshop':
        return const Color(0xFFF1E9FF);
      case 'bootcamp':
        return const Color(0xFFFFE9E9);
      default:
        return const Color(0xFFF0F0F0);
    }
  }
}

void main() {
  runApp(const GemaUnjaApp());
}

class GemaUnjaApp extends StatelessWidget {
  const GemaUnjaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GEMA UNJA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: GemaColors.primaryYellow,
          primary: GemaColors.primaryYellow,
          secondary: GemaColors.darkText,
          surface: GemaColors.background,
        ),
        scaffoldBackgroundColor: GemaColors.background,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color:GemaColors.darkText),
          bodyMedium: TextStyle(color: GemaColors.darkText),
        ),
      ),

      home: const HomeScreen(), // Halaman pertama aplikasi
    );
  }
}
