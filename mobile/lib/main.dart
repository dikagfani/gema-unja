import 'package:flutter/material.dart';
import 'screens/home_screens.dart';

class GemaColors {
  static const Color primaryYellow = Color(0xFFFFD43B); // Kuning utama
  static const Color lightYellow = Color(0xFFFFF5CC); // Kuning muda
  static const Color darkText = Color(0xFF263449);
  static const Color secondaryText = Color(0xFF7A8493);
  static const Color background = Color(0xFFFFFFFF); // Putih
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
          seedColor: const Color(0xFFFFD43B),
          primary: const Color(0xFFFFD43B),
          secondary: const Color(0xFF263449),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF263449)),
          bodyMedium: TextStyle(color: Color(0xFF263449)),
        ),
      ),

      home: const HomeScreen(), // Halaman pertama aplikasi
    );
  }
}
