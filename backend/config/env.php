<?php

/**
 * Cari file .env di beberapa lokasi (urutan prioritas):
 * 1) Server : di luar public_html  -> /home/username/.env
 * 2) Lokal  : folder backend       -> backend/.env
 */
function env_path() {
    static $found = false;
    static $path = null;

    if ($found) {
        return $path;
    }

    $candidates = [
        // '/home/username/.env',          // opsional: path absolut, ganti "username"
        dirname(__DIR__, 2) . '/.env',     // server: naik 2 tingkat dari public_html/config
        __DIR__ . '/../.env',              // lokal : backend/.env
    ];

    foreach ($candidates as $c) {
        if (is_file($c) && is_readable($c)) {
            $path = $c;
            break;
        }
    }

    $found = true;
    return $path;
}

/**
 * Baca nilai dari .env
 * Format baris: KEY=VALUE
 * Abaikan baris kosong dan baris yang diawali dengan #
 */
function env($key, $default = null) {
    static $cache = null;

    if ($cache === null) {
        $cache = [];
        $envFile = env_path();

        if ($envFile !== null) {
            $lines = file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
            foreach ($lines as $line) {
                $line = trim($line);
                if ($line === '' || strpos($line, '#') === 0 || strpos($line, '=') === false) {
                    continue;
                }

                list($k, $v) = explode('=', $line, 2);
                $k = trim($k);
                $v = trim($v);

                // Hapus tanda kutip di awal dan akhir jika ada
                if (strlen($v) >= 2 && ($v[0] === '"' || $v[0] === "'") && $v[0] === substr($v, -1)) {
                    $v = substr($v, 1, -1);
                }

                $cache[$k] = $v;
            }
        }
    }

    return array_key_exists($key, $cache) ? $cache[$key] : $default;
}