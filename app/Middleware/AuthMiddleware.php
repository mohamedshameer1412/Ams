<?php

namespace App\Middleware;

use App\Core\SessionManager;

class AuthMiddleware
{
    public static function handle(): bool
    {
        SessionManager::start();
        return !empty($_SESSION['auth']['user_id']);
    }
}
