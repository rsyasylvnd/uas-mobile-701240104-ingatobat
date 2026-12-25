import 'package:flutter/foundation.dart';

import '../models/obat.dart';
import '../services/database_helper.dart';

class ObatProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Obat> daftar = [];
  bool sedangMemuat = false;
  String? pesanError;

  Future<void> muatData() async {
    sedangMemuat = true;
    pesanError = null;
    notifyListeners();

    try {
      daftar = await _db.ambilSemua();
    } catch (e) {
      pesanError = 'Gagal memuat data obat';
    }

    sedangMemuat = false;
    notifyListeners();
  }

  Future<void> tambah(Obat obat) async {
    await _db.tambah(obat);
    await muatData();
  }

  Future<void> ubah(Obat obat) async {
    await _db.ubah(obat);
    await muatData();
  }

  Future<void> hapus(int id) async {
    await _db.hapus(id);
    await muatData();
  }
}