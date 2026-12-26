import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/obat.dart';
import '../models/riwayat.dart';

class DatabaseHelper {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _bukaDatabase();
    return _db!;
  }

  Future<Database> _bukaDatabase() async {
    final lokasi = join(await getDatabasesPath(), 'ingatobat.db');
    return openDatabase(
      lokasi,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE obat (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            dosis TEXT NOT NULL,
            jam TEXT NOT NULL,
            catatan TEXT
          )
        ''');
        await _buatTabelRiwayat(db);
      },
      onUpgrade: (db, lama, baru) async {
        if (lama < 2) await _buatTabelRiwayat(db);
      },
    );
  }

  Future<void> _buatTabelRiwayat(Database db) async {
    await db.execute('''
      CREATE TABLE riwayat (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        namaObat TEXT NOT NULL,
        dosis TEXT NOT NULL,
        jadwal TEXT NOT NULL,
        waktu TEXT NOT NULL
      )
    ''');
  }

  Future<int> tambah(Obat obat) async {
    final db = await database;
    return db.insert('obat', obat.toMap());
  }

  Future<List<Obat>> ambilSemua() async {
    final db = await database;
    final hasil = await db.query('obat', orderBy: 'jam');
    return hasil.map(Obat.fromMap).toList();
  }

  Future<int> ubah(Obat obat) async {
    final db = await database;
    return db.update('obat', obat.toMap(), where: 'id = ?', whereArgs: [obat.id]);
  }

  Future<int> hapus(int id) async {
    final db = await database;
    return db.delete('obat', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> tambahRiwayat(Riwayat riwayat) async {
    final db = await database;
    return db.insert('riwayat', riwayat.toMap());
  }

  Future<List<Riwayat>> ambilRiwayat() async {
    final db = await database;
    final hasil = await db.query('riwayat', orderBy: 'waktu DESC');
    return hasil.map(Riwayat.fromMap).toList();
  }
}