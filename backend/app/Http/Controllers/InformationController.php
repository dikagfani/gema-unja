<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Information;

class InformationController extends Controller
{
    public function index(Request $request)
    {
        $data = $request->validate([
            'limit' => ['sometimes', 'integer', 'min:1', 'max:100'],
            'skip' => ['sometimes', 'integer', 'min:0'],
            'q' => ['nullable', 'string', 'max:100'],
            'jenis' => ['nullable', 'string', 'in:beasiswa,lomba,ukm,workshop,bootcamp'],
        ]);

        $limit = (int) ($data['limit'] ?? 10);
        $skip  = (int) ($data['skip'] ?? 0);
        $q     = trim($data['q'] ?? '');
        $jenis = $data['jenis'] ?? null;

        $query = Information::query()->orderBy('id', 'desc'); // Terbaru di atas

        // Filter Pencarian (Nama atau Penyelenggara)
        if ($q !== '') {
            $query->where(function ($builder) use ($q) {
                $builder->where('nama_informasi', 'like', '%' . $q . '%')
                    ->orWhere('penyelenggara', 'like', '%' . $q . '%');
            });
        }

        // Filter Kategori (Jenis Informasi)
        if ($jenis !== null) {
            $query->where('jenis_informasi', $jenis);
        }

        $total = (clone $query)->count();
        $items = $query->skip($skip)->take($limit)->get();

        // Respons JSON
        return response()->json([
            'informations' => $items,
            'total'        => $total,
            'skip'         => $skip,
            'limit'        => $limit,
        ]);
    }

    public function show(Information $information)
    {
        // Route Model Binding otomatis mencari berdasarkan ID
        // Jika tidak ketemu, Laravel otomatis return 404
        return response()->json($information);
    }

    public function store(Request $request)
    {
        // Validasi input
        $data = $request->validate([
            'jenis_informasi' => ['required', 'in:beasiswa,lomba,ukm,workshop,bootcamp'],
            'nama_informasi'  => ['required', 'string', 'max:120'],
            'penyelenggara'   => ['required', 'string', 'max:120'],
            'deskripsi'       => ['nullable', 'string'],
            'benefit'         => ['nullable', 'string'],
            'persyaratan'     => ['nullable', 'string'],
            'tanggal_pembukaan' => ['required', 'date'],
            'tanggal_penutupan' => ['required', 'date', 'after_or_equal:tanggal_pembukaan'],
            'tautan_pendaftaran' => ['nullable', 'url', 'max:255'],
            'tautan_media_sosial' => ['nullable', 'url', 'max:255'],
        ]);

        // Buat nama_key otomatis untuk validasi unik
        $data['nama_key'] = mb_strtolower($data['nama_informasi']);
        $data['created_by'] = $request->user()->id; // Ambil ID admin yang login

        try {
            $information = Information::create($data);
            return response()->json($information, 201); // 201 = Created
        } catch (\Illuminate\Database\UniqueConstraintViolationException $e) {
            return response()->json([
                'message' => 'Nama informasi sudah digunakan.',
                'errors' => ['nama_informasi' => ['Nama informasi sudah digunakan.']]
            ], 422);
        }
    }

    public function update(Request $request, Information $information)
    {
        $data = $request->validate([
            'jenis_informasi' => ['required', 'in:beasiswa,lomba,ukm,workshop,bootcamp'],
            'nama_informasi'  => ['required', 'string', 'max:120'],
            'penyelenggara'   => ['required', 'string', 'max:120'],
            'deskripsi'       => ['nullable', 'string'],
            'benefit'         => ['nullable', 'string'],
            'persyaratan'     => ['nullable', 'string'],
            'tanggal_pembukaan' => ['required', 'date'],
            'tanggal_penutupan' => ['required', 'date', 'after_or_equal:tanggal_pembukaan'],
            'tautan_pendaftaran' => ['nullable', 'url', 'max:255'],
            'tautan_media_sosial' => ['nullable', 'url', 'max:255'],
        ]);

        $data['nama_key'] = mb_strtolower($data['nama_informasi']);

        try {
            $information->update($data);
            return response()->json($information->fresh());
        } catch (\Illuminate\Database\UniqueConstraintViolationException $e) {
            return response()->json([
                'message' => 'Nama informasi sudah digunakan.',
                'errors' => ['nama_informasi' => ['Nama informasi sudah digunakan.']]
            ], 422);
        }
    }

    public function destroy(Information $information)
    {
        $information->delete();
        return response()->json(['message' => 'Data berhasil dihapus.'], 200);
    }
}
