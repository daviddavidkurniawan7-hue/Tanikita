import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/dashboard_screen.dart';
import 'screens/herbisida_screen.dart';
import 'screens/pengingat_screen.dart';
import 'screens/penanaman_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';

void main() {
  runApp(const TaniKitaApp());
}

class TaniKitaApp extends StatelessWidget {
  const TaniKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaniKita',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: C.blue).copyWith(onSurface: C.ink),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const Shell(),
    );
  }
}

/// Kerangka halaman: bar atas, menu, dan isi halaman yang aktif.
/// tab: 0 Dasbor, 1 Tanam, 2 Herbisida, 3 Pengingat (lonceng)
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final AppState s = AppState();
  int tab = 0;

  @override
  void initState() {
    super.initState();
    s.muat();
  }

  @override
  void dispose() {
    s.dispose();
    super.dispose();
  }

  void goTab(int t) {
    if (t == tab) return;
    setState(() => tab = t);
    if (t != 2) s.muat(senyap: true);
  }

  static const _judul = {1: 'Jadwal tanam', 2: 'Kalkulator herbisida', 3: 'Pengingat'};

  Widget _halaman() {
    if (tab == 2) return const HerbisidaScreen();
    if (!s.sudahMuat) {
      if (s.error != null) {
        return Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const H2('Gagal memuat data'),
            const SizedBox(height: 8),
            Text(s.error!, style: const TextStyle(color: C.mute)),
            const SizedBox(height: 16),
            Btn('Coba lagi', small: true, onPressed: () => s.muat()),
          ]),
        );
      }
      return const Padding(padding: EdgeInsets.symmetric(vertical: 80), child: Center(child: CircularProgressIndicator()));
    }
    return switch (tab) {
      0 => DashboardScreen(s: s, goTab: goTab),
      1 => PenanamanScreen(s: s),
      _ => PengingatScreen(s: s),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final narrow = isNarrow(context);
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Stack(children: [
              Column(children: [
                _TopBar(tab: tab, notif: s.notif, narrow: narrow, goTab: goTab),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => s.muat(senyap: true),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(narrow ? 14 : 20, narrow ? 18 : 26, narrow ? 14 : 20, narrow ? 100 : 80),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1040),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            if (tab != 0)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: Text(
                                  _judul[tab] ?? '',
                                  style: TextStyle(fontSize: narrow ? 26 : 32, fontWeight: FontWeight.w800, letterSpacing: -0.5, height: 1.15),
                                ),
                              ),
                            if (s.error != null && s.sudahMuat && tab != 2)
                              Container(
                                margin: const EdgeInsets.only(bottom: 20),
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                decoration: BoxDecoration(color: C.orgSoft, borderRadius: BorderRadius.circular(14)),
                                child: Text(s.error!, style: const TextStyle(color: C.orgInk, fontWeight: FontWeight.w700)),
                              ),
                            _halaman(),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
              if (narrow)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: C.line),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Color(0x2E13203A), blurRadius: 30, offset: Offset(0, 10))],
                    ),
                    child: Row(children: [
                      Expanded(child: _NavItem('Dasbor', tab == 0, () => goTab(0), center: true)),
                      Expanded(child: _NavItem('Tanam', tab == 1, () => goTab(1), center: true)),
                      Expanded(child: _NavItem('Herbisida', tab == 2, () => goTab(2), center: true)),
                    ]),
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.tab, required this.notif, required this.narrow, required this.goTab});
  final int tab;
  final int notif;
  final bool narrow;
  final void Function(int) goTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: C.line))),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: narrow ? 14 : 20, vertical: narrow ? 7 : 11),
            child: Row(children: [
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => goTab(0),
                child: Row(children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: C.blue, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.grass, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Text('TaniKita', style: TextStyle(fontSize: 20.8, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                ]),
              ),
              const Spacer(),
              if (!narrow) ...[
                _NavItem('Dasbor', tab == 0, () => goTab(0)),
                _NavItem('Tanam', tab == 1, () => goTab(1)),
                _NavItem('Herbisida', tab == 2, () => goTab(2)),
                const SizedBox(width: 18),
              ],
              _Lonceng(aktif: tab == 3, notif: notif, onTap: () => goTab(3)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(this.label, this.aktif, this.onTap, {this.center = false});
  final String label;
  final bool aktif;
  final VoidCallback onTap;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: aktif ? C.blueSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: center ? 4 : 15, vertical: center ? 11 : 9),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: center ? 14 : 15.2,
              fontWeight: FontWeight.w700,
              color: aktif ? C.blueDk : C.mute,
            ),
          ),
        ),
      ),
    );
  }
}

class _Lonceng extends StatelessWidget {
  const _Lonceng({required this.aktif, required this.notif, required this.onTap});
  final bool aktif;
  final int notif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Pengingat: $notif tugas hari ini atau terlambat',
      child: Stack(clipBehavior: Clip.none, children: [
        Material(
          color: aktif ? C.blueSoft : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: aktif ? C.blueSoft : C.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.notifications_none, size: 22, color: aktif ? C.blueDk : C.ink),
            ),
          ),
        ),
        if (notif > 0)
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.org,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                notif > 9 ? '9+' : '$notif',
                style: const TextStyle(color: Colors.white, fontSize: 11.8, fontWeight: FontWeight.w700, height: 1.1),
              ),
            ),
          ),
      ]),
    );
  }
}