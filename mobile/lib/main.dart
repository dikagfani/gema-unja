import 'package:flutter/material.dart';
import 'screens/home_screens.dart'; // disesuaikan dengan nama file kamu yang pakai huruf 's'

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
        colorSchemeSeed: Colors.orange,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}