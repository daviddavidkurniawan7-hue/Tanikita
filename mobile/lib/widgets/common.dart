import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

bool isNarrow(BuildContext c) => MediaQuery.sizeOf(c).width < 760;

void snack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

/// Kartu putih berbingkai (.panel di CSS).
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isNarrow(context) ? 18 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: C.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }
}

class H2 extends StatelessWidget {
  const H2(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontSize: 18.4, fontWeight: FontWeight.w800, letterSpacing: -0.2));
}

/// Label kecil berwarna (.chip di CSS).
class Pill extends StatelessWidget {
  const Pill(this.text, this.bg, this.fg, {super.key});
  final String text;
  final Color bg;
  final Color fg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(7)),
        child: Text(text, style: TextStyle(fontSize: 12.8, fontWeight: FontWeight.w800, color: fg)),
      );
}

class Btn extends StatelessWidget {
  const Btn(this.label, {super.key, this.onPressed, this.alt = false, this.danger = false, this.small = false, this.expand = false});
  final String label;
  final VoidCallback? onPressed;
  final bool alt;
  final bool danger;
  final bool small;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final bg = danger ? C.orgSoft : alt ? C.blueSoft : C.blue;
    final fg = danger ? C.orgInk : alt ? C.blueDk : Colors.white;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        minimumSize: Size(expand ? double.infinity : 0, small ? 38 : 48),
        padding: EdgeInsets.symmetric(horizontal: small ? 15 : 24, vertical: small ? 7 : 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(small ? 10 : 12)),
        textStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: small ? 14.4 : 16),
      ),
      child: Text(label),
    );
  }
}

/// Label di atas kolom isian.
class Field extends StatelessWidget {
  const Field(this.label, this.child, {super.key});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14.4, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          child,
        ],
      );
}

InputDecoration deco({String? hint}) {
  OutlineInputBorder b(Color c) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c, width: 1.5));
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
    border: b(C.line2),
    enabledBorder: b(C.line2),
    focusedBorder: b(C.blue),
  );
}

class AngkaField extends StatelessWidget {
  const AngkaField({super.key, required this.controller});
  final TextEditingController controller;
  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        decoration: deco(),
      );
}

class _Boks extends StatelessWidget {
  const _Boks({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: C.line2, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: child,
      );
}

class Opsi<T> {
  const Opsi(this.value, this.label);
  final T value;
  final String label;
}

/// Pilihan (pengganti <select>).
class SelectField<T> extends StatelessWidget {
  const SelectField({super.key, required this.value, required this.items, required this.onChanged});
  final T? value;
  final List<Opsi<T>> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final aktif = items.where((o) => o.value == value).toList();
    final teks = aktif.isNotEmpty ? aktif.first.label : '';
    return PopupMenuButton<T>(
      onSelected: onChanged,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [for (final o in items) PopupMenuItem<T>(value: o.value, child: Text(o.label))],
      child: _Boks(
        child: Row(children: [
          Expanded(child: Text(teks, maxLines: 1, overflow: TextOverflow.ellipsis)),
          const Icon(Icons.expand_more, color: C.mute),
        ]),
      ),
    );
  }
}

/// Kolom tanggal (pengganti <input type="date">).
class DateField extends StatelessWidget {
  const DateField({super.key, required this.value, required this.onChanged});
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  String _teks() => '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (d != null) onChanged(d);
        },
        child: _Boks(
          child: Row(children: [
            Expanded(child: Text(_teks())),
            const Icon(Icons.calendar_today_outlined, size: 20, color: C.mute),
          ]),
        ),
      );
}

class ProgressBar extends StatelessWidget {
  const ProgressBar(this.persen, {super.key});
  final int persen;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: LinearProgressIndicator(
          value: persen / 100,
          minHeight: 9,
          backgroundColor: C.grnSoft,
          valueColor: const AlwaysStoppedAnimation<Color>(C.grn),
        ),
      );
}

/// Dua kolom (formulir 350px + isi) di layar lebar, bertumpuk di layar sempit.
class Cols extends StatelessWidget {
  const Cols({super.key, required this.kiri, required this.kanan});
  final Widget kiri;
  final Widget kanan;
  @override
  Widget build(BuildContext context) {
    if (isNarrow(context)) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [kiri, const SizedBox(height: 22), kanan]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 350, child: kiri),
      const SizedBox(width: 22),
      Expanded(child: kanan),
    ]);
  }
}

class HintBox extends StatelessWidget {
  const HintBox(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(border: Border.all(color: C.line2, width: 2), borderRadius: BorderRadius.circular(18)),
        child: Text(text, style: const TextStyle(color: C.mute)),
      );
}