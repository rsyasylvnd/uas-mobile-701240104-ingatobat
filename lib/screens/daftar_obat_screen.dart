import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/obat_provider.dart';

class DaftarObatScreen extends StatelessWidget {
  const DaftarObatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ObatProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('IngatObat')),
      body: _isi(provider),
    );
  }

  Widget _isi(ObatProvider provider) {
    if (provider.sedangMemuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.pesanError != null) {
      return Center(child: Text(provider.pesanError!));
    }
    if (provider.daftar.isEmpty) {
      return const Center(child: Text('Belum ada obat'));
    }
    return ListView.builder(
      itemCount: provider.daftar.length,
      itemBuilder: (context, index) {
        final obat = provider.daftar[index];
        return ListTile(
          leading: const Icon(Icons.medication),
          title: Text(obat.nama),
          subtitle: Text(obat.dosis),
          trailing: Text(obat.jam),
        );
      },
    );
  }
}