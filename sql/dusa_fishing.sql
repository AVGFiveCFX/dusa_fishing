CREATE TABLE IF NOT EXISTS `dusa_fishing` (
    `identifier` VARCHAR(60) NOT NULL,
    `level` LONGTEXT NOT NULL,
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- level column stores JSON, for example: {"xp":1.0,"level":1}
