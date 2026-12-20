import 'package:flutter/material.dart';
import '../models/information_model.dart';
import '../services/api_service.dart';
import '../main.dart';
import 'detail_screens.dart';
import 'login_screen.dart';

// BAGIAN 1: HOME SCREEN Halaman utama aplikasi GEMA UNJA
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// BAGIAN 2: STATE DAN CONTROLLER untuk menyimpan data dan mengatur interaksi UI
// Menampung data informasi yang diambil dari API Laravel
class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Information>> _futureInfos;
  final TextEditingController _searchController = TextEditingController(); // Controller untuk mengatur kolom pencarian
  final ScrollController _scrollController = ScrollController();           // Controller untuk mengatur scroll halaman utama
  final GlobalKey _categoryKey = GlobalKey();                              // Key untuk menuju bagian kategori ketika tombol Jelajahi diklik
  String? _selectedCategory; // Menyimpan kategori yang sedang dipilih
  String _searchQuery = '';  // Menyimpan kata yang diketik pada kolom pencarian
  // BAGIAN 4: DATA KATEGORI Mengatur nama dan ikon lima kategori informasi
  final List<Map<String, dynamic>> _categories = [
    {'name': 'Beasiswa', 'value': 'beasiswa', 'icon': Icons.school_outlined},
    {'name': 'Lomba', 'value': 'lomba', 'icon': Icons.emoji_events_outlined},
    {'name': 'UKM', 'value': 'ukm', 'icon': Icons.groups_outlined},
    {'name': 'Workshop','value': 'workshop','icon': Icons.co_present_outlined},
    {'name': 'Bootcamp','value': 'bootcamp','icon': Icons.rocket_launch_outlined},
  ];
  
  // BAGIAN 5: Mengambil data API ketika halaman pertama kali dibuka
  @override
  void initState() {
    super.initState();
    _futureInfos = ApiService.getInformations();}   // Memanggil API untuk mengambil seluruh informasi
  @override
  void dispose() {
    _searchController.dispose();                    // Membersihkan controller ketika halaman ditutup
    _scrollController.dispose();
    super.dispose();
  }
  // BAGIAN 6: LOAD DATA Digunakan untuk memuat ulang data dari API
  void _loadData() {
    setState(() {
      _futureInfos = ApiService.getInformations();
    });
  }
  // BAGIAN 7: NAVIGASI KE KATEGORI Mengarahkan halaman ke bagian kategori saat Jelajahi diklik
  void _scrollToCategories() {
    Scrollable.ensureVisible(
      _categoryKey.currentContext!,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }
  // BAGIAN 8: FORMAT TANGGAL Mengubah format tanggal dari YYYY-MM-DD menjadi DD/MM/YYYY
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
  // BAGIAN 9: WARNA BADGE KATEGORI Mengatur warna label kategori pada card informasi
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'beasiswa':
        return const Color(0xFFE8F0FF);
      case 'lomba':
        return const Color(0xFFFFF0D9);
      case 'ukm':
        return const Color(0xFFE6F6EC);
      case 'workshop':
        return const Color(0xFFF1E9FF);
      case 'bootcamp':
        return const Color(0xFFFFE9E9);
      default:
        return const Color(0xFFF0F0F0);
    }
  }
  // BAGIAN 10: FILTER INFORMASI Mengatur pencarian dan penyaringan berdasarkan kategori
  List<Information> _filterInformations(List<Information> items) {
    return items.where((info) {
      final matchesCategory =               // Filter berdasarkan kategori yang dipilih
          _selectedCategory == null ||
          info.jenisInformasi.toLowerCase() == _selectedCategory!.toLowerCase();
      final matchesSearch =                 // Filter berdasarkan nama informasi atau penyelenggara
          info.namaInformasi.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          info.penyelenggara.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }
  // BAGIAN 11: UI CARD KATEGORI Mengatur tampilan setiap kartu kategori
  Widget _buildCategoryCard(Map<String, dynamic> category) {
    final String categoryValue = category['value'];               // Mengambil nilai kategori yang sedang dipilih
    final bool isSelected = _selectedCategory == categoryValue;   // Mengecek apakah kategori ini sedang aktif
    return GestureDetector(
      onTap: () {               // Ketika kategori diklik, aktifkan atau reset filter
        setState(() {
          if (_selectedCategory == categoryValue) {
            _selectedCategory = null;
          } else {
            _selectedCategory = categoryValue;
          }
        });
      },
      child: Container(
        width: 112,
        margin: const EdgeInsets.only(right: 12),   
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(        // Tampilan kartu kategori
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(             // Border kuning ketika kategori dipilih
            color: isSelected ? GemaColors.primaryYellow : const Color(0xFFE8EAF0),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(    // Kotak kecil berwarna kuning untuk ikon kategori
                color: _getCategoryColor(categoryValue),
                shape: BoxShape.circle,
              ),
              child: Icon(category['icon'], color: GemaColors.darkText, size: 23),   // Ikon kategori
            ),
            const SizedBox(height: 10),
            Text(
              category['name'],   // Nama kategori
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: GemaColors.darkText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
  // BAGIAN 12: UI CARD INFORMASI Mengatur tampilan informasi terbaru dari API
  Widget _buildInformationCard(Information info) {
    bool isHovered = false;   // Menyimpan kondisi hover
    return StatefulBuilder(
      builder: (context, setHoverState) {
        return MouseRegion(
          cursor: SystemMouseCursors.click,   // Mengubah kursor menjadi tangan
          onEnter: (_) {                      // Kursor masuk ke card
            setHoverState(() => isHovered = true);
          },
          onExit: (_) {                       // Kursor keluar dari card
            setHoverState(() => isHovered = false);
          },
          child: GestureDetector(
            onTap: () {                      // Membuka halaman detail ketika card diklik
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailScreen(info: info)),
              );
            },
            child: AnimatedSlide(           // Card sedikit terangkat saat hover
              offset: isHovered ? const Offset(0, -0.03) : Offset.zero,
              duration: const Duration(milliseconds: 200),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(      // Desain card
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(           // Border berubah kuning saat hover
                    color: isHovered ? GemaColors.primaryYellow : const Color(0xFFE8EAF0),
                  ),
                  boxShadow: [                 // Bayangan bertambah saat hover
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isHovered ? 0.10 : 0.03,
                      ),
                      blurRadius: isHovered ? 16 : 8,
                      offset: Offset(0, isHovered ? 6 : 3),
                    ),
                  ],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(                     // Badge kategori dan ikon panah
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(info.jenisInformasi),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            info.jenisInformasi.toLowerCase() == 'ukm'
                                ? 'UKM'
                                : info.jenisInformasi[0].toUpperCase() +
                                      info.jenisInformasi
                                          .substring(1)
                                          .toLowerCase(),
                            style: const TextStyle(
                              color: GemaColors.darkText,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: GemaColors.secondaryText),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(                         // Judul informasi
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

                    Row(                        // Nama penyelenggara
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

                    Row(                      // Tanggal penutupan
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: GemaColors.secondaryText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Tutup: ${_formatDate(info.tanggalPenutupan)}',
                          style: const TextStyle(
                            color: GemaColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  // BAGIAN 13: KONTEN HALAMAN HOME Mengatur susunan banner, search, kategori, dan informasi
  Widget _buildHomeContent(List<Information> items) {
    final filteredItems = _filterInformations(items);   // Mengambil data yang sudah difilter
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        Container(                                    // UI 13.1: BANNER HALO MAHASISWA
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: GemaColors.lightYellow,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [const Text('Halo, Mahasiswa Unja!!',  // Judul banner
                style: TextStyle(
                  color: GemaColors.darkText,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Temukan berbagai informasi beasiswa, '   // Deskripsi banner
                'lomba, dan kegiatan menarik untuk '
                'mengembangkan potensimu.',
                style: TextStyle(color: GemaColors.darkText, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 16),
              ElevatedButton(                     // Tombol untuk menuju bagian kategori
                onPressed: _scrollToCategories,
                style: ElevatedButton.styleFrom(
                  backgroundColor: GemaColors.primaryYellow,
                  foregroundColor: GemaColors.darkText,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Jelajahi',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(                    // UI 13.2: SEARCH BAR
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8FA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {    // Memperbarui hasil pencarian ketika pengguna mengetik
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Cari informasi...',
              hintStyle: const TextStyle(color: GemaColors.secondaryText, fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: GemaColors.secondaryText),
              suffixIcon: _searchQuery.isNotEmpty   // Tombol hapus pencarian
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Container(                  // UI 13.3: KATEGORI INFORMASI lima kategori dalam bentuk horizontal
          key: _categoryKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [const Text('Kategori Informasi',    // Judul bagian kategori
                style: TextStyle(
                  color: GemaColors.darkText,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(         // Daftar kategori yang bisa digeser ke samping
                height: 112,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    return _buildCategoryCard(_categories[index]);
                  },
                ),
              ),
              if (_selectedCategory != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategory = null;
                        });
                      },
                      child: const Text('Tampilkan semua kategori',
                        style: TextStyle(color: GemaColors.darkText, fontSize: 10),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // UI 13.4: INFORMASI TERBARU informasi yang diperoleh dari API
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Informasi Terbaru',
              style: TextStyle(
                color: GemaColors.darkText,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('${filteredItems.length} informasi',   // Menampilkan jumlah informasi
              style: const TextStyle(color: GemaColors.secondaryText, fontSize: 11),
            ),
          ],
        ),

        const SizedBox(height: 14),
        if (filteredItems.isNotEmpty)   // Jika informasi tersedia, tampilkan card
          ...filteredItems.map((info) => _buildInformationCard(info))
        else                            // Jika tidak ada informasi yang sesuai pencarian/filter
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              children: [
                Icon(Icons.search_off, size: 40, color: GemaColors.secondaryText),
                SizedBox(height: 10),
                Text('Informasi tidak ditemukan',
                  style: TextStyle(
                    color: GemaColors.darkText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 5),
                Text('Coba gunakan kata kunci atau kategori lain.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: GemaColors.secondaryText, fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    );
  }
  // BAGIAN 14: MAIN HOME SCREEN Mengatur Scaffold, AppBar, RefreshIndicator, FutureBuilder, loading, dan error
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,    // Warna background halaman
      appBar: AppBar(                     // UI 14.1: APP BAR / HEADER GEMA UNJA dan tombol Login Admin
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('GEMA UNJA',
          style: TextStyle(
            color: GemaColors.darkText,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [                       // Tombol Login Admin di bagian kanan header
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(         // Membuka halaman login admin
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ).then((_) => _loadData());
              },
              icon: const Icon(Icons.admin_panel_settings, size: 18),
              label: const Text('Login Admin'),
              style: ElevatedButton.styleFrom(
                backgroundColor: GemaColors.primaryYellow,
                foregroundColor: GemaColors.darkText,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
      // UI 14.2: REFRESH INDICATOR Memungkinkan pengguna menarik halaman ke bawah untuk memuat ulang data informasi
      body: RefreshIndicator(
        onRefresh: () async {
          _loadData();
          await _futureInfos;
        },
        child: FutureBuilder<List<Information>>(                          // UI 14.3: FUTURE BUILDER Mengatur proses pengambilan data dari API
          future: _futureInfos,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {    // UI 14.4: LOADING Ditampilkan ketika data sedang dimuat
              return const Center(
                child: CircularProgressIndicator(color: GemaColors.primaryYellow),
              );
            }
            if (snapshot.hasError) {                                      // UI 14.5: ERROR Ditampilkan jika gagal mengambil data dari API
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 100),
                  const Icon(
                    Icons.error_outline,
                    size: 50,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  Text('Gagal memuat data:\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: GemaColors.darkText),
                  ),
                  const SizedBox(height: 16),
                  Center(                     // Tombol untuk mencoba mengambil data kembali
                    child: ElevatedButton(
                      onPressed: _loadData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: GemaColors.primaryYellow,
                        foregroundColor: GemaColors.darkText,
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                  ),
                ],
              );
            }

            final items = snapshot.data ?? [];  // Mengambil data yang berhasil diperoleh dari API
            return _buildHomeContent(items);    // Mwnampilkan isi home : Banner, search, kategori, dan informasi terbaru
          },
        ),
      ),
    );
  }
}
