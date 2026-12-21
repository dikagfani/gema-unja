import 'package:flutter/material.dart';
import '../main.dart';
import '../models/information_model.dart';
import '../services/api_service.dart';

//BAGIAN 1 : Halaman Form Tambah Informasi
class AdminFormScreen extends StatefulWidget {
  const AdminFormScreen({super.key});

  @override
  State<AdminFormScreen> createState() => _AdminFormScreenState();
}

//BAGIAN 2 : State dan Controller (Mengatur input data informasi dan kondisi penyimpanan)
class _AdminFormScreenState extends State<AdminFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jenisCtrl = TextEditingController(text: 'lomba');
  final _namaCtrl = TextEditingController();
  final _penyelenggaraCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _benefitCtrl = TextEditingController();
  final _syaratCtrl = TextEditingController();
  final _bukaCtrl = TextEditingController(text: '10-01-2027');
  final _tutupCtrl = TextEditingController(text: '29-02-2027');
  final _daftarCtrl = TextEditingController();
  final _sosmedCtrl = TextEditingController();
  bool _isSaving = false;

//BAGIAN 3 : Proses Penyimpanan Informasi (Mengirim Data Informasi ke API)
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
//BAGIAN 4: UI FORM INPUT (Mengatur tampilan kolom input)
  Widget _field(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        style: const TextStyle(                   //Teks Input
          fontSize: 14, 
          color: GemaColors.darkText
          ),
        cursorColor: GemaColors.primaryYellow,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(            //Teks Label
            color: GemaColors.darkText,
            fontSize: 12,
          ),
          floatingLabelStyle: const TextStyle(    //Teks Label di atas
            color: GemaColors.darkText,
            fontSize: 12,
          ),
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
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: GemaColors.primaryYellow,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
          ),
        ),
        validator: (v) {
          return (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;
        },
      ),
    );
  }
//BAGIAN 5: MAIN ADMIN FORM SCREEN (Mengatur AppBar, form, dan tombol simpan)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GemaColors.background,
      appBar: AppBar(
        backgroundColor: GemaColors.background,
        elevation: 0,
        title: const Text('Tambah Informasi (Admin)'),
        actions: [                                      //Action Icon Logout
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

      body: Center(                   //Form Admin
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text('Tambah Informasi Baru',     // Judul dan Deskripsi Form
                  style: TextStyle(
                    color: GemaColors.darkText,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Lengkapi formulir berikut untuk menambahkan informasi ke GEMA UNJA',
                  style: TextStyle(
                    color: GemaColors.secondaryText,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 28),

                // FORM DATA INFORMASI
                _field('Jenis Informasi(Beasiswa, Lomba, UKM, Bootcamp)', _jenisCtrl),
                _field('Nama Informasi', _namaCtrl),
                _field('Penyelenggara', _penyelenggaraCtrl),
                _field('Deskripsi', _deskripsiCtrl, maxLines: 3),
                _field('Benefit', _benefitCtrl, maxLines: 2),
                _field('Persyaratan', _syaratCtrl, maxLines: 2),
                // FORM TANGGAL
                _field('Tanggal Pembukaan (DD-MM-YYYY)', _bukaCtrl),
                _field('Tanggal Penutupan (DD-MM-YYYY)', _tutupCtrl),
                // FORM TAUTAN
                _field('Tautan Pendaftaran', _daftarCtrl),
                _field('Tautan Media Sosial', _sosmedCtrl),

                const SizedBox(height: 8),

                SizedBox(                // Button Simpan
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GemaColors.primaryYellow,
                      foregroundColor: GemaColors.darkText,
                      disabledBackgroundColor: GemaColors.lightYellow,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: GemaColors.darkText,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Simpan Informasi',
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
