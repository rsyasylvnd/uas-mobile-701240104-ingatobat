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
                      final tanggal = r.waktu.substring(0, 10);
                      final hariBaru = index == 0 ||
                          hasil[index - 1].waktu.substring(0, 10) != tanggal;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hariBaru) ...[
                            if (index > 0) const Divider(thickness: 1),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                              child: Text(
                                _tanggalLengkap(DateTime.parse(r.waktu)),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                          ListTile(
                            leading: const Icon(Icons.check_circle),
                            title: Text(r.namaObat),
                            subtitle: Text('${r.dosis}, jadwal ${r.jadwal}'),
                            trailing: Text(r.waktu.substring(11, 16)),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}