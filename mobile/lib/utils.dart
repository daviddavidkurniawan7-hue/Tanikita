import 'package:intl/intl.dart';

const _bln = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
const _blnPanjang = ['', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

/// 13 Des 2026
String tgl(DateTime d) => '${d.day} ${_bln[d.month]} ${d.year}';

/// Minggu, 13 Desember 2026
String hariIni() {
  final n = DateTime.now();
  return '${_hari[n.weekday - 1]}, ${n.day} ${_blnPanjang[n.month]} ${n.year}';
}

/// 2026-12-13 (format yang dibaca MySQL)
String iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Angka gaya Indonesia: 1.234,56
String fmt(num n, [int digits = 2]) =>
    NumberFormat.decimalPatternDigits(locale: 'id_ID', decimalDigits: digits).format(n);

String luasStr(double v) => v == v.truncateToDouble() ? v.toInt().toString() : v.toString();

double? parseAngka(String s) => double.tryParse(s.trim().replaceAll(',', '.'));