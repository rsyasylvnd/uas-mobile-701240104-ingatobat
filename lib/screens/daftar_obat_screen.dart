import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/obat.dart';
import '../providers/obat_provider.dart';
import 'detail_obat_screen.dart';
import 'form_obat_screen.dart';
import 'riwayat_screen.dart';

class DaftarObatScreen extends StatelessWidget {
  const DaftarObatScreen({super.key});

  static const _warna = [
    Color(0xFFFCE4EC),
    Color(0xFFEDE7F6),
    Color(0xFFFFF3E0),
    Color(0xFFE3F2FD),
  ];

  void _buka(BuildContext context, Widget halaman) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ObatProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('IngatObat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => _buka(context, const RiwayatScreen()),
          ),
        ],
      ),
      body: _isi(context, provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _buka(context, const FormObatScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Obat'),
      ),
    );
  }

  Widget _isi(BuildContext context, ObatProvider provider) {
    if (provider.sedangMemuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.pesanError != null) {
      return Center(child: Text(provider.pesanError!));
    }
    if (provider.daftar.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.medication_liquid, size: 96, color: Color(0xFF2E8B6A)),
            SizedBox(height: 12),
            Text('Belum ada obat', style: TextStyle(fontSize: 18)),
            SizedBox(height: 4),
            Text('Tekan Tambah Obat untuk mulai'),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: provider.daftar.length,
      itemBuilder: (context, index) =>
          _kartu(context, provider, provider.daftar[index]),
    );
  }

  Widget _kartu(BuildContext context, ObatProvider provider, Obat obat) {
    return Card(
      color: _warna[obat.id! % _warna.length],
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        leading: const CircleAvatar(
          radius: 26,
          backgroundColor: Colors.white,
          child: Icon(Icons.medication, color: Color(0xFF5F7F63)),
        ),
        title: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Text(
            obat.nama,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(obat.dosis),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final jam in obat.jam.split(', '))
                  _label(jam, provider.sudahDiminum(obat, jam)),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _buka(context, DetailObatScreen(obatId: obat.id!)),
      ),
    );
  }

  Widget _label(String jam, bool sudah) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: sudah ? const Color(0xFFA5D6A7) : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(sudah ? Icons.check_circle : Icons.schedule, size: 14),
          const SizedBox(width: 4),
          Text(jam),
        ],
      ),
    );
  }
}
