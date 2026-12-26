import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/obat_provider.dart';
import 'form_obat_screen.dart';

class DetailObatScreen extends StatelessWidget {
  final int obatId;

  const DetailObatScreen({super.key, required this.obatId});

  Future<void> _hapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus obat?'),
        content: const Text('Data yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;
    final provider = context.read<ObatProvider>();
    Navigator.pop(context);
    await provider.hapus(obatId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ObatProvider>();
    final cocok = provider.daftar.where((o) => o.id == obatId);

    if (cocok.isEmpty) {
      return Scaffold(appBar: AppBar(title: const Text('Detail Obat')));
    }
    final obat = cocok.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Obat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(title: const Text('Nama obat'), subtitle: Text(obat.nama)),
          ListTile(title: const Text('Dosis'), subtitle: Text(obat.dosis)),
          ListTile(
            title: const Text('Catatan'),
            subtitle: Text(obat.catatan.isEmpty ? '-' : obat.catatan),
          ),
          const Divider(),
          for (final jam in obat.jam.split(', '))
            ListTile(
              title: Text('Jadwal $jam'),
              trailing: provider.sudahDiminum(obat, jam)
                  ? const Chip(label: Text('Sudah diminum'))
                  : FilledButton(
                      onPressed: () => provider.catatMinum(obat, jam),
                      child: const Text('Sudah diminum?'),
                    ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FormObatScreen(obat: obat)),
              );
            },
            child: const Text('Ubah'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _hapus(context),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}