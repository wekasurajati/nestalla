<?php
require_once __DIR__ . '/env.php';

class Database {
    public $conn;

    public function getConnection() {
        $this->conn = null;
        try {
            $host = env('DB_HOST', 'localhost');
            $port = env('DB_PORT', '3306');
            $name = env('DB_NAME', 'nestalla');

            $this->conn = new PDO(
                "mysql:host=$host;port=$port;dbname=$name",
                env('DB_USER'),
                env('DB_PASS')
            );
            $this->conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
            $this->conn->exec("set names utf8");
        } catch (PDOException $exception) {
            // Detail error hanya masuk log server, tidak ditampilkan ke pengguna
            error_log("Connection error: " . $exception->getMessage());
            echo "Connection error";
        }
        return $this->conn;
    }
}
?>