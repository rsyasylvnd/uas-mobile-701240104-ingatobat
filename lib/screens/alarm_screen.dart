import 'package:flutter/material.dart';

import '../models/obat.dart';

class AlarmScreen extends StatelessWidget {
  final Obat obat;
  final String jam;

  const AlarmScreen({super.key, required this.obat, required this.jam});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black54,
        body: Center(
          child: AlertDialog(
            icon: const Icon(Icons.alarm, size: 48),
            title: Text('Pengingat minum ${obat.nama}'),
            content: Text(
              '${obat.dosis}, jadwal $jam',
              textAlign: TextAlign.center,
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context, 'tunda'),
                child: const Text('Tunda 5 menit'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, 'oke'),
                child: const Text('Oke'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}