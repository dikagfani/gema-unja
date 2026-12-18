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
}
