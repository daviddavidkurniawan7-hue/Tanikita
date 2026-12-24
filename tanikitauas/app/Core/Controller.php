<?php
abstract class Controller {
  protected function view($name, $data = []) {
    extract($data);
    ob_start(); include __DIR__ . "/../Views/$name.php"; $content = ob_get_clean();
    $aktif = strtolower($_GET['c'] ?? 'home');
    $notif = count(array_filter(Tugas::belum(), fn($t) => selisih($t['Tanggal']) <= 0));
    include __DIR__ . '/../Views/layout.php';
  }
  protected function post() {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST' || !hash_equals($_SESSION['csrf'], $_POST['csrf'] ?? '')) { http_response_code(400); exit('Permintaan tidak valid'); }
  }
  protected function redirect($to) { header('Location: ' . $to); exit; }
}
