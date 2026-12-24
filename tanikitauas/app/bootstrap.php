<?php
session_start();
date_default_timezone_set('Asia/Jakarta');
$_SESSION['csrf'] = $_SESSION['csrf'] ?? bin2hex(random_bytes(16));
foreach (['Core/DB', 'Core/Controller', 'Models/Models', 'Controllers/Controllers', 'Controllers/ApiController'] as $f) require __DIR__ . "/$f.php";
function e($s) { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }
function csrf_field() { return '<input type="hidden" name="csrf" value="' . e($_SESSION['csrf']) . '">'; }
function url($c, $a = 'index') { return 'index.php?c=' . $c . '&a=' . $a; }
function tgl($d) {
  static $b = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  $t = strtotime($d); return date('j', $t) . ' ' . $b[(int)date('n', $t)] . ' ' . date('Y', $t);
}
function hari_ini() {
  $h = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
  $b = ['', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
  return $h[(int)date('w')] . ', ' . date('j') . ' ' . $b[(int)date('n')] . ' ' . date('Y');
}
function selisih($d) { return (int)round((strtotime($d) - strtotime('today')) / 86400); }
