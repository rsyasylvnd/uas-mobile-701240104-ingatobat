import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/obat.dart';
import '../providers/obat_provider.dart';

class FormObatScreen extends StatefulWidget {
  final Obat? obat;

  const FormObatScreen({super.key, this.obat});

  @override
  State<FormObatScreen> createState() => _FormObatScreenState();
}

class _FormObatScreenState extends State<FormObatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _dosis = TextEditingController();
  final _catatan = TextEditingController();
  List<String> _daftarJam = ['07:00'];

  @override
  void initState() {
    super.initState();
    final obat = widget.obat;
    if (obat != null) {
      _nama.text = obat.nama;
      _dosis.text = obat.dosis;
      _catatan.text = obat.catatan;
      _daftarJam = obat.jam.split(', ');
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _dosis.dispose();
    _catatan.dispose();
    super.dispose();
  }

  void _pilihJumlah(int jumlah) {
    setState(() {
      if (jumlah == 1) _daftarJam = ['07:00'];
      if (jumlah == 2) _daftarJam = ['07:00', '19:00'];
      if (jumlah == 3) _daftarJam = ['07:00', '13:00', '19:00'];
    });
  }

  Future<void> _pilihJam(int index) async {
    final bagian = _daftarJam[index].split(':');
    final waktu = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(bagian[0]),
        minute: int.parse(bagian[1]),
      ),
    );
    if (waktu == null) return;
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');
    setState(() => _daftarJam[index] = '$jam:$menit');
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final jamUrut = _daftarJam.toSet().toList()..sort();
    final data = Obat(
      id: widget.obat?.id,
      nama: _nama.text.trim(),
      dosis: _dosis.text.trim(),
      jam: jamUrut.join(', '),
      catatan: _catatan.text.trim(),
    );
    final provider = context.read<ObatProvider>();
    if (widget.obat == null) {
      await provider.tambah(data);
    } else {
      await provider.ubah(data);
    }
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
      appBar: AppBar(
        title: Text(widget.obat == null ? 'Tambah Obat' : 'Ubah Obat'),
      ),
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
            const SizedBox(height: 24), TextFormField(
              controller: _dosis,
              decoration: const InputDecoration(labelText: 'Dosis, contoh: 1 tablet'),
              validator: _wajib,
            ),
            const SizedBox(height: 16),
            const Text('Berapa kali sehari?'),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1x')),
                ButtonSegment(value: 2, label: Text('2x')),
                ButtonSegment(value: 3, label: Text('3x')),
              ],
              selected: {_daftarJam.length},
              onSelectionChanged: (pilihan) => _pilihJumlah(pilihan.first),
            ),
            for (var i = 0; i < _daftarJam.length; i++)
              ListTile(
                title: Text('Minum ke-${i + 1}'),
                subtitle: Text(_daftarJam[i]),
                trailing: const Icon(Icons.access_time),
                onTap: () => _pilihJam(i),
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
