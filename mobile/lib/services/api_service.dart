import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/penanaman.dart';
import '../utils.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ApiService {
  static const _batas = Duration(seconds: 10);

  Uri _u(String r) => Uri.parse('$baseUrl?r=$r');

  Future<dynamic> _get(String r) async {
    final res = await http.get(_u(r)).timeout(_batas);
    return _baca(res);
  }

  Future<dynamic> _post(String r, Map<String, dynamic> body) async {
    final res = await http
        .post(_u(r), headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
        .timeout(_batas);
    return _baca(res);
  }

  dynamic _baca(http.Response res) {
    dynamic data;
    try {
      data = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      throw ApiException('Respons server bukan JSON. Pastikan api.php sudah ada di folder tanikitauas.');
    }
    if (res.statusCode >= 400) {
      throw ApiException(data is Map && data['error'] != null ? '${data['error']}' : 'Server error ${res.statusCode}');
    }
    return data;
  }

  List<Map<String, dynamic>> _daftar(dynamic data) =>
      (data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();

  Future<List<Tanaman>> tanaman() async => _daftar(await _get('tanaman')).map(Tanaman.fromJson).toList();

  Future<List<Penanaman>> penanaman() async => _daftar(await _get('penanaman')).map(Penanaman.fromJson).toList();

  Future<List<Tugas>> tugasBelum() async => _daftar(await _get('tugas')).map(Tugas.fromJson).toList();

  Future<void> tambahPenanaman({
    required String lahan,
    required int tanamanId,
    required DateTime tanggal,
    required double luas,
  }) =>
      _post('penanaman_tambah', {'lahan': lahan, 'tanaman': tanamanId, 'tanggal': iso(tanggal), 'luas': luas});

  Future<void> hapusPenanaman(int id) => _post('penanaman_hapus', {'id': id});

  Future<void> toggleTugas(int id) => _post('tugas_toggle', {'id': id});
}