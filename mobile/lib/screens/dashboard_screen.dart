import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/penanaman.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/tugas_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.s, required this.goTab});
  final AppState s;
  final void Function(int) goTab;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final r = narrow ? 16.0 : 20.0;
    final sisi = narrow ? 20.0 : 30.0;

    final kartu = [
      _Sum('${s.lahan}', 'Lahan tertanam', C.blue, false),
      _Sum('${s.tugasHariIni}', 'Tugas hari ini', C.teal, false),
      _Sum('${s.tugasTelat}', 'Tugas terlambat', C.org, s.tugasTelat > 0),
      _Sum(s.hariKePanen, 'Hari menuju panen', C.grn, false),
    ];
    Widget barisKartu() {
      if (!narrow) {
        return Row(children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const SizedBox(width: 14),
            Expanded(child: kartu[i]),
          ],
        ]);
      }
      return Column(children: [
        Row(children: [Expanded(child: kartu[0]), const SizedBox(width: 14), Expanded(child: kartu[1])]),
        const SizedBox(height: 14),
        Row(children: [Expanded(child: kartu[2]), const SizedBox(width: 14), Expanded(child: kartu[3])]),
      ]);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // Banner biru
      Container(
        padding: EdgeInsets.fromLTRB(sisi, narrow ? 24 : 32, sisi, narrow ? 26 : 30),
        decoration: BoxDecoration(color: C.hero, borderRadius: BorderRadius.vertical(top: Radius.circular(r))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            hariIni(),
            style: TextStyle(color: Colors.white, fontSize: narrow ? 26 : 38, fontWeight: FontWeight.w800, height: 1.15),
          ),
          const SizedBox(height: 6),
          Text(
            '${s.tugasHariIni} tugas hari ini, ${s.tugasTelat} terlambat.',
            style: const TextStyle(color: Color(0xFFDBE6FF), fontSize: 16.8),
          ),
        ]),
      ),
      // Kartu ringkasan yang menimpa bagian bawah banner
      Stack(clipBehavior: Clip.none, children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: narrow ? 46 : 52,
          child: DecoratedBox(
            decoration: BoxDecoration(color: C.hero, borderRadius: BorderRadius.vertical(bottom: Radius.circular(r))),
          ),
        ),
        Padding(padding: EdgeInsets.symmetric(horizontal: narrow ? 10 : 18), child: barisKartu()),
      ]),
      const SizedBox(height: 26),
      if (s.penanaman.isNotEmpty) ...[
        _Carousel(data: s.penanaman),
        const SizedBox(height: 26),
      ],
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const H2('Tugas terdekat'),
          const SizedBox(height: 14),
          if (s.terdekat.isEmpty)
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              const Text('Belum ada tugas. ', style: TextStyle(color: C.mute)),
              TextButton(onPressed: () => goTab(1), child: const Text('Buat jadwal tanam pertama')),
              const Text(' dan pengingat akan muncul di sini.', style: TextStyle(color: C.mute)),
            ])
          else ...[
            TugasList(tugas: s.terdekat, s: s),
            const SizedBox(height: 16),
            Btn('Lihat semua pengingat', alt: true, small: true, onPressed: () => goTab(3)),
          ],
        ]),
      ),
    ]);
  }
}

class _Sum extends StatelessWidget {
  const _Sum(this.nilai, this.label, this.warna, this.warn);
  final String nilai;
  final String label;
  final Color warna;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: C.line),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x1213203A), blurRadius: 20, offset: Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(nilai, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, height: 1.15, color: warn ? C.orgInk : C.ink)),
        const SizedBox(height: 2),
        Row(children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: warna, shape: BoxShape.circle)),
          const SizedBox(width: 7),
          Expanded(child: Text(label, style: const TextStyle(color: C.mute, fontSize: 14.4, fontWeight: FontWeight.w600))),
        ]),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Lahan saya

class _Carousel extends StatefulWidget {
  const _Carousel({required this.data});
  final List<Penanaman> data;
  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  PageController? _ctrl;
  double _fraksi = 0;
  int _hal = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final w = MediaQuery.sizeOf(context).width;
    final tersedia = (w > 1040 ? 1040.0 : w) - (w < 760 ? 28 : 40);
    final lebar = tersedia * 0.84 < 320 ? tersedia * 0.84 : 320.0;
    final f = lebar / tersedia;
    if (_ctrl == null || (f - _fraksi).abs() > 0.001) {
      final lama = _ctrl;
      if (lama != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => lama.dispose());
      }
      _fraksi = f;
      _ctrl = PageController(viewportFraction: f);
      _hal = 0;
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  void _geser(int arah) {
    final tujuan = (_hal + arah).clamp(0, widget.data.length - 1).toInt();
    _ctrl?.animateToPage(tujuan, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.data.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(child: H2('Lahan saya')),
        _Panah(Icons.chevron_left, 'Sebelumnya', () => _geser(-1)),
        const SizedBox(width: 8),
        _Panah(Icons.chevron_right, 'Berikutnya', () => _geser(1)),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 230,
        child: PageView.builder(
          controller: _ctrl,
          padEnds: false,
          itemCount: n,
          onPageChanged: (i) => setState(() => _hal = i),
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.only(right: 14),
            child: _Slide(p: widget.data[i], i: i),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < n; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _hal ? 20 : 7,
            height: 7,
            decoration: BoxDecoration(color: i == _hal ? C.blue : C.line2, borderRadius: BorderRadius.circular(4)),
          ),
      ]),
    ]);
  }
}

class _Panah extends StatelessWidget {
  const _Panah(this.ikon, this.tip, this.onTap);
  final IconData ikon;
  final String tip;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tooltip(
        message: tip,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(border: Border.all(color: C.line2), borderRadius: BorderRadius.circular(12)),
            child: Icon(ikon, size: 20),
          ),
        ),
      );
}

class _Slide extends StatelessWidget {
  const _Slide({required this.p, required this.i});
  final Penanaman p;
  final int i;

  @override
  Widget build(BuildContext context) {
    const warna = [
      (C.blueDk, C.blueSoft),
      (C.grnDk, C.grnSoft),
      (C.tealInk, C.tealSoft),
      (C.orgInk, C.orgSoft),
    ];
    final (c, cs) = warna[i % 4];
    final nx = p.berikut;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: C.line), borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Pill(p.nama, cs, c),
        const SizedBox(height: 10),
        Text(p.lahan, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18.4, fontWeight: FontWeight.w800)),
        Text('${luasStr(p.luasHa)} ha, ditanam ${tgl(p.tanggalTanam)}',
            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.mute)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: ProgressBar(p.persen)),
          const SizedBox(width: 12),
          Text('${p.selesai}/${p.total}', style: const TextStyle(color: C.mute, fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(color: C.row, borderRadius: BorderRadius.circular(10)),
          child: nx != null
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nx.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  Text(tgl(nx.tanggal), style: const TextStyle(color: C.mute, fontSize: 14)),
                ])
              : const Text('Semua tugas selesai', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        ),
      ]),
    );
  }
}