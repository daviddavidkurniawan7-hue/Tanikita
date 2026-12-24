import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/penanaman.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/tugas_tile.dart';

class PenanamanScreen extends StatefulWidget {
  const PenanamanScreen({super.key, required this.s});
  final AppState s;
  @override
  State<PenanamanScreen> createState() => _PenanamanScreenState();
}

class _PenanamanScreenState extends State<PenanamanScreen> {
  final _lahan = TextEditingController();
  final _luas = TextEditingController(text: '1');
  int? _tanamanId;
  DateTime _tanggal = DateTime.now();
  bool _kirim = false;

  @override
  void dispose() {
    _lahan.dispose();
    _luas.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final s = widget.s;
    final tid = _tanamanId ?? (s.tanaman.isNotEmpty ? s.tanaman.first.id : null);
    final luas = parseAngka(_luas.text) ?? 0;
    if (_lahan.text.trim().isEmpty || tid == null || luas <= 0) {
      snack(context, 'Lengkapi nama lahan, tanaman, dan luas lahan.');
      return;
    }
    setState(() => _kirim = true);
    final err = await s.tambah(lahan: _lahan.text.trim(), tanamanId: tid, tanggal: _tanggal, luas: luas);
    if (!mounted) return;
    setState(() => _kirim = false);
    if (err != null) {
      snack(context, err);
    } else {
      _lahan.clear();
      _luas.text = '1';
      snack(context, 'Jadwal tanam tersimpan.');
    }
  }

  Future<void> _hapus(Penanaman p) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus lahan'),
        content: const Text('Hapus lahan ini beserta jadwalnya?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ya != true) return;
    final err = await widget.s.hapus(p.id);
    if (err != null && mounted) snack(context, err);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final tid = _tanamanId ?? (s.tanaman.isNotEmpty ? s.tanaman.first.id : null);

    final form = Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const H2('Tambah lahan'),
        const SizedBox(height: 14),
        Field(
          'Nama lahan',
          TextField(
            controller: _lahan,
            inputFormatters: [LengthLimitingTextInputFormatter(40)],
            decoration: deco(hint: 'Contoh: Sawah Blok A'),
          ),
        ),
        const SizedBox(height: 16),
        Field(
          'Tanaman',
          SelectField<int>(
            value: tid,
            items: [for (final x in s.tanaman) Opsi(x.id, '${x.nama} (±${x.umurHari} hari)')],
            onChanged: (v) => setState(() => _tanamanId = v),
          ),
        ),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Field('Tanggal tanam', DateField(value: _tanggal, onChanged: (d) => setState(() => _tanggal = d)))),
          const SizedBox(width: 12),
          Expanded(child: Field('Luas (ha)', AngkaField(controller: _luas))),
        ]),
        const SizedBox(height: 20),
        Btn(_kirim ? 'Menyimpan...' : 'Simpan dan buat jadwal', expand: true, onPressed: _kirim ? null : _simpan),
        const SizedBox(height: 16),
        const Text(
          'Jadwal pupuk, pestisida, dan panen dibuat otomatis. Pestisida dihentikan 10 hari sebelum panen.',
          style: TextStyle(color: C.mute, fontSize: 14),
        ),
      ]),
    );

    final daftar = s.penanaman.isEmpty
        ? const HintBox('Belum ada lahan. Isi formulir di samping, lalu jadwal pupuk, pestisida, dan panen akan dibuat otomatis.')
        : Column(children: [
            for (final p in s.penanaman)
              Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          H2(p.lahan),
                          const SizedBox(height: 2),
                          Text('${p.nama}, ${luasStr(p.luasHa)} ha, ditanam ${tgl(p.tanggalTanam)}',
                              style: const TextStyle(color: C.mute)),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      Btn('Hapus', danger: true, small: true, onPressed: () => _hapus(p)),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: ProgressBar(p.persen)),
                      const SizedBox(width: 12),
                      Text('${p.selesai} dari ${p.total} selesai',
                          style: const TextStyle(color: C.mute, fontSize: 14, fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 14),
                    TugasList(tugas: p.tugas, s: s),
                  ]),
                ),
              ),
          ]);

    return Cols(kiri: form, kanan: daftar);
  }
}