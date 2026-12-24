<?php
class HomeController extends Controller {
  function index() {
    $b = Tugas::belum();
    $panen = null; foreach ($b as $t) if ($t['Jenis'] === 'panen') { $panen = $t; break; }
    $this->view('home', [
      'lahan' => (int)DB::all('SELECT COUNT(*) c FROM Penanaman')[0]['c'],
      'hari' => count(array_filter($b, fn($t) => selisih($t['Tanggal']) === 0)),
      'telat' => count(array_filter($b, fn($t) => selisih($t['Tanggal']) < 0)),
      'sisa' => $panen ? max(selisih($panen['Tanggal']), 0) : '–',
      'tugas' => array_slice($b, 0, 5),
      'daftar' => Penanaman::all()]);
  }
}
class PenanamanController extends Controller {
  function index() { $this->view('penanaman', ['tanaman' => Tanaman::all(), 'data' => Penanaman::all()]); }
  function create() {
    $this->post();
    Penanaman::buat($_POST['lahan'] ?? '', (int)($_POST['tanaman'] ?? 0), $_POST['tanggal'] ?? '', (float)($_POST['luas'] ?? 0));
    $this->redirect(url('penanaman'));
  }
  function delete() { $this->post(); Penanaman::hapus((int)($_POST['id'] ?? 0)); $this->redirect(url('penanaman')); }
  function toggle() { $this->post(); Tugas::toggle((int)($_POST['id'] ?? 0)); $this->redirect($_SERVER['HTTP_REFERER'] ?? url('penanaman')); }
}
class PengingatController extends Controller {
  function index() { $this->view('pengingat', ['tugas' => Tugas::belum()]); }
}
class HerbisidaController extends Controller {
  function index() {
    $v = ['luas' => 1, 'satuan' => 'ha', 'ml' => 130, 'vol' => 400, 'tangki' => 20, 'hasil' => null];
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
      $this->post();
      foreach (['luas', 'ml', 'vol', 'tangki'] as $k) $v[$k] = (float)str_replace(',', '.', $_POST[$k] ?? 0);
      $v['satuan'] = ($_POST['satuan'] ?? 'ha') === 'm2' ? 'm2' : 'ha';
      if ($v['luas'] > 0 && $v['tangki'] > 0) {
        $ha = $v['satuan'] === 'm2' ? $v['luas'] / 10000 : $v['luas'];
        $air = $ha * $v['vol']; $tepat = $air / $v['tangki'];
        $v['hasil'] = ['ha' => $ha, 'air' => $air, 'tepat' => $tepat, 'bulat' => (int)ceil($tepat), 'totalMl' => $tepat * $v['ml'], 'dosisHa' => $v['vol'] / $v['tangki'] * $v['ml'] / 1000];
      }
    }
    $this->view('herbisida', $v);
  }
}
