<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{

    public function up(): void
    {
        Schema::create('informations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('created_by')->constrained('users')->onDelete('cascade');
            $table->enum('jenis_informasi', ['beasiswa', 'lomba', 'ukm', 'workshop', 'bootcamp']);
            $table->string('nama_informasi', 120);
            $table->string('nama_key', 255)->unique();
            $table->string('penyelenggara', 120);
            $table->string('deskripsi')->nullable();
            $table->string('benefit')->nullable();
            $table->string('persyaratan')->nullable();
            $table->string('tanggal_pembukaan');
            $table->string('tanggal_penutupan');
            $table->string('tautan_pendaftaran', 255)->nullable();
            $table->string('tautan_media_sosial', 255)->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('informations');
    }
};
