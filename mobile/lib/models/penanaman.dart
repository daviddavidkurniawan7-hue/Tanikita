int _i(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
double _d(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
DateTime _tgl(dynamic v) {
  final p = '$v'.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

class Tanaman {
  const Tanaman({required this.id, required this.nama, required this.umurHari});
  final int id;
  final String nama;
  final int umurHari;

  factory Tanaman.fromJson(Map<String, dynamic> j) =>
      Tanaman(id: _i(j['Id']), nama: '${j['Nama']}', umurHari: _i(j['UmurHari']));
}

class Tugas {
  const Tugas({
    required this.id,
    required this.jenis,
    required this.label,
    required this.tanggal,
    required this.selesai,
    this.lahan,
  });
  final int id;
  final String jenis; // pupuk | pestisida | panen
  final String label;
  final DateTime tanggal;
  final bool selesai;
  final String? lahan;

  /// Selisih hari dari hari ini (negatif = terlambat).
  int get selisih {
    final n = DateTime.now();
    final hariIni = DateTime.utc(n.year, n.month, n.day);
    return DateTime.utc(tanggal.year, tanggal.month, tanggal.day).difference(hariIni).inDays;
  }

  factory Tugas.fromJson(Map<String, dynamic> j) => Tugas(
        id: _i(j['Id']),
        jenis: '${j['Jenis']}',
        label: '${j['Label']}',
        tanggal: _tgl(j['Tanggal']),
        selesai: _i(j['Selesai']) == 1,
        lahan: j['Lahan']?.toString(),
      );
}

class Penanaman {
  const Penanaman({
    required this.id,
    required this.lahan,
    required this.nama,
    required this.tanggalTanam,
    required this.luasHa,
    required this.tugas,
  });
  final int id;
  final String lahan;
  final String nama; // nama tanaman
  final DateTime tanggalTanam;
  final double luasHa;
  final List<Tugas> tugas;

  int get total => tugas.length;
  int get selesai => tugas.where((t) => t.selesai).length;
  int get persen => total == 0 ? 0 : selesai * 100 ~/ total;
  Tugas? get berikut {
    for (final t in tugas) {
      if (!t.selesai) return t;
    }
    return null;
  }

  factory Penanaman.fromJson(Map<String, dynamic> j) => Penanaman(
        id: _i(j['Id']),
        lahan: '${j['Lahan']}',
        nama: '${j['Nama']}',
        tanggalTanam: _tgl(j['TanggalTanam']),
        luasHa: _d(j['LuasHa']),
        tugas: ((j['tugas'] ?? []) as List)
            .map((e) => Tugas.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}