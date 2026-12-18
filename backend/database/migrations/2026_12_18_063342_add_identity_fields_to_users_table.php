<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            // Tambah kolom username
            $table->string('username', 50)->nullable()->unique()->after('name');

            // Tambah kolom role dengan default 'viewer'
            $table->string('role', 20)->default('viewer')->after('username');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropUnique(['username']); // Hapus constraint unique dulu
            $table->dropColumn(['username', 'role']); // Baru hapus kolomnya
        });
    }
};
