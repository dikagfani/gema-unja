import 'package:flutter/material.dart';
import '../models/information_model.dart';

class DetailScreen extends StatelessWidget {
  final Information info;
  const DetailScreen({super.key, required this.info});

  Widget _section(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 4),
          Text(content.isEmpty ? '-' : content),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(info.jenisInformasi.toUpperCase())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              info.namaInformasi,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('Penyelenggara: ${info.penyelenggara}',
                style: TextStyle(color: Colors.grey[700])),
            const Divider(height: 24),
            _section('Deskripsi', info.deskripsi),
            _section('Benefit', info.benefit),
            _section('Persyaratan', info.persyaratan),
            _section('Jadwal', '${info.tanggalPembukaan} s/d ${info.tanggalPenutupan}'),
            _section('Tautan Pendaftaran', info.tautanPendaftaran),
            _section('Media Sosial', info.tautanMediaSosial),
          ],
        ),
      ),
    );
  }
}