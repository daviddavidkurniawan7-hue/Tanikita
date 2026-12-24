<?php
// Endpoint JSON untuk aplikasi Flutter.
// Contoh: http://localhost/tanikitauas/index.php?c=api&a=penanaman
class ApiController {
  function __construct() {
    // CORS: supaya Flutter web (Chrome) boleh memanggil API ini. Untuk masa pengembangan.
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Headers: Content-Type');
    header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
    header('Content-Type: application/json; charset=utf-8');
    if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(204); exit; }
    set_exception_handler(function ($e) {
      http_response_code(500);
      echo json_encode(['ok' => false, 'error' => $e->getMessage()], JSON_UNESCAPED_UNICODE);
    });
  }

  private function out($data, $code = 200) {
    http_response_code($code);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
  }
  private function body() {
    $j = json_decode(file_get_contents('php://input'), true);
    return is_array($j) ? $j : $_POST;
  }
  private function needPost() {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') $this->out(['ok' => false, 'error' => 'Gunakan metode POST'], 405);
  }
  private function fmtTugas($t) {
    return [
      'id' => (int)$t['Id'],
      'penanamanId' => (int)$t['PenanamanId'],
      'jenis' => $t['Jenis'],
      'label' => $t['Label'],
      'tanggal' => $t['Tanggal'],
      'selesai' => (bool)(int)$t['Selesai'],
      'lahan' => $t['Lahan'] ?? null,
      'selisih' => selisih($t['Tanggal']),
    ];
  }
  private function fmtPenanaman($p) {
    return [
      'id' => (int)$p['Id'],
      'lahan' => $p['Lahan'],
      'tanamanId' => (int)$p['TanamanId'],
      'nama' => $p['Nama'],
      'emoji' => $p['Emoji'],
      'tanggalTanam' => $p['TanggalTanam'],
      'luasHa' => (float)$p['LuasHa'],
      'tugas' => array_map([$this, 'fmtTugas'], $p['tugas']),
    ];
  }

  // GET  ?c=api&a=tanaman
  function tanaman() {
    $this->out(array_map(fn($t) => [
      'id' => (int)$t['Id'], 'nama' => $t['Nama'], 'emoji' => $t['Emoji'], 'umurHari' => (int)$t['UmurHari'],
    ], Tanaman::all()));
  }

  // GET  ?c=api&a=penanaman
  function penanaman() {
    $this->out(array_map([$this, 'fmtPenanaman'], Penanaman::all()));
  }

  // POST ?c=api&a=tambah   body JSON: {"lahan":"..","tanamanId":1,"tanggal":"2026-12-13","luasHa":1.5}
  function tambah() {
    $this->needPost();
    $b = $this->body();
    $lahan = trim($b['lahan'] ?? '');
    $tid = (int)($b['tanamanId'] ?? 0);
    $tgl = $b['tanggal'] ?? '';
    $luas = (float)($b['luasHa'] ?? 0);
    if ($lahan === '' || !Tanaman::find($tid) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $tgl) || $luas <= 0) {
      $this->out(['ok' => false, 'error' => 'Data tidak valid'], 422);
    }
    Penanaman::buat($lahan, $tid, $tgl, $luas);
    $this->out(['ok' => true], 201);
  }

  // POST ?c=api&a=hapus    body JSON: {"id":1}
  function hapus() {
    $this->needPost();
    Penanaman::hapus((int)($this->body()['id'] ?? 0));
    $this->out(['ok' => true]);
  }

  // GET  ?c=api&a=pengingat  (tugas yang belum selesai)
  function pengingat() {
    $this->out(array_map([$this, 'fmtTugas'], Tugas::belum()));
  }

  // POST ?c=api&a=selesai  body JSON: {"id":5}  (mengubah selesai/belum)
  function selesai() {
    $this->needPost();
    Tugas::toggle((int)($this->body()['id'] ?? 0));
    $this->out(['ok' => true]);
  }

  // GET  ?c=api&a=ringkasan  (data halaman Beranda)
  function ringkasan() {
    $b = Tugas::belum();
    $panen = null;
    foreach ($b as $t) if ($t['Jenis'] === 'panen') { $panen = $t; break; }
    $this->out([
      'lahan' => (int)DB::all('SELECT COUNT(*) c FROM Penanaman')[0]['c'],
      'hariIni' => count(array_filter($b, fn($t) => selisih($t['Tanggal']) === 0)),
      'telat' => count(array_filter($b, fn($t) => selisih($t['Tanggal']) < 0)),
      'sisaPanen' => $panen ? max(selisih($panen['Tanggal']), 0) : null,
      'tugas' => array_map([$this, 'fmtTugas'], array_slice($b, 0, 5)),
    ]);
  }
}
