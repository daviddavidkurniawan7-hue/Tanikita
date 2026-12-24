/// Hitungan kalkulator herbisida (sama dengan HerbisidaController di PHP).
class HasilHerbisida {
  const HasilHerbisida({
    required this.ha,
    required this.air,
    required this.tepat,
    required this.bulat,
    required this.totalMl,
    required this.dosisHa,
  });
  final double ha;
  final double air;
  final double tepat;
  final int bulat;
  final double totalMl;
  final double dosisHa;
}

HasilHerbisida? hitungHerbisida({
  required double luas,
  required bool meter, // true = m², false = hektare
  required double ml, // ml herbisida per tangki
  required double vol, // liter air per ha
  required double tangki, // kapasitas tangki (liter)
}) {
  if (luas <= 0 || tangki <= 0) return null;
  final ha = meter ? luas / 10000 : luas;
  final air = ha * vol;
  final tepat = air / tangki;
  return HasilHerbisida(
    ha: ha,
    air: air,
    tepat: tepat,
    bulat: tepat.ceil(),
    totalMl: tepat * ml,
    dosisHa: vol / tangki * ml / 1000,
  );
}