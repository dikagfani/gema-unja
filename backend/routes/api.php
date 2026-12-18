<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\InformationController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// route publik(bisa diakses pengunjung tanpa login)
Route::get('informations', [InformationController::class, 'index']);
Route::get('informations/{information}', [InformationController::class, 'show']);

Route::post('/auth/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {

    // Profil & Logout (Bisa diakses untuk yang sudah login)
    Route::get('/auth/me', [AuthController::class, 'me']);
    Route::post('/auth/logout', [AuthController::class, 'logout']);

    // CRUD Informations (Hanya bisa diakses role 'admin' berkat Gate)
    Route::middleware('can:write-informations')->group(function () {
        Route::post('/informations', [InformationController::class, 'store']);
        Route::put('/informations/{information}', [InformationController::class, 'update']);
        Route::delete('/informations/{information}', [InformationController::class, 'destroy']);
    });
});
