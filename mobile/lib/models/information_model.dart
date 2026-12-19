class Information {
  final int? id;
  final String jenisInformasi;
  final String namaInformasi;
  final String penyelenggara;
  final String deskripsi;
  final String benefit;
  final String persyaratan;
  final String tanggalPembukaan;
  final String tanggalPenutupan;
  final String tautanPendaftaran;
  final String tautanMediaSosial;

  Information({
    this.id,
    required this.jenisInformasi,
    required this.namaInformasi,
    required this.penyelenggara,
    required this.deskripsi,
    required this.benefit,
    required this.persyaratan,
    required this.tanggalPembukaan,
    required this.tanggalPenutupan,
    required this.tautanPendaftaran,
    required this.tautanMediaSosial,
  });

  factory Information.fromJson(Map<String, dynamic> json) {
    return Information(
      id: json['id'],
      jenisInformasi: json['jenis_informasi'] ?? '',
      namaInformasi: json['nama_informasi'] ?? '',
      penyelenggara: json['penyelenggara'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      benefit: json['benefit'] ?? '',
      persyaratan: json['persyaratan'] ?? '',
      tanggalPembukaan: json['tanggal_pembukaan'] ?? '',
      tanggalPenutupan: json['tanggal_penutupan'] ?? '',
      tautanPendaftaran: json['tautan_pendaftaran'] ?? '',
      tautanMediaSosial: json['tautan_media_sosial'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jenis_informasi': jenisInformasi,
      'nama_informasi': namaInformasi,
      'penyelenggara': penyelenggara,
      'deskripsi': deskripsi,
      'benefit': benefit,
      'persyaratan': persyaratan,
      'tanggal_pembukaan': tanggalPembukaan,
      'tanggal_penutupan': tanggalPenutupan,
      'tautan_pendaftaran': tautanPendaftaran,
      'tautan_media_sosial': tautanMediaSosial,
    };
  }
}
