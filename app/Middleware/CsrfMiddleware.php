<?php

namespace App\Middleware;

use App\Core\Csrf;

class CsrfMiddleware
{
    public static function handle(?string $token): bool
    {
        return Csrf::validate($token);
    }
}
