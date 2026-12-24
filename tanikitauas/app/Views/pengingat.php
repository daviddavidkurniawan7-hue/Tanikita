<?php
$g = ['Terlambat' => [], 'Hari ini' => [], '14 hari ke depan' => [], 'Nanti' => []];
foreach ($tugas as $t) { $d = selisih($t['Tanggal']); $g[$d < 0 ? 'Terlambat' : ($d === 0 ? 'Hari ini' : ($d <= 14 ? '14 hari ke depan' : 'Nanti'))][] = $t; }
?>
<?php if ($g['Terlambat'] || $g['Hari ini']): ?><div class="alert" role="status"><b><?= count($g['Hari ini']) ?> tugas hari ini, <?= count($g['Terlambat']) ?> terlambat.</b> Kerjakan yang terlambat lebih dulu.</div><?php endif; ?>
<div class="panel">
<?php foreach ($g as $judul => $items): if (!$items) continue; ?>
  <h2 class="sub"><?= $judul ?> <small><?= count($items) ?> tugas</small></h2>
  <ul class="tasks"><?php foreach ($items as $t) include __DIR__ . '/_tugas.php'; ?></ul>
<?php endforeach; ?>
<?php if (!$tugas): ?><p class="empty">Tidak ada pengingat. Semua tugas selesai, atau belum ada jadwal tanam.</p><?php endif; ?></div>
