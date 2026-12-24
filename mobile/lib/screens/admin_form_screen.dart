import 'package:flutter/material.dart';
import '../main.dart';
import '../models/information_model.dart';
import '../services/api_service.dart';

//BAGIAN 1 : Halaman Form Tambah & Edit Informasi
class AdminFormScreen extends StatefulWidget {
  final Information? information;

  const AdminFormScreen({super.key, this.information});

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

  bool get _isEditMode => widget.information != null;

  @override
  void initState() {
    super.initState();
    final info = widget.information;
    if (info != null) {
      _jenisCtrl.text = info.jenisInformasi;
      _namaCtrl.text = info.namaInformasi;
      _penyelenggaraCtrl.text = info.penyelenggara;
      _deskripsiCtrl.text = info.deskripsi;
      _benefitCtrl.text = info.benefit;
      _syaratCtrl.text = info.persyaratan;
      _bukaCtrl.text = _formatTanggalInput(info.tanggalPembukaan);
      _tutupCtrl.text = _formatTanggalInput(info.tanggalPenutupan);
      _daftarCtrl.text = info.tautanPendaftaran;
      _sosmedCtrl.text = info.tautanMediaSosial;
    }
  }

// Format tanggal API menjadi DD-MM-YYYY
String _formatTanggalInput(String tanggal) {
  if (tanggal.isEmpty) return '';
  final date = DateTime.parse(tanggal);

  return '${date.day.toString().padLeft(2, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.year}';
}
  @override
  void dispose() {
    _jenisCtrl.dispose();
    _namaCtrl.dispose();
    _penyelenggaraCtrl.dispose();
    _deskripsiCtrl.dispose();
    _benefitCtrl.dispose();
    _syaratCtrl.dispose();
    _bukaCtrl.dispose();
    _tutupCtrl.dispose();
    _daftarCtrl.dispose();
    _sosmedCtrl.dispose();
    super.dispose();
  }

//BAGIAN 3 : Proses Penyimpanan Informasi (Tambah / Edit ke API)
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final info = Information(
      id: widget.information?.id,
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
      final res = _isEditMode
          ? await ApiService.updateInformation(
              widget.information!.id!,
              {
                'jenis_informasi': info.jenisInformasi,
                'nama_informasi': info.namaInformasi,
                'penyelenggara': info.penyelenggara,
                'deskripsi': info.deskripsi,
                'benefit': info.benefit,
                'persyaratan': info.persyaratan,
                'tanggal_pembukaan': info.tanggalPembukaan,
                'tanggal_penutupan': info.tanggalPenutupan,
                'tautan_pendaftaran': info.tautanPendaftaran,
                'tautan_media_sosial': info.tautanMediaSosial,
              },
            )
          : await ApiService.createInformation(info);

      if (!mounted) return;
      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode
                  ? 'Berhasil memperbarui informasi!'
                  : 'Berhasil menambahkan informasi!',
            ),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Gagal menyimpan informasi. Silakan coba lagi.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi Kesalahan: $e')),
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
        style: const TextStyle(
          fontSize: 14,
          color: GemaColors.darkText,
        ),
        cursorColor: GemaColors.primaryYellow,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: GemaColors.darkText,
            fontSize: 12,
          ),
          floatingLabelStyle: const TextStyle(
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

  // Dropdown Jenis Informasi
  
// Dropdown Jenis Informasi menggunakan Bottom Sheet
  Widget _dropdownJenis(String label, TextEditingController ctrl) {
    const jenisList = ['beasiswa', 'lomba', 'bootcamp', 'ukm', 'workshop'];
    String formatJenis(String jenis) {
      return jenis == 'ukm'
          ? 'UKM'
          : jenis[0].toUpperCase() + jenis.substring(1);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FormField<String>(
        initialValue: jenisList.contains(ctrl.text) ? ctrl.text : null,
        validator: (value) {
          return value == null ? '$label wajib dipilih' : null;
        },
        builder: (field) {
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final pilihan = await showModalBottomSheet<String>(
                context: context,
                backgroundColor: GemaColors.background,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) {
                  return SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Pilih Jenis Informasi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: GemaColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 12),...jenisList.map((jenis) {
                            final terpilih = field.value == jenis;
                            return ListTile(
                              title: Text(
                                formatJenis(jenis),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: GemaColors.darkText,
                                ),
                              ),
                              selected: terpilih,
                              selectedTileColor: GemaColors.lightYellow,
                              hoverColor: const Color.fromARGB(255,255,251,235,),
                              trailing: terpilih
                                  ? const Icon(
                                      Icons.check,
                                      color: GemaColors.darkText,
                                    )
                                  : null,
                              onTap: () {
                                Navigator.pop(context, jenis);
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              );

              if (pilihan != null) {
                field.didChange(pilihan);
                ctrl.text = pilihan;
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(
                  color: GemaColors.darkText,
                  fontSize: 12,
                ),
                floatingLabelStyle: const TextStyle(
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
                suffixIcon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: GemaColors.secondaryText,
                ),
                errorText: field.errorText,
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
              ),
              child: Text(
                field.value == null ? '' : formatJenis(field.value!),
                style: const TextStyle(
                  fontSize: 14,
                  color: GemaColors.darkText,
                ),
              ),
            ),
          );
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
        title: Text(
          _isEditMode ? 'Edit Informasi (Admin)' : 'Tambah Informasi (Admin)',
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ApiService.logout();
              if (!context.mounted) return;
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  _isEditMode ? 'Edit Informasi' : 'Tambah Informasi Baru',
                  style: const TextStyle(
                    color: GemaColors.darkText,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isEditMode
                      ? 'Perbarui data yang diperlukan lalu tekan simpan perubahan'
                      : 'Lengkapi formulir berikut untuk menambahkan informasi ke GEMA UNJA',
                  style: const TextStyle(
                    color: GemaColors.secondaryText,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),

                // FORM DATA INFORMASI
                _dropdownJenis('Jenis Informasi', _jenisCtrl),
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

                SizedBox(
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
                        : Text(
                            _isEditMode ? 'Simpan Perubahan' : 'Simpan Informasi',
                            style: const TextStyle(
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