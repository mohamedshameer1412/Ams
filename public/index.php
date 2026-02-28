<?php

require_once __DIR__ . '/../bootstrap/app.php';

$routes = require __DIR__ . '/../routes/web.php';

http_response_code(200);
header('Content-Type: text/plain; charset=utf-8');

echo "Secure auth-ready Core PHP app loaded. Registered routes: " . count($routes);
