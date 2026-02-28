<?php

namespace App\Controllers\Auth;

use App\Core\Database;

class ForgotPasswordController
{
    public function requestReset(string $email): void
    {
        $pdo = Database::connection();

        $userStmt = $pdo->prepare('SELECT user_id FROM users WHERE email = :email AND is_active = 1 LIMIT 1');
        $userStmt->execute(['email' => $email]);
        $user = $userStmt->fetch();

        if (!$user) {
            return;
        }

        $plainToken = bin2hex(random_bytes(32));
        $tokenHash = hash('sha256', $plainToken);
        $expiresAt = (new \DateTimeImmutable('+30 minutes'))->format('Y-m-d H:i:s');

        $insert = $pdo->prepare(
            'INSERT INTO password_resets (user_id, token_hash, expires_at, requested_at) VALUES (:user_id, :token_hash, :expires_at, NOW())'
        );
        $insert->execute([
            'user_id' => $user['user_id'],
            'token_hash' => $tokenHash,
            'expires_at' => $expiresAt,
        ]);

        // Send reset URL via email in real implementation:
        // /reset-password?token=<plainToken>
    }
}
