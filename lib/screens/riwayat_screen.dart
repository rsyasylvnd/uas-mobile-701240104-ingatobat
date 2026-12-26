import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/obat_provider.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  String _cari = '';

  String _tanggalLengkap(DateTime t) {
    const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const bulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${hari[t.weekday - 1]}, ${t.day} ${bulan[t.month - 1]} ${t.year}';
  }

  @override
  Widget build(BuildContext context) {
    final hasil = context
        .watch<ObatProvider>()
        .riwayat
        .where((r) => r.namaObat.toLowerCase().contains(_cari.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Minum')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Cari nama obat',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (nilai) => setState(() => _cari = nilai),
            ),
          ),
          Expanded(
            child: hasil.isEmpty
                ? const Center(child: Text('Belum ada riwayat'))
                : ListView.builder(
                    itemCount: hasil.length,
                    itemBuilder: (context, index) {
                      final r = hasil[index];
                      final waktu = DateTime.parse(r.waktu);
                      final pukul = r.waktu.substring(11, 16);
                      return ListTile(
                        leading: const Icon(Icons.check_circle),
                        title: Text(r.namaObat),
                        subtitle: Text(
                          '${_tanggalLengkap(waktu)}\n${r.dosis}, jadwal ${r.jadwal}',
                        ),
                        trailing: Text(pukul),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}