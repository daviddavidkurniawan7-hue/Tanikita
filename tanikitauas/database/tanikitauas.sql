-- Database TaniKita untuk MySQL (MAMP / phpMyAdmin)
CREATE DATABASE IF NOT EXISTS `tanikitauas` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `tanikitauas`;

CREATE TABLE IF NOT EXISTS `Tanaman` (
  `Id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `Nama` VARCHAR(50) NOT NULL,
  `Emoji` VARCHAR(16) NULL,
  `UmurHari` INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `Penanaman` (
  `Id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `Lahan` VARCHAR(100) NOT NULL,
  `TanamanId` INT NOT NULL,
  `TanggalTanam` DATE NOT NULL,
  `LuasHa` DOUBLE NOT NULL,
  CONSTRAINT `FK_Penanaman_Tanaman` FOREIGN KEY (`TanamanId`) REFERENCES `Tanaman` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `JadwalTugas` (
  `Id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `PenanamanId` INT NOT NULL,
  `Jenis` VARCHAR(20) NOT NULL,
  `Label` VARCHAR(150) NOT NULL,
  `Tanggal` DATE NOT NULL,
  `Selesai` TINYINT(1) NOT NULL DEFAULT 0,
  CONSTRAINT `FK_Jadwal_Penanaman` FOREIGN KEY (`PenanamanId`) REFERENCES `Penanaman` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `Tanaman` (`Id`,`Nama`,`Emoji`,`UmurHari`) VALUES
(1,'Padi','🌾',110),(2,'Jagung','🌽',100),(3,'Cabai','🌶️',90),
(4,'Tomat','🍅',80),(5,'Kedelai','🫘',85),(6,'Bawang merah','🧅',65)
ON DUPLICATE KEY UPDATE `Nama`=VALUES(`Nama`);
