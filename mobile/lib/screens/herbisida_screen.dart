import 'package:material_ui/material_ui.dart';

import '../herbisida.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class HerbisidaScreen extends StatefulWidget {
  const HerbisidaScreen({super.key});
  @override
  State<HerbisidaScreen> createState() => _HerbisidaScreenState();
}

class _HerbisidaScreenState extends State<HerbisidaScreen> {
  final _luas = TextEditingController(text: '1');
  final _ml = TextEditingController(text: '130');
  final _vol = TextEditingController(text: '400');
  final _tangki = TextEditingController(text: '20');
  String _satuan = 'ha';
  HasilHerbisida? _hasil;
  double _mlHasil = 0;

  @override
  void dispose() {
    _luas.dispose();
    _ml.dispose();
    _vol.dispose();
    _tangki.dispose();
    super.dispose();
  }

  void _hitung() {
    final ml = parseAngka(_ml.text) ?? 0;
    final h = hitungHerbisida(
      luas: parseAngka(_luas.text) ?? 0,
      meter: _satuan == 'm2',
      ml: ml,
      vol: parseAngka(_vol.text) ?? 0,
      tangki: parseAngka(_tangki.text) ?? 0,
    );
    if (h == null) {
      snack(context, 'Luas lahan dan kapasitas tangki harus lebih dari 0.');
      return;
    }
    setState(() {
      _hasil = h;
      _mlHasil = ml;
    });
  }

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);

    final form = Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const H2('Data semprot'),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Field('Luas lahan', AngkaField(controller: _luas))),
          const SizedBox(width: 12),
          Expanded(
            child: Field(
              'Satuan',
              SelectField<String>(
                value: _satuan,
                items: const [Opsi('ha', 'Hektare (ha)'), Opsi('m2', 'Meter persegi (m²)')],
                onChanged: (v) => setState(() => _satuan = v),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        Field('Herbisida per tangki (ml)', AngkaField(controller: _ml)),
        const SizedBox(height: 16),
        Field('Volume semprot (liter air per ha)', AngkaField(controller: _vol)),
        const SizedBox(height: 16),
        Field('Kapasitas tangki (liter)', AngkaField(controller: _tangki)),
        const SizedBox(height: 20),
        Btn('Hitung kebutuhan', expand: true, onPressed: _hitung),
        const SizedBox(height: 16),
        const Text(
          'Nilai awal: 130 ml per tangki 20 liter, volume semprot 400 liter per ha. Selalu ikuti dosis pada label kemasan dan gunakan alat pelindung diri.',
          style: TextStyle(color: C.mute, fontSize: 14),
        ),
      ]),
    );

    Widget baris(String k, String v) => Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x26FFFFFF)))),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: Text(k, style: const TextStyle(color: Color(0xFFDBE6FF)))),
            const SizedBox(width: 12),
            Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ]),
        );

    final h = _hasil;
    final hasil = h == null
        ? const HintBox('Isi data di samping, lalu pilih Hitung kebutuhan untuk melihat total herbisida, air, dan jumlah tangki.')
        : Container(
            padding: EdgeInsets.all(narrow ? 18 : 26),
            decoration: BoxDecoration(color: C.hero, borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('Herbisida yang dibutuhkan', style: TextStyle(color: Color(0xFFDBE6FF))),
              const SizedBox(height: 4),
              Text(
                h.totalMl < 1000 ? '${fmt(h.totalMl, 0)} ml' : '${fmt(h.totalMl / 1000)} liter',
                style: TextStyle(fontSize: narrow ? 37 : 45, fontWeight: FontWeight.w800, height: 1.1, color: const Color(0xFF8FF0E6)),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x40FFFFFF)))),
                child: Column(children: [
                  baris('Luas lahan', '${fmt(h.ha)} ha'),
                  baris('Total air semprot', '${fmt(h.air, 1)} liter'),
                  baris('Jumlah tangki', '${fmt(h.tepat, 1)} (dibulatkan ${h.bulat})'),
                  baris('Herbisida per tangki', '${fmt(_mlHasil, 0)} ml'),
                  baris('Setara dosis per ha', '${fmt(h.dosisHa)} liter'),
                ]),
              ),
            ]),
          );

    return Cols(kiri: form, kanan: hasil);
  }
}