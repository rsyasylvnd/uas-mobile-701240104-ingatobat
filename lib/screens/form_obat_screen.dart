import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/obat.dart';
import '../providers/obat_provider.dart';

class FormObatScreen extends StatefulWidget {
  const FormObatScreen({super.key});

  @override
  State<FormObatScreen> createState() => _FormObatScreenState();
}

class _FormObatScreenState extends State<FormObatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _dosis = TextEditingController();
  final _jam = TextEditingController();
  final _catatan = TextEditingController();

  @override
  void dispose() {
    _nama.dispose();
    _dosis.dispose();
    _jam.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _pilihJam() async {
    final waktu = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (waktu == null) return;
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');
    _jam.text = '$jam:$menit';
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<ObatProvider>().tambah(
          Obat(
            nama: _nama.text.trim(),
            dosis: _dosis.text.trim(),
            jam: _jam.text,
            catatan: _catatan.text.trim(),
          ),
        );
    if (!mounted) return;
    Navigator.pop(context);
  }

  String? _wajib(String? nilai) {
    if (nilai == null || nilai.trim().isEmpty) return 'Wajib diisi';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Obat')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nama,
              decoration: const InputDecoration(labelText: 'Nama obat'),
              validator: _wajib,
            ),
            TextFormField(
              controller: _dosis,
              decoration: const InputDecoration(labelText: 'Dosis, contoh: 1 tablet'),
              validator: _wajib,
            ),
            TextFormField(
              controller: _jam,
              readOnly: true,
              onTap: _pilihJam,
              decoration: const InputDecoration(labelText: 'Jam minum'),
              validator: _wajib,
            ),
            TextFormField(
              controller: _catatan,
              decoration: const InputDecoration(labelText: 'Catatan (boleh kosong)'),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _simpan, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}