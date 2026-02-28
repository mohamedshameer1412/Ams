<?php

namespace App\Middleware;

use App\Core\SessionManager;

class RoleMiddleware
{
    public static function handle(string $requiredRole): bool
    {
        SessionManager::start();

        $role = $_SESSION['auth']['role'] ?? null;
        return is_string($role) && hash_equals($requiredRole, $role);
    }
}
