import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/obat_provider.dart';
import 'screens/daftar_obat_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ObatProvider()..muatData(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IngatObat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF1F8F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFCDEAE4),
          foregroundColor: Colors.black,
        ),
      ),
      home: const DaftarObatScreen(),
    );
  }
}