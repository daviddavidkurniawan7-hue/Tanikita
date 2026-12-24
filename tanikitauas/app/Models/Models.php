<?php
class Tanaman {
  static function all() { return DB::all('SELECT * FROM Tanaman ORDER BY Id'); }
  static function find($id) { return DB::all('SELECT * FROM Tanaman WHERE Id=?', [$id])[0] ?? null; }
}
class Penanaman {
  static function all() {
    $p = DB::all('SELECT p.*, t.Nama, t.Emoji FROM Penanaman p JOIN Tanaman t ON t.Id=p.TanamanId ORDER BY p.TanggalTanam DESC, p.Id DESC');
    foreach ($p as &$r) $r['tugas'] = DB::all('SELECT * FROM JadwalTugas WHERE PenanamanId=? ORDER BY Tanggal, Id', [$r['Id']]);
    return $p;
  }
  static function buat($lahan, $tid, $tgl, $luas) {
    $t = Tanaman::find($tid);
    if (!$t || trim($lahan) === '' || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $tgl) || $luas <= 0) return;
    $pdo = DB::pdo(); $pdo->beginTransaction();
    DB::run('INSERT INTO Penanaman (Lahan,TanamanId,TanggalTanam,LuasHa) VALUES (?,?,?,?)', [trim($lahan), $tid, $tgl, $luas]);
    $id = $pdo->lastInsertId(); $d = (int)$t['UmurHari'];
    $add = function ($h, $j, $l) use ($id, $tgl) {
      DB::run('INSERT INTO JadwalTugas (PenanamanId,Jenis,Label,Tanggal,Selesai) VALUES (?,?,?,?,0)', [$id, $j, $l, date('Y-m-d', strtotime("$tgl +$h days"))]);
    };
    foreach ([[7, 'Pupuk dasar (NPK)'], [25, 'Pupuk susulan I (Urea)'], [45, 'Pupuk susulan II (NPK/KCl)']] as [$h, $l]) if ($h < $d - 10) $add($h, 'pupuk', $l);
    for ($h = 14; $h < $d - 10; $h += 14) $add($h, 'pestisida', 'Semprot pestisida/fungisida');
    $add($d, 'panen', 'Panen ' . $t['Nama']);
    $pdo->commit();
  }
  static function hapus($id) { DB::run('DELETE FROM Penanaman WHERE Id=?', [$id]); }
}
class Tugas {
  static function belum() { return DB::all('SELECT j.*, p.Lahan FROM JadwalTugas j JOIN Penanaman p ON p.Id=j.PenanamanId WHERE j.Selesai=0 ORDER BY j.Tanggal, j.Id'); }
  static function toggle($id) { DB::run('UPDATE JadwalTugas SET Selesai=1-Selesai WHERE Id=?', [$id]); }
}
