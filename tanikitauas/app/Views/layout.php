<?php
$tab = fn($k) => $aktif === $k ? 'on' : '';
$judul = ['home' => 'Dasbor', 'penanaman' => 'Jadwal tanam', 'pengingat' => 'Pengingat', 'herbisida' => 'Kalkulator herbisida'][$aktif] ?? 'TaniKita';
?>
<!DOCTYPE html>
<html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title><?= e($judul) ?> – TaniKita</title>
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@400;600;700;800&display=swap">
<link rel="stylesheet" href="css/site.css">
</head>
<body>
<header class="top"><div class="top-in">
  <a class="brand" href="<?= url('home') ?>"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M5 21V15M12 21V8M19 21V12"/><path d="M12 8c0-2.5 1.5-4 4-4 0 2.5-1.5 4-4 4zM5 15c0-2 1.2-3.2 3.2-3.2 0 2-1.2 3.2-3.2 3.2zM19 12c0-2 1.2-3.2 3.2-3.2" stroke-width="1.8"/></svg>TaniKita</a>
  <nav class="nav" aria-label="Menu utama">
    <a class="<?= $tab('home') ?>" href="<?= url('home') ?>">Dasbor</a>
    <a class="<?= $tab('penanaman') ?>" href="<?= url('penanaman') ?>">Tanam</a>
    <a class="<?= $tab('herbisida') ?>" href="<?= url('herbisida') ?>">Herbisida</a>
  </nav>
  <a class="bell <?= $tab('pengingat') ?>" href="<?= url('pengingat') ?>" aria-label="Pengingat: <?= (int)$notif ?> tugas hari ini atau terlambat"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9a6 6 0 0 1 12 0c0 6 2.5 7.5 2.5 7.5h-17S6 15 6 9zM10 20a2 2 0 0 0 4 0"/></svg><?php if ($notif > 0): ?><b><?= $notif > 9 ? '9+' : (int)$notif ?></b><?php endif; ?></a>
</div></header>
<main>
<?php if ($aktif !== 'home'): ?><div class="page-h"><h1><?= e($judul) ?></h1></div><?php endif; ?>
<?= $content ?>
</main></body></html>
