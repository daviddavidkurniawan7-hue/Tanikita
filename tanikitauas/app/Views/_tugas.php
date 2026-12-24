<?php $d = selisih($t['Tanggal']); $jenis = ['pupuk' => 'Pupuk', 'pestisida' => 'Pestisida', 'panen' => 'Panen'][$t['Jenis']] ?? ''; ?>
<li class="task <?= e($t['Jenis']) ?> <?= $t['Selesai'] ? 'done' : '' ?>">
  <form method="post" action="<?= url('penanaman', 'toggle') ?>"><?= csrf_field() ?><input type="hidden" name="id" value="<?= (int)$t['Id'] ?>"><input type="checkbox" aria-label="Tandai selesai: <?= e($t['Label']) ?>" onchange="this.form.submit()" <?= $t['Selesai'] ? 'checked' : '' ?>></form>
  <div class="t"><b><?= e($t['Label']) ?></b><small><?= $jenis ? $jenis . ', ' : '' ?><?= tgl($t['Tanggal']) ?><?= isset($t['Lahan']) ? ', ' . e($t['Lahan']) : '' ?></small></div>
  <?php if ($t['Selesai']): ?><span class="chip ok">Selesai</span>
  <?php elseif ($d < 0): ?><span class="chip late">Terlambat <?= -$d ?> hari</span>
  <?php elseif ($d === 0): ?><span class="chip today">Hari ini</span>
  <?php else: ?><span class="chip"><?= $d ?> hari lagi</span><?php endif; ?>
</li>
