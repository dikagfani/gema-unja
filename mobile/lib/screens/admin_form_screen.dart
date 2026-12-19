import 'package:flutter/material.dart';
import '../models/information_model.dart';
import '../services/api_service.dart';

class AdminFormScreen extends StatefulWidget {
  const AdminFormScreen({super.key});

  @override
  State<AdminFormScreen> createState() => _AdminFormScreenState();
}

class _AdminFormScreenState extends State<AdminFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jenisCtrl = TextEditingController(text: 'lomba');
  final _namaCtrl = TextEditingController();
  final _penyelenggaraCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _benefitCtrl = TextEditingController();
  final _syaratCtrl = TextEditingController();
  final _bukaCtrl = TextEditingController(text: '2027-01-10');
  final _tutupCtrl = TextEditingController(text: '2027-02-28');
  final _daftarCtrl = TextEditingController();
  final _sosmedCtrl = TextEditingController();
  bool _isSaving = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final info = Information(
      jenisInformasi: _jenisCtrl.text.trim(),
      namaInformasi: _namaCtrl.text.trim(),
      penyelenggara: _penyelenggaraCtrl.text.trim(),
      deskripsi: _deskripsiCtrl.text.trim(),
      benefit: _benefitCtrl.text.trim(),
      persyaratan: _syaratCtrl.text.trim(),
      tanggalPembukaan: _bukaCtrl.text.trim(),
      tanggalPenutupan: _tutupCtrl.text.trim(),
      tautanPendaftaran: _daftarCtrl.text.trim(),
      tautanMediaSosial: _sosmedCtrl.text.trim(),
    );

    try {
      final res = await ApiService.createInformation(info);
      if (!mounted) return;
      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berhasil menambahkan informasi!')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Gagal menyimpan data')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _field(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (v) => (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Informasi (Admin)'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ApiService.logout();
              if (!mounted) return;
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field('Jenis Informasi (lomba/ukm/beasiswa)', _jenisCtrl),
            _field('Nama Informasi', _namaCtrl),
            _field('Penyelenggara', _penyelenggaraCtrl),
            _field('Deskripsi', _deskripsiCtrl, maxLines: 3),
            _field('Benefit', _benefitCtrl, maxLines: 2),
            _field('Persyaratan', _syaratCtrl, maxLines: 2),
            _field('Tanggal Pembukaan (YYYY-MM-DD)', _bukaCtrl),
            _field('Tanggal Penutupan (YYYY-MM-DD)', _tutupCtrl),
            _field('Tautan Pendaftaran', _daftarCtrl),
            _field('Tautan Media Sosial', _sosmedCtrl),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Simpan Informasi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}