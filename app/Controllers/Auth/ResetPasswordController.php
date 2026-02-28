<?php

namespace App\Controllers\Auth;

use App\Core\Database;

class ResetPasswordController
{
    public function reset(string $plainToken, string $newPassword): bool
    {
        $pdo = Database::connection();
        $tokenHash = hash('sha256', $plainToken);

        $sql = 'SELECT password_reset_id, user_id, expires_at, used_at
                FROM password_resets
                WHERE token_hash = :token_hash
                ORDER BY password_reset_id DESC
                LIMIT 1';

        $stmt = $pdo->prepare($sql);
        $stmt->execute(['token_hash' => $tokenHash]);
        $row = $stmt->fetch();

        if (!$row || $row['used_at'] !== null || strtotime($row['expires_at']) < time()) {
            return false;
        }

        $newHash = password_hash($newPassword, PASSWORD_DEFAULT);

        $pdo->beginTransaction();
        try {
            $updateUser = $pdo->prepare('UPDATE users SET password_hash = :hash WHERE user_id = :user_id');
            $updateUser->execute(['hash' => $newHash, 'user_id' => $row['user_id']]);

            $markUsed = $pdo->prepare('UPDATE password_resets SET used_at = NOW() WHERE password_reset_id = :id');
            $markUsed->execute(['id' => $row['password_reset_id']]);

            $pdo->commit();
            return true;
        } catch (\Throwable $e) {
            $pdo->rollBack();
            return false;
        }
    }
}
