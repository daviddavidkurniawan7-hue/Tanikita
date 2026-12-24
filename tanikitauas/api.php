<?php
const DEBUG = true;

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Content-Type: application/json; charset=utf-8');

if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'OPTIONS') { http_response_code(204); exit; }

require __DIR__ . '/app/bootstrap.php';

function out($data, $code = 200) {
  http_response_code($code);
  echo json_encode($data, JSON_UNESCAPED_UNICODE);
  exit;
}

$in = json_decode(file_get_contents('php://input') ?: '[]', true);
if (!is_array($in)) $in = [];
$r = $_GET['r'] ?? '';
$post = ($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST';

try {
  switch ($r) {
    case 'tanaman':   out(Tanaman::all());
    case 'penanaman': out(Penanaman::all());
    case 'tugas':     out(Tugas::belum());

    case 'penanaman_tambah':
      if (!$post) out(['error' => 'Gunakan metode POST'], 405);
      $lahan = trim((string)($in['lahan'] ?? ''));
      $tid   = (int)($in['tanaman'] ?? 0);
      $tgl   = (string)($in['tanggal'] ?? '');
      $luas  = (float)($in['luas'] ?? 0);
      if ($lahan === '' || !Tanaman::find($tid) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $tgl) || $luas <= 0)
        out(['error' => 'Data tidak valid.'], 422);
      Penanaman::buat($lahan, $tid, $tgl, $luas);
      out(['ok' => true]);

    case 'penanaman_hapus':
      if (!$post) out(['error' => 'Gunakan metode POST'], 405);
      Penanaman::hapus((int)($in['id'] ?? 0));
      out(['ok' => true]);

    case 'tugas_toggle':
      if (!$post) out(['error' => 'Gunakan metode POST'], 405);
      Tugas::toggle((int)($in['id'] ?? 0));
      out(['ok' => true]);

    default:
      out(['error' => 'Endpoint tidak dikenal'], 404);
  }
} catch (Throwable $e) {
  out(['error' => DEBUG ? $e->getMessage() : 'Kesalahan server'], 500);
}