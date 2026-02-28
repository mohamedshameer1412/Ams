<?php

namespace App\Middleware;

use App\Core\SessionManager;

class GuestMiddleware
{
    public static function handle(): bool
    {
        SessionManager::start();
        return empty($_SESSION['auth']['user_id']);
    }
}
