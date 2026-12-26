import 'package:flutter/foundation.dart';

import '../models/obat.dart';
import '../models/riwayat.dart';
import '../services/database_helper.dart';
import '../services/notifikasi_service.dart';

class ObatProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Obat> daftar = [];
  List<Riwayat> riwayat = [];
  bool sedangMemuat = false;
  String? pesanError;

  Future<void> muatData() async {
    sedangMemuat = true;
    pesanError = null;
    notifyListeners();

    try {
      daftar = await _db.ambilSemua();
      riwayat = await _db.ambilRiwayat();
    } catch (e) {
      pesanError = 'Gagal memuat data obat';
    }

    sedangMemuat = false;
    notifyListeners();

    if (pesanError == null) {
      try {
        await NotifikasiService.jadwalkanSemua(daftar);
      } catch (e) {
        debugPrint('Gagal menjadwalkan pengingat: $e');
      }
    }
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

  bool sudahDiminum(Obat obat, String jadwal) {
    final hariIni = DateTime.now().toIso8601String().substring(0, 10);
    return riwayat.any((r) =>
        r.namaObat == obat.nama &&
        r.jadwal == jadwal &&
        r.waktu.startsWith(hariIni));
  }

  Future<void> catatMinum(Obat obat, String jadwal) async {
    await _db.tambahRiwayat(
      Riwayat(
        namaObat: obat.nama,
        dosis: obat.dosis,
        jadwal: jadwal,
        waktu: DateTime.now().toIso8601String(),
      ),
    );
    riwayat = await _db.ambilRiwayat();
    notifyListeners();
  }
}