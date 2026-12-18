<?php

namespace Database\Seeders;

// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\Information;
use Illuminate\Support\Facades\Hash;

class LabSeeder extends Seeder
{
    public function run(): void
    {
        // Akun User
        $users = [
            [
                'username' => 'admin',
                'name' => 'Admin Gema Unja',
                'email' => 'admin@unja.ac.id',
                'password' => 'admingema1212',
                'role' => 'admin',
            ],
            [
                'username' => 'mahasiswa',
                'name' => 'Mahasiswa Viewer',
                'email' => 'mahasiswa@unja.ac.id',
                'password' => 'mahasiswaviewer',
                'role' => 'viewer',
            ],
        ];

        foreach ($users as $userData) {
            // mencari berdasarkan username, kalau tidak ada, buat data baru
            User::firstOrCreate(
                ['username' => $userData['username']],
                [
                    'name' => $userData['name'],
                    'email' => $userData['email'],
                    'password' => Hash::make($userData['password']),
                    'role' => $userData['role'],
                ]
            );
        }

        // data dummy
        $adminId = User::where('username', 'admin')->value('id');

        if (!$adminId) {
            $this->command->error('Admin user tidak ditemukan');
            return;
        }


        $informations = [
            [
                'jenis_informasi' => 'beasiswa',
                'nama_informasi' => 'Beasiswa Unggulan Djarum 2026',
                'penyelenggara' => 'Djarum Foundation',
                'deskripsi' => 'Beasiswa untuk mahasiswa berprestasi di seluruh Indonesia.',
                'benefit' => 'Uang saku Rp 30.000.000 per semester dan biaya kuliah.',
                'persyaratan' => 'IPK minimal 3.5, aktif berorganisasi.',
                'tanggal_pembukaan' => '2026-01-01',
                'tanggal_penutupan' => '2026-02-28',
                'tautan_pendaftaran' => 'https://djarumbeasiswaplus.org',
                'tautan_media_sosial' => 'https://instagram.com/djarumbeasiswaplus',
            ],
            [
                'jenis_informasi' => 'lomba',
                'nama_informasi' => 'Gemastik 2026',
                'penyelenggara' => 'Kemendikbudristek',
                'deskripsi' => 'Kompetisi sains, teknologi, dan desain tingkat nasional.',
                'benefit' => 'Hadiah utama Rp 20.000.000 dan medali emas.',
                'persyaratan' => 'Mahasiswa aktif S1/D4, maksimal 2 orang per tim.',
                'tanggal_pembukaan' => '2026-03-01',
                'tanggal_penutupan' => '2026-04-15',
                'tautan_pendaftaran' => 'https://gemastik.kemdikbud.go.id',
                'tautan_media_sosial' => 'https://instagram.com/gemastik',
            ],
            [
                'jenis_informasi' => 'ukm',
                'nama_informasi' => 'Penerimaan Anggota Baru UKM KSR',
                'penyelenggara' => 'UKM KSR PMI Unit Unja',
                'deskripsi' => 'Pendaftaran anggota baru Korps Sukarela Palang Merah Indonesia.',
                'benefit' => 'Pelatihan dasar pertolongan pertama dan kepemimpinan.',
                'persyaratan' => 'Mahasiswa aktif Unja semua jurusan, sehat jasmani rohani.',
                'tanggal_pembukaan' => '2026-01-10',
                'tanggal_penutupan' => '2026-01-20',
                'tautan_pendaftaran' => 'https://linktr.ee/ksrunja',
                'tautan_media_sosial' => 'https://instagram.com/ksrunja',
            ],
            [
                'jenis_informasi' => 'workshop',
                'nama_informasi' => 'Workshop Flutter & Laravel untuk Pemula',
                'penyelenggara' => 'Himpunan Mahasiswa Sistem Informasi',
                'deskripsi' => 'Pelatihan membuat aplikasi mobile fullstack dalam 2 hari.',
                'benefit' => 'Sertifikat, makan siang, dan template proyek siap pakai.',
                'persyaratan' => 'Membawa laptop, sudah install VS Code.',
                'tanggal_pembukaan' => '2026-02-10',
                'tanggal_penutupan' => '2026-02-12',
                'tautan_pendaftaran' => 'https://bit.ly/workshop-hmsi',
                'tautan_media_sosial' => 'https://instagram.com/hmsi.unja',
            ],
            [
                'jenis_informasi' => 'bootcamp',
                'nama_informasi' => 'Bootcamp Data Science & AI',
                'penyelenggara' => 'Dicoding & Kampus Merdeka',
                'deskripsi' => 'Intensif belajar Python, Machine Learning, dan Deep Learning.',
                'benefit' => 'Voucher ujian sertifikasi dan akses materi seumur hidup.',
                'persyaratan' => 'Lolos tes seleksi online.',
                'tanggal_pembukaan' => '2026-05-01',
                'tanggal_penutupan' => '2026-05-30',
                'tautan_pendaftaran' => 'https://www.dicoding.com/bootcamp',
                'tautan_media_sosial' => 'https://instagram.com/dicoding',
            ],
        ];

        foreach ($informations as $info) {
            // buat 'nama_key' otomatis dari nama informasi
            // berguna untuk validasi unik di database nanti
            $namaKey = mb_strtolower($info['nama_informasi']);

            Information::firstOrCreate(
                ['nama_key' => $namaKey],
                array_merge($info, [
                    'nama_key' => $namaKey,
                    'created_by' => $adminId,
                ])
            );
        }
    }
}
