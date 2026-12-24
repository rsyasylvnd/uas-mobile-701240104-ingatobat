class Obat {
  final int? id;
  final String nama;
  final String dosis;
  final String jam;
  final String catatan;

  Obat({
    this.id,
    required this.nama,
    required this.dosis,
    required this.jam,
    this.catatan = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'dosis': dosis,
      'jam': jam,
      'catatan': catatan,
    };
  }

  factory Obat.fromMap(Map<String, dynamic> map) {
    return Obat(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      dosis: map['dosis'] as String,
      jam: map['jam'] as String,
      catatan: map['catatan'] as String,
    );
  }
}