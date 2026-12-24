<?php

// Entry point untuk Vercel Serverless Functions

// 1. Load Composer autoloader
require __DIR__ . '/../vendor/autoload.php';

// 2. Bootstrap Laravel
$app = require_once __DIR__ . '/../bootstrap/app.php';

// 3. Handle request
$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);

$response = $kernel->handle(
    $request = Illuminate\Http\Request::capture()
);

$response->send();

$kernel->terminate($request, $response);