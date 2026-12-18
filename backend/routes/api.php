<?php

use App\Http\Controllers\InformationController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// route publik(bisa diakses pengunjung tanpa login)
Route::get('informations', [InformationController::class, 'index']);
Route::get('informations/{information}', [InformationController::class, 'show']);
