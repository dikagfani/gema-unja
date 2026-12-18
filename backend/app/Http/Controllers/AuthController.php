<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $data = $request->validate([
            'username' => ['required', 'string', 'max:50'],
            'password' => ['required', 'string'],
        ]);

        $user = User::where('username', $data['username'])->first();

        //cek apakah user dan pass cocok
        if (!$user || !Hash::check($data['password'], $user->password)) {
            return response()->json(['message' => 'Username atau password salah.'], 401);
        }

        // buat token sanctum
        $token = $user->createToken('gema-unja-token', ['*'], now()->addMinutes(30));

        return response()->json([
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'username' => $user->username,
                'email' => $user->email,
                'role' => $user->role,
            ],
            'accessToken' => $token->plainTextToken, // ini "kunci" yang harus disimpan Flutter nanti
        ]);
    }


    public function me(Request $request)
    {
        // $request->user() otomatis diisi oleh middleware auth:sanctum
        return response()->json($request->user());
    }

        public function logout(Request $request)
    {
        // Hapus token yang sedang digunakan saat ini
        $request->user()->currentAccessToken()->delete();
        return response()->json(['message' => 'Berhasil logout.']);
    }
}
