<?php
require __DIR__ . '/app/bootstrap.php';
$map = ['home' => 'HomeController', 'penanaman' => 'PenanamanController', 'pengingat' => 'PengingatController', 'herbisida' => 'HerbisidaController', 'api' => 'ApiController'];
$c = strtolower($_GET['c'] ?? 'home');
$a = preg_replace('/[^a-z]/', '', strtolower($_GET['a'] ?? 'index'));
if (!isset($map[$c])) { http_response_code(404); exit('Halaman tidak ditemukan'); }
$o = new $map[$c]();
if (!is_callable([$o, $a])) { http_response_code(404); exit('Halaman tidak ditemukan'); }
$o->$a();
