import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import 'admin_dashboard_screen.dart';

// BAGIAN 1: LOGIN SCREEN Halaman login khusus untuk admin GEMA UNJA
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// BAGIAN 2: STATE DAN CONTROLLER Mengatur input username, password, dan kondisi loading
class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

// BAGIAN 3: PROSES LOGIN Mengirim username dan password ke API untuk proses autentikasi
  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);
    try {
      final result = await ApiService.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;
      if (result['success'] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Login gagal')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
// BAGIAN 4: MEMBERSIHKAN CONTROLLER Menghapus controller ketika halaman login ditutup
  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
// BAGIAN 5: UI FORM LOGIN Mengatur tampilan kolom input username dan password
  Widget _buildInputField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,           //menyembunyikan karakter yang diketik (password)
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: GemaColors.secondaryText,
          fontSize: 13,
        ),
        prefixIcon: Icon(icon, color: GemaColors.secondaryText, size: 20),
        filled: true,
        fillColor: GemaColors.background,
        hoverColor: const Color.fromARGB(255, 255, 251, 235),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8EAF0)),
        ),
        focusedBorder: OutlineInputBorder(                   //garis kuning saat mengklik kolom input
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: GemaColors.primaryYellow,
            width: 1.5,
          ),
        ),
      ),
    );
  }

// BAGIAN 6: MAIN LOGIN SCREEN Mengatur AppBar, informasi login, form, dan tombol masuk
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GemaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Login Admin',
          style: TextStyle(
            color: GemaColors.darkText,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: GemaColors.darkText),
      ),

      body: Center(                           //Konten Halaman Login
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [               //Ikon Admin
                Center(
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: GemaColors.lightYellow,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: GemaColors.darkText,
                      size: 35,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text('Selamat Datang, Admin!',        //Judul dan Deskripsi
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: GemaColors.darkText,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text('Silakan masuk untuk mengelola informasi GEMA UNJA.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: GemaColors.secondaryText,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 32),

                _buildInputField(                 // FORM LOGIN
                  label: 'Username',
                  icon: Icons.person_outline,
                  controller: _usernameController,
                ),

                const SizedBox(height: 16),

                _buildInputField(
                  label: 'Password',
                  icon: Icons.lock_outline,
                  controller: _passwordController,
                  obscureText: true,                  //sembunyikan karakter password aktif
                ),

                const SizedBox(height: 24),

                SizedBox(                       // Button Masuk
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GemaColors.primaryYellow,
                      foregroundColor: GemaColors.darkText,
                      disabledBackgroundColor: GemaColors.lightYellow,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: GemaColors.darkText,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Masuk',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
