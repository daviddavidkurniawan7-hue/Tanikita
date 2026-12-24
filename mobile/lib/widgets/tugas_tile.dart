import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/penanaman.dart';
import '../theme.dart';
import '../utils.dart';
import 'common.dart';

class TugasTile extends StatelessWidget {
  const TugasTile({super.key, required this.t, required this.onToggle});
  final Tugas t;
  final VoidCallback onToggle;

  Widget _chip() {
    if (t.selesai) return const Pill('Selesai', C.grnSoft, C.grnDk);
    final d = t.selisih;
    if (d < 0) return Pill('Terlambat ${-d} hari', C.orgSoft, C.orgInk);
    if (d == 0) return const Pill('Hari ini', C.tealSoft, C.tealInk);
    return Pill('$d hari lagi', C.blueSoft, C.blueDk);
  }

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final (bg, fg, ikon) = switch (t.jenis) {
      'pestisida' => (C.orgSoft, C.orgInk, Icons.water_drop_outlined),
      'panen' => (C.grnSoft, C.grnDk, Icons.grass),
      _ => (C.tealSoft, C.tealInk, Icons.eco_outlined),
    };
    const nama = {'pupuk': 'Pupuk', 'pestisida': 'Pestisida', 'panen': 'Panen'};
    final jenis = nama[t.jenis] ?? '';
    final sub = '${jenis.isNotEmpty ? '$jenis, ' : ''}${tgl(t.tanggal)}${t.lahan != null ? ', ${t.lahan}' : ''}';

    final teks = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.label,
          style: TextStyle(
            fontWeight: t.selesai ? FontWeight.w600 : FontWeight.w800,
            color: t.selesai ? C.mute : C.ink,
            decoration: t.selesai ? TextDecoration.lineThrough : TextDecoration.none,
            height: 1.3,
          ),
        ),
        Text(sub, style: const TextStyle(color: C.mute, fontSize: 14)),
        if (narrow) ...[const SizedBox(height: 8), _chip()],
      ],
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(color: C.row, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: t.selesai,
            onChanged: (_) => onToggle(),
            activeColor: C.blue,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
          child: Icon(ikon, color: fg, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(child: teks),
        if (!narrow) ...[const SizedBox(width: 12), _chip()],
      ]),
    );
  }
}

/// Daftar tugas dengan centang yang langsung menyimpan ke server.
class TugasList extends StatelessWidget {
  const TugasList({super.key, required this.tugas, required this.s});
  final List<Tugas> tugas;
  final AppState s;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      for (var i = 0; i < tugas.length; i++)
        Padding(
          padding: EdgeInsets.only(bottom: i == tugas.length - 1 ? 0 : 8),
          child: TugasTile(
            t: tugas[i],
            onToggle: () async {
              final err = await s.toggle(tugas[i].id);
              if (err != null && context.mounted) snack(context, err);
            },
          ),
        ),
    ]);
  }
}