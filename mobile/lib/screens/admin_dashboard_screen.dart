import 'package:flutter/material.dart';

import '../models/information_model.dart';
import '../services/api_service.dart';
import 'admin_form_screen.dart';
import 'login_screen.dart';

/// Halaman utama admin untuk mengelola daftar informasi GEMA UNJA.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _GemaAdminPanelState();
}

class _GemaAdminPanelState extends State<AdminDashboardScreen> {
  final ApiService apiService = ApiService();

  bool _sedangMemuat = true;
  String? _pesanKendala;
  List<Information> _daftarInfo = [];

  @override
  void initState() {
    super.initState();
    _ambilDataTerbaru();
  }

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

  Future<void> _bukaFormTambah() async {
    final adaPerubahan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminFormScreen(),
      ),
    );
    if (adaPerubahan == true) {
      _ambilDataTerbaru();
    }
  }

  Future<void> _bukaFormEdit(Information item) async {
    final adaPerubahan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminFormScreen(information: item),
      ),
    );
    if (adaPerubahan == true) {
      _ambilDataTerbaru();
    }
  }

  Future<void> _konfirmasiDanHapus(Information item) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Hapus Informasi?'),
        content: Text(
          'Yakin ingin menghapus "${item.namaInformasi}" dari daftar?',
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

  Future<void> _keluarAdmin() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Widget _bangunIsiHalaman() {
    if (_sedangMemuat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_pesanKendala != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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

    if (_daftarInfo.isEmpty) {
      return const Center(
        child: Text('Belum ada informasi. Tekan tombol Tambah untuk memulai.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _ambilDataTerbaru,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: _daftarInfo.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final item = _daftarInfo[index];
          return Card(
            elevation: 1.5,
            child: ListTile(
              title: Text(
                item.namaInformasi,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${item.jenisInformasi} • ${item.penyelenggara}\n'
                  'Tutup: ${item.tanggalPenutupan}',
                ),
              ),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 4,
                children: [
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                    onPressed: () => _bukaFormEdit(item),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _konfirmasiDanHapus(item),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin GEMA UNJA'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            onPressed: _ambilDataTerbaru,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _keluarAdmin,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _bangunIsiHalaman(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormTambah,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}