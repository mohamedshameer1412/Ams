<?php

namespace App\Controllers\Auth;

use App\Core\SessionManager;

class LogoutController
{
    public function logout(): void
    {
        SessionManager::destroy();
    }
}
