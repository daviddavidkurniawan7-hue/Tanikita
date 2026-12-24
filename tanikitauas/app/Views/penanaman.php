<div class="cols">
<div class="panel"><h2>Tambah lahan</h2>
<form method="post" action="<?= url('penanaman', 'create') ?>"><?= csrf_field() ?>
  <label for="lahan">Nama lahan</label><input id="lahan" name="lahan" required maxlength="40" placeholder="Contoh: Sawah Blok A">
  <label for="tanaman">Tanaman</label><select id="tanaman" name="tanaman"><?php foreach ($tanaman as $x): ?><option value="<?= $x['Id'] ?>"><?= e($x['Nama']) ?> (±<?= $x['UmurHari'] ?> hari)</option><?php endforeach; ?></select>
  <div class="row"><div><label for="tanggal">Tanggal tanam</label><input id="tanggal" type="date" name="tanggal" required value="<?= date('Y-m-d') ?>"></div>
  <div><label for="luas">Luas (ha)</label><input id="luas" type="number" name="luas" step="0.01" min="0.01" value="1" required></div></div>
  <button class="btn" type="submit">Simpan dan buat jadwal</button>
  <p class="note">Jadwal pupuk, pestisida, dan panen dibuat otomatis. Pestisida dihentikan 10 hari sebelum panen.</p>
</form></div>
<div class="stack">
<?php foreach ($data as $p):
  $n = count($p['tugas']); $s = count(array_filter($p['tugas'], fn($t) => $t['Selesai'])); $pct = $n ? intdiv($s * 100, $n) : 0; ?>
  <section class="panel">
    <div class="plant-h"><div><h2><?= e($p['Lahan']) ?></h2><small><?= e($p['Nama']) ?>, <?= e($p['LuasHa']) ?> ha, ditanam <?= tgl($p['TanggalTanam']) ?></small></div>
    <form method="post" action="<?= url('penanaman', 'delete') ?>" onsubmit="return confirm('Hapus lahan ini beserta jadwalnya?')"><?= csrf_field() ?><input type="hidden" name="id" value="<?= (int)$p['Id'] ?>"><button class="btn alt danger sm">Hapus</button></form></div>
    <div class="prog"><div class="bar" role="progressbar" aria-valuenow="<?= $pct ?>" aria-valuemin="0" aria-valuemax="100"><i style="width:<?= $pct ?>%"></i></div><span><?= $s ?> dari <?= $n ?> selesai</span></div>
    <ul class="tasks"><?php foreach ($p['tugas'] as $t) include __DIR__ . '/_tugas.php'; ?></ul>
  </section>
<?php endforeach; ?>
<?php if (!$data): ?><div class="hint">Belum ada lahan. Isi formulir di samping, lalu jadwal pupuk, pestisida, dan panen akan dibuat otomatis.</div><?php endif; ?>
</div></div>
