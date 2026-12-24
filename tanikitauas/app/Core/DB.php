<?php
class DB {
  private static $pdo;
  static function pdo() {
    if (!self::$pdo) {
      $c = require __DIR__ . '/../config.php';
      $dsn = "mysql:host={$c['host']};port={$c['port']};dbname={$c['name']};charset=utf8mb4";
      self::$pdo = new PDO($dsn, $c['user'], $c['pass'], [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
      ]);
    }
    return self::$pdo;
  }
  static function run($sql, $a = []) { $s = self::pdo()->prepare($sql); $s->execute($a); return $s; }
  static function all($sql, $a = []) { return self::run($sql, $a)->fetchAll(); }
}
