import 'package:flutter/foundation.dart';

import 'models/penanaman.dart';
import 'services/api_service.dart';
import 'config.dart';

class AppState extends ChangeNotifier {
  final ApiService api = ApiService();

  List<Tanaman> tanaman = [];
  List<Penanaman> penanaman = [];
  List<Tugas> belum = []; // tugas yang belum selesai, urut tanggal
  bool loading = false;
  bool sudahMuat = false;
  String? error;
  bool _mati = false;

  @override
  void dispose() {
    _mati = true;
    super.dispose();
  }

  void _kabari() {
    if (!_mati) notifyListeners();
  }

  String _pesan(Object e) => e is ApiException
      ? e.message
      : 'Tidak bisa terhubung ke server. Pastikan MAMP berjalan dan alamat API benar ($baseUrl).';

  Future<void> muat({bool senyap = false}) async {
    if (!senyap) {
      loading = true;
      error = null;
      _kabari();
    }
    try {
      final h = await Future.wait<dynamic>([api.tanaman(), api.penanaman(), api.tugasBelum()]);
      tanaman = h[0] as List<Tanaman>;
      penanaman = h[1] as List<Penanaman>;
      belum = h[2] as List<Tugas>;
      sudahMuat = true;
      error = null;
    } catch (e) {
      error = _pesan(e);
    }
    loading = false;
    _kabari();
  }

  // ---- ringkasan dasbor ----
  int get lahan => penanaman.length;
  int get tugasHariIni => belum.where((t) => t.selisih == 0).length;
  int get tugasTelat => belum.where((t) => t.selisih < 0).length;
  int get notif => belum.where((t) => t.selisih <= 0).length;
  List<Tugas> get terdekat => belum.take(5).toList();
  String get hariKePanen {
    for (final t in belum) {
      if (t.jenis == 'panen') return (t.selisih < 0 ? 0 : t.selisih).toString();
    }
    return '–';
  }

  // ---- aksi: mengembalikan pesan error, atau null jika berhasil ----
  Future<String?> _aksi(Future<void> Function() f) async {
    try {
      await f();
      await muat(senyap: true);
      return null;
    } catch (e) {
      return _pesan(e);
    }
  }

  Future<String?> tambah({
    required String lahan,
    required int tanamanId,
    required DateTime tanggal,
    required double luas,
  }) =>
      _aksi(() => api.tambahPenanaman(lahan: lahan, tanamanId: tanamanId, tanggal: tanggal, luas: luas));

  Future<String?> hapus(int id) => _aksi(() => api.hapusPenanaman(id));

  Future<String?> toggle(int id) => _aksi(() => api.toggleTugas(id));
}