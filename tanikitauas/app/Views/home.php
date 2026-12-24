<section class="hero"><h1><?= hari_ini() ?></h1><p><?= $hari ?> tugas hari ini, <?= $telat ?> terlambat.</p></section>
<div class="sum">
  <div><b><?= $lahan ?></b><span>Lahan tertanam</span></div>
  <div><b><?= $hari ?></b><span>Tugas hari ini</span></div>
  <div class="<?= $telat > 0 ? 'warn' : '' ?>"><b><?= $telat ?></b><span>Tugas terlambat</span></div>
  <div><b><?= $sisa ?></b><span>Hari menuju panen</span></div>
</div>
<?php if ($daftar): ?>
<section class="car" aria-label="Lahan saya">
  <div class="car-h"><h2>Lahan saya</h2><div class="car-nav"><button type="button" data-dir="-1" aria-label="Sebelumnya"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg></button><button type="button" data-dir="1" aria-label="Berikutnya"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"/></svg></button></div></div>
  <div class="car-track" tabindex="0">
  <?php foreach ($daftar as $p):
    $n = count($p['tugas']); $s = count(array_filter($p['tugas'], fn($t) => $t['Selesai'])); $pct = $n ? intdiv($s * 100, $n) : 0;
    $nx = null; foreach ($p['tugas'] as $t) if (!$t['Selesai']) { $nx = $t; break; } ?>
    <article class="slide"><span class="tan"><?= e($p['Nama']) ?></span><h3><?= e($p['Lahan']) ?></h3><small><?= e($p['LuasHa']) ?> ha, ditanam <?= tgl($p['TanggalTanam']) ?></small>
      <div class="prog"><div class="bar"><i style="width:<?= $pct ?>%"></i></div><span><?= $s ?>/<?= $n ?></span></div>
      <div class="next"><?php if ($nx): ?><b><?= e($nx['Label']) ?></b><?= tgl($nx['Tanggal']) ?><?php else: ?><b>Semua tugas selesai</b><?php endif; ?></div></article>
  <?php endforeach; ?>
  </div>
  <div class="dots" aria-hidden="true"></div>
</section>
<script>
(function(){var c=document.querySelector('.car'),t=c.querySelector('.car-track'),d=c.querySelector('.dots'),n=t.children.length;
for(var i=0;i<n;i++)d.appendChild(document.createElement('i'));
function mark(){var w=t.children[0].offsetWidth+14,k=Math.min(n-1,Math.round(t.scrollLeft/w));[].forEach.call(d.children,function(x,j){x.className=j===k?'on':''})}
c.querySelectorAll('[data-dir]').forEach(function(b){b.onclick=function(){t.scrollBy({left:b.dataset.dir*(t.children[0].offsetWidth+14),behavior:'smooth'})}});
t.addEventListener('scroll',mark,{passive:true});mark()})();
</script>
<?php endif; ?>
<div class="panel"><h2>Tugas terdekat</h2>
<?php if ($tugas): ?>
  <ul class="tasks"><?php foreach ($tugas as $t) include __DIR__ . '/_tugas.php'; ?></ul>
  <a class="btn alt sm" style="margin-top:16px" href="<?= url('pengingat') ?>">Lihat semua pengingat</a>
<?php else: ?>
  <p class="empty">Belum ada tugas. <a href="<?= url('penanaman') ?>">Buat jadwal tanam pertama</a> dan pengingat akan muncul di sini.</p>
<?php endif; ?>
</div>
