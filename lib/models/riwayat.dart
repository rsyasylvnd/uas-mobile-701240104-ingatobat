class Riwayat {
  final int? id;
  final String namaObat;
  final String dosis;
  final String jadwal;
  final String waktu;

  Riwayat({
    this.id,
    required this.namaObat,
    required this.dosis,
    required this.jadwal,
    required this.waktu,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'namaObat': namaObat,
      'dosis': dosis,
      'jadwal': jadwal,
      'waktu': waktu,
    };
  }

  factory Riwayat.fromMap(Map<String, dynamic> map) {
    return Riwayat(
      id: map['id'] as int?,
      namaObat: map['namaObat'] as String,
      dosis: map['dosis'] as String,
      jadwal: map['jadwal'] as String,
      waktu: map['waktu'] as String,
    );
  }
}