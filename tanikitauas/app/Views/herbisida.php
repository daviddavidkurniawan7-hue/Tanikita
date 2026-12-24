<div class="cols">
<div class="panel"><h2>Data semprot</h2>
<form method="post" action="<?= url('herbisida') ?>"><?= csrf_field() ?>
  <div class="row"><div><label for="luas">Luas lahan</label><input id="luas" name="luas" type="number" step="any" min="0.0001" required value="<?= e($luas) ?>"></div>
  <div><label for="satuan">Satuan</label><select id="satuan" name="satuan"><option value="ha" <?= $satuan === 'ha' ? 'selected' : '' ?>>Hektare (ha)</option><option value="m2" <?= $satuan === 'm2' ? 'selected' : '' ?>>Meter persegi (m²)</option></select></div></div>
  <label for="ml">Herbisida per tangki (ml)</label><input id="ml" name="ml" type="number" step="any" min="1" required value="<?= e($ml) ?>">
  <label for="vol">Volume semprot (liter air per ha)</label><input id="vol" name="vol" type="number" step="any" min="1" required value="<?= e($vol) ?>">
  <label for="tangki">Kapasitas tangki (liter)</label><input id="tangki" name="tangki" type="number" step="any" min="1" required value="<?= e($tangki) ?>">
  <button class="btn" type="submit">Hitung kebutuhan</button>
  <p class="note">Nilai awal: 130 ml per tangki 20 liter, volume semprot 400 liter per ha. Selalu ikuti dosis pada label kemasan dan gunakan alat pelindung diri.</p>
</form></div>
<?php if ($hasil): $f = fn($n, $d = 2) => number_format($n, $d, ',', '.'); ?>
<div class="res"><p class="lead">Herbisida yang dibutuhkan</p>
  <p class="big"><?= $hasil['totalMl'] < 1000 ? $f($hasil['totalMl'], 0) . ' ml' : $f($hasil['totalMl'] / 1000) . ' liter' ?></p>
  <dl><dt>Luas lahan</dt><dd><?= $f($hasil['ha']) ?> ha</dd><dt>Total air semprot</dt><dd><?= $f($hasil['air'], 1) ?> liter</dd>
  <dt>Jumlah tangki</dt><dd><?= $f($hasil['tepat'], 1) ?> (dibulatkan <?= $hasil['bulat'] ?>)</dd><dt>Herbisida per tangki</dt><dd><?= $f($ml, 0) ?> ml</dd>
  <dt>Setara dosis per ha</dt><dd><?= $f($hasil['dosisHa']) ?> liter</dd></dl></div>
<?php else: ?>
<div class="hint">Isi data di samping, lalu pilih Hitung kebutuhan untuk melihat total herbisida, air, dan jumlah tangki.</div>
<?php endif; ?>
</div>
