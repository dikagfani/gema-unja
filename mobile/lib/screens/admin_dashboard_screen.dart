import 'package:flutter/material.dart';
import 'package:mobile/screens/home_screens.dart';
import '../models/information_model.dart';
import '../services/api_service.dart';
import '../main.dart';
import 'admin_form_screen.dart';
import 'login_screen.dart';

// BAGIAN 1: Halaman utama admin untuk mengelola informasi GEMA UNJA
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _GemaAdminPanelState();
}
// BAGIAN 2: State dan Controller
class _GemaAdminPanelState extends State<AdminDashboardScreen> {
  bool _sedangMemuat = true; // Menyimpan status loading halaman
  String? _pesanKendala; // Menyimpan pesan error jika API gagal
  List<Information> _daftarInfo = []; // Menyimpan seluruh data informasi

// BAGIAN 3: INIT STATE Mengatur proses awal ketika halaman dashboard dibuka
  @override
  void initState() {
    super.initState();
    _ambilDataTerbaru(); // Memanggil API untuk mengambil data informasi
  }
// BAGIAN 4: Mengambil seluruh data informasi dari API Laravel
  Future<void> _ambilDataTerbaru() async {
    setState(() {
      _sedangMemuat = true;
      _pesanKendala = null;
    });
    try {
      final hasil = await ApiService.getInformations();
      if (!mounted) return;
      setState(() {
        _daftarInfo = hasil;
        _sedangMemuat = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _pesanKendala = 'Gagal memuat data GEMA UNJA: $err';
        _sedangMemuat = false;
      });
    }
  }
// BAGIAN 5: Membuka halaman untuk menambahkan informasi baru
  Future<void> _bukaFormTambah() async {
    final adaPerubahan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AdminFormScreen()),
    );
    if (adaPerubahan == true) {
      _ambilDataTerbaru();
    }
  }
// BAGIAN 6: Membuka halaman Form Edit untuk mengubah informasi yang dipilih
  Future<void> _bukaFormEdit(Information item) async {
    final adaPerubahan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AdminFormScreen(information: item)),
    );
    if (adaPerubahan == true) {
      _ambilDataTerbaru();
    }
  }
// BAGIAN 7: Menampilkan konfirmasi sebelum menghapus data
  Future<void> _konfirmasiDanHapus(Information item) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Hapus Informasi?'),
        content: Text('Yakin ingin menghapus "${item.namaInformasi}" dari daftar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (setuju != true || item.id == null) return;
    try {
      await ApiService.deleteInformation(item.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${item.namaInformasi}" berhasil dihapus.')),
      );

      _ambilDataTerbaru();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: $err'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

// BAGIAN 8: Logout Admin Mengakhiri sesi admin dan kembali ke halaman login
  Future<void> _keluarAdmin() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }
// BAGIAN 9: FORMAT TANGGAL Mengubah format tanggal YYYY-MM-DD menjadi DD/MM/YYYY
  String _formatDate(String date) {
    try {
      final parsedDate = DateTime.parse(date);

      return '${parsedDate.day.toString().padLeft(2, '0')}/'
          '${parsedDate.month.toString().padLeft(2, '0')}/'
          '${parsedDate.year}';
    } catch (e) {
      return date;
    }
  }
// BAGIAN 10: FORMAT KATEGORI Mengatur penulisan nama tag seperti Home Screen
  String _formatKategori(String kategori) {
    if (kategori.toLowerCase() == 'ukm') {
      return 'UKM';
    }
    if (kategori.isEmpty) {
      return kategori;
    }
    return kategori[0].toUpperCase() + kategori.substring(1).toLowerCase();
  }

// BAGIAN 11: STATUS PENDAFTARAN Menentukan status berdasarkan tanggal penutupan
  String _getStatusPendaftaran(String tanggalPenutupan) {
    final tanggalTutup = DateTime.parse(tanggalPenutupan);
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final batasTanggal = DateTime(
      tanggalTutup.year,
      tanggalTutup.month,
      tanggalTutup.day,
    );

    if (hariIni.isAfter(batasTanggal)) {
      return 'Tutup';
    }
    return 'Buka';
  }
// BAGIAN 12: UI CARD INFORMASI ADMIN
  Widget _buildAdminInformationCard(Information info) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EAF0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(                                // Tag Kategori
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: GemaColors.getCategoryColor(info.jenisInformasi),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _formatKategori(info.jenisInformasi),
                  style: const TextStyle(
                    color: GemaColors.darkText,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Row(             
                children: [
                  IconButton(                   // Button Edit Informasi
                    tooltip: 'Edit',
                    onPressed: () => _bukaFormEdit(info),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: GemaColors.darkText,
                      size: 20,
                    ),
                  ),
                  IconButton(                   // Button Hapus 
                    tooltip: 'Hapus',
                    onPressed: () => _konfirmasiDanHapus(info),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(                               // Judul Informasi
            info.namaInformasi,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GemaColors.darkText,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Row(                                // Nama Penyelenggara
            children: [
              const Icon(
                Icons.business_outlined,
                size: 15,
                color: GemaColors.secondaryText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  info.penyelenggara,
                  style: const TextStyle(
                    color: GemaColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(                                // Tanggal Penutupan
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: GemaColors.secondaryText,
              ),
              const SizedBox(width: 6),
              Text(
                '${_getStatusPendaftaran(info.tanggalPenutupan)}: ${_formatDate(info.tanggalPenutupan)}',
                style: TextStyle(
                  color: _getStatusPendaftaran(info.tanggalPenutupan) == 'Buka'
                      ? Colors.green
                      : Colors.red,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
// BAGIAN 13: KONTEN DASHBOARD ADMIN (Mengatur judul halaman, tombol tambah, jumlah informasi, dan daftar card)
  Widget _bangunIsiHalaman() {
    if (_sedangMemuat) {                    // Loading saat halaman memuat
      return const Center(
        child: CircularProgressIndicator(color: GemaColors.primaryYellow),
      );
    }
    if (_pesanKendala != null) {            // Error ditampilkan ketika gagal mengambil data dari API
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 45,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(_pesanKendala!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _ambilDataTerbaru,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _ambilDataTerbaru,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text('Kelola Informasi',
                  style: TextStyle(
                    color: GemaColors.darkText,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ElevatedButton.icon(                      // Button Tambah Informasi
                onPressed: _bukaFormTambah,
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Tambah',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: GemaColors.primaryYellow,
                  foregroundColor: GemaColors.darkText,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          if (_daftarInfo.isNotEmpty)             // Menampilkan Card Informasi
            ..._daftarInfo.map((info) => _buildAdminInformationCard(info))
          else                                    // Kondisi saat belum ada informasi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F8FA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 40,
                    color: GemaColors.secondaryText,
                  ),
                  SizedBox(height: 10),
                  Text('Belum ada informasi',
                    style: TextStyle(
                      color: GemaColors.darkText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text('Tekan tombol Tambah untuk menambahkan informasi baru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: GemaColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

// BAGIAN 14: MAIN DASHBOARD ADMIN (Mengatur Scaffold, AppBar, tombol refresh, logout, dan konten dashboard)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GemaColors.background,
      appBar: AppBar(
        backgroundColor: GemaColors.background,
        foregroundColor: GemaColors.darkText,
        elevation: 0,
        title: const Text('Dashboard Admin GEMA UNJA',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(                       // Tombol Muat Ulang
            tooltip: 'Muat Ulang',
            onPressed: _ambilDataTerbaru,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(                       // Tombol Logout
            tooltip: 'Logout',
            onPressed: _keluarAdmin,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: _bangunIsiHalaman(),
    );
  }
}
