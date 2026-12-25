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
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const DaftarObatScreen(),
    );
  }
}