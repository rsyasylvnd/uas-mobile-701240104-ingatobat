import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/obat_provider.dart';
import 'detail_obat_screen.dart';
import 'form_obat_screen.dart';
import 'riwayat_screen.dart';

class DaftarObatScreen extends StatelessWidget {
  const DaftarObatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ObatProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('IngatObat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RiwayatScreen()),
              );
            },
          ),
        ],
      ),
      body: _isi(provider),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormObatScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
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
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailObatScreen(obatId: obat.id!),
              ),
            );
          },
        );
      },
    );
  }
}