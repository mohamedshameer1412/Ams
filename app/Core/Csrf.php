<?php

namespace App\Core;

class Csrf
{
    public static function token(): string
    {
        SessionManager::start();

        if (empty($_SESSION['_csrf_token'])) {
            $_SESSION['_csrf_token'] = bin2hex(random_bytes(32));
        }

        return $_SESSION['_csrf_token'];
    }

    public static function validate(?string $token): bool
    {
        SessionManager::start();

        if (!is_string($token) || empty($_SESSION['_csrf_token'])) {
            return false;
        }

        return hash_equals($_SESSION['_csrf_token'], $token);
    }

    public static function rotate(): void
    {
        SessionManager::start();
        $_SESSION['_csrf_token'] = bin2hex(random_bytes(32));
    }
}
