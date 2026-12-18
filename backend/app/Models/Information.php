<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Information extends Model
{
    // Paksa model menggunakan tabel 'informations'
    protected $table = 'informations';

    protected $fillable = [
        'created_by',
        'jenis_informasi',
        'nama_informasi',
        'nama_key',
        'penyelenggara',
        'deskripsi',
        'benefit',
        'persyaratan',
        'tanggal_pembukaan',
        'tanggal_penutupan',
        'tautan_pendaftaran',
        'tautan_media_sosial',
    ];

    protected function casts(): array
    {
        return [
            'tanggal_pembukaan' => 'date',
            'tanggal_penutupan' => 'date',
        ];
    }
}
