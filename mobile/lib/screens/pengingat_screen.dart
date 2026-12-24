import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/penanaman.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tugas_tile.dart';

class PengingatScreen extends StatelessWidget {
  const PengingatScreen({super.key, required this.s});
  final AppState s;

  @override
  Widget build(BuildContext context) {
    final g = <String, List<Tugas>>{'Terlambat': [], 'Hari ini': [], '14 hari ke depan': [], 'Nanti': []};
    for (final t in s.belum) {
      final d = t.selisih;
      g[d < 0 ? 'Terlambat' : d == 0 ? 'Hari ini' : d <= 14 ? '14 hari ke depan' : 'Nanti']!.add(t);
    }
    final telat = g['Terlambat']!.length;
    final hari = g['Hari ini']!.length;
    final isi = g.entries.where((e) => e.value.isNotEmpty).toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (telat > 0 || hari > 0)
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(color: C.orgSoft, borderRadius: BorderRadius.circular(14)),
          child: Text.rich(TextSpan(style: const TextStyle(color: C.orgInk), children: [
            TextSpan(text: '$hari tugas hari ini, $telat terlambat.', style: const TextStyle(fontWeight: FontWeight.w800)),
            const TextSpan(text: ' Kerjakan yang terlambat lebih dulu.'),
          ])),
        ),
      Panel(
        child: isi.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Tidak ada pengingat. Semua tugas selesai, atau belum ada jadwal tanam.', style: TextStyle(color: C.mute)),
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var i = 0; i < isi.length; i++) ...[
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 26, bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(isi[i].key, style: const TextStyle(fontSize: 16.3, fontWeight: FontWeight.w800)),
                        const SizedBox(width: 10),
                        Text('${isi[i].value.length} tugas', style: const TextStyle(color: C.mute, fontSize: 13.8, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  TugasList(tugas: isi[i].value, s: s),
                ],
              ]),
      ),
    ]);
  }
}