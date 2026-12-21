import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';
import '../models/information_model.dart';

class DetailScreen extends StatelessWidget {
  final Information info;
  const DetailScreen({super.key, required this.info});

//BAGIAN 1 : Widget Rincian Informasi
  Widget _section(String title, String content, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: GemaColors.darkText, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: GemaColors.darkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            content.isEmpty ? '-' : content,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: GemaColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

//BAGIAN 2 : FORMAT TANGGAL Mengubah format tanggal dari YYYY-MM-DD menjadi DD/MM/YYYY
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

//BAGIAN 3 : Buka Tautan
  Future<void> _openLink(BuildContext context, String link) async {
    if (link.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan belum tersedia.')));
      return;
    }
    String url = link.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';             // Menambahkan https jika belum ada
    }
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAuthority) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Tautan tidak valid.')));
      return;
    }
    final success = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka tautan.')),
      );
    }
  }

//BAGIAN 4 : Button Tautan
  Widget _linkButton({
    required String title,
    required IconData icon,
    required VoidCallback onPressed,
    bool filled = false,
  }) {
    return Expanded(
      child: SizedBox(
        height: 48,
        child: filled
            ? ElevatedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 18),
                label: Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold),),
                style: ElevatedButton.styleFrom(
                  backgroundColor: GemaColors.primaryYellow,
                  foregroundColor: GemaColors.darkText,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 18),
                label: Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold),),
                style: OutlinedButton.styleFrom(
                  foregroundColor: GemaColors.darkText,
                  side: const BorderSide(color: GemaColors.primaryYellow),
                  overlayColor: GemaColors.primaryYellow,       //warna saat hover
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
      ),
    );
  }

//BAGIAN 5 : Susunan UI yang Tampil di detail.screens
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          info.jenisInformasi.toUpperCase(),
          style: const TextStyle(
            color: GemaColors.darkText,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        backgroundColor: GemaColors.background,
        foregroundColor: GemaColors.darkText,
        elevation: 0,
      ),

      body: SingleChildScrollView(                
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(                           // Card Bagian Informasi Utama
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: GemaColors.lightYellow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: GemaColors.getCategoryColor(info.jenisInformasi),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      info.jenisInformasi.toLowerCase() == 'ukm'
                          ? 'UKM'
                          : info.jenisInformasi[0].toUpperCase() +
                                info.jenisInformasi.substring(1).toLowerCase(),
                      style: const TextStyle(
                        color: GemaColors.darkText,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  Text(info.namaInformasi,            // Nama Informasi
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: GemaColors.darkText,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(                                // Nama Penyelenggara
                    children: [
                      const Icon(
                        Icons.business_outlined,
                        size: 18,
                        color: GemaColors.secondaryText,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text('Penyelenggara: ${info.penyelenggara}',
                          style: const TextStyle(
                            color: GemaColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(                            // Card Detail Informasi
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: GemaColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Detail Informasi',        //Judul Detail Informasi
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: GemaColors.darkText,
                    ),
                  ),

                const SizedBox(height: 20),

                const Divider(
                    color: Color(0xFFE5E7EB),       //Garis pemisah
                    thickness: 1,
                    height: 1,
                  ),

                  const SizedBox(height: 20),

                //Rincian Informasi
                _section('Deskripsi', info.deskripsi, Icons.description_outlined),
                _section('Benefit', info.benefit, Icons.card_giftcard_outlined),
                _section('Persyaratan', info.persyaratan, Icons.checklist_outlined),
                _section('Jadwal','${_formatDate(info.tanggalPembukaan)} s/d ${_formatDate(info.tanggalPenutupan)}',
                  Icons.calendar_month_outlined,
                ),
              ],
            ),
          ),

            const SizedBox(height: 20),

            //Button Media Sosial dan Pendaftaran
            Row(
              children: [
                _linkButton(
                  title: 'Media Sosial',
                  icon: Icons.public,
                  onPressed: () => _openLink(context, info.tautanMediaSosial),
                ),
                const SizedBox(width: 14),

                _linkButton(
                  title: 'Pendaftaran',
                  icon: Icons.open_in_new,
                  filled: true,
                  onPressed: () => _openLink(context, info.tautanPendaftaran),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
