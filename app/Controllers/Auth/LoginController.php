<?php

namespace App\Controllers\Auth;

use App\Core\Database;
use App\Core\SessionManager;

class LoginController
{
    public function authenticate(string $identity, string $password): bool
    {
        $pdo = Database::connection();

        $sql = 'SELECT u.user_id, u.password_hash, r.role_name
                FROM users u
                JOIN roles r ON r.role_id = u.role_id
                WHERE (u.username = :identity OR u.email = :identity)
                  AND u.is_active = 1
                LIMIT 1';

        $stmt = $pdo->prepare($sql);
        $stmt->execute(['identity' => $identity]);
        $user = $stmt->fetch();

        if (!$user || !password_verify($password, $user['password_hash'])) {
            return false;
        }

        SessionManager::start();
        SessionManager::regenerate();

        $_SESSION['auth'] = [
            'user_id' => (int) $user['user_id'],
            'role' => $user['role_name'],
            'login_at' => time(),
            'ip' => $_SERVER['REMOTE_ADDR'] ?? null,
            'ua' => substr($_SERVER['HTTP_USER_AGENT'] ?? 'unknown', 0, 255),
        ];

        return true;
    }
}
