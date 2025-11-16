import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({super.key});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<FAQItem> _filteredFAQs = [];
  String _selectedCategory = 'all';

  final List<FAQItem> _faqs = [
    // Aplikasi Umum
    FAQItem(
      category: 'app',
      question: 'Apa itu Smart Waste Application?',
      answer:
          'Smart Waste Application adalah aplikasi mobile yang membantu pengguna dalam mengelola sampah dengan lebih efisien. Aplikasi ini menyediakan fitur pemindaian sampah, edukasi daur ulang, dan informasi lokasi pembuangan sampah terdekat.',
    ),
    FAQItem(
      category: 'app',
      question: 'Bagaimana cara menggunakan aplikasi ini?',
      answer:
          '1. Buka aplikasi dan pilih fitur yang ingin digunakan\n2. Untuk memindai sampah, gunakan fitur scan dan arahkan kamera ke sampah\n3. Untuk mencari lokasi pembuangan, gunakan fitur FAQ\n4. Untuk edukasi, baca artikel dan tips di halaman beranda',
    ),
    FAQItem(
      category: 'app',
      question: 'Apakah aplikasi ini gratis?',
      answer:
          'Ya, Smart Waste Application sepenuhnya gratis untuk digunakan. Tidak ada biaya tersembunyi atau langganan berbayar.',
    ),
    FAQItem(
      category: 'app',
      question: 'Bagaimana cara mengupdate aplikasi?',
      answer:
          'Aplikasi akan otomatis mengupdate melalui Google Play Store atau App Store. Pastikan Anda mengaktifkan auto-update di pengaturan toko aplikasi.',
    ),

    // Sampah dan Daur Ulang
    FAQItem(
      category: 'waste',
      question: 'Apa saja jenis sampah yang bisa didaur ulang?',
      answer:
          'Sampah yang bisa didaur ulang meliputi:\n• Plastik (botol, kemasan)\n• Kertas dan kardus\n• Kaca (botol, gelas)\n• Logam (kaleng, aluminium)\n• Tekstil (pakaian bekas)\n• Sampah organik (untuk kompos)',
    ),
    FAQItem(
      category: 'waste',
      question: 'Bagaimana cara memisahkan sampah dengan benar?',
      answer:
          'Pisahkan sampah berdasarkan jenisnya:\n• Sampah Organik: sisa makanan, daun, kulit buah\n• Sampah Anorganik: plastik, kertas, kaca, logam\n• Sampah B3: baterai, obat-obatan, cat\n• Sampah Residu: popok, tisu, kertas tisu',
    ),
    FAQItem(
      category: 'waste',
      question: 'Apa itu 3R dalam pengelolaan sampah?',
      answer:
          '3R adalah prinsip pengelolaan sampah:\n• Reduce (Kurangi): kurangi produksi sampah\n• Reuse (Gunakan Ulang): gunakan kembali barang yang masih bisa dipakai\n• Recycle (Daur Ulang): olah sampah menjadi produk baru',
    ),
    FAQItem(
      category: 'waste',
      question: 'Berapa lama waktu dekomposisi berbagai jenis sampah?',
      answer:
          '• Kertas: 2-5 bulan\n• Kulit jeruk: 6 bulan\n• Karton: 2 bulan\n• Filter rokok: 1-2 tahun\n• Kantong plastik: 10-20 tahun\n• Botol plastik: 450 tahun\n• Kaca: 1 juta tahun',
    ),

    // Teknis
    FAQItem(
      category: 'technical',
      question: 'Aplikasi tidak bisa memindai sampah, kenapa?',
      answer:
          'Pastikan:\n• Kamera memiliki izin akses\n• Cahaya cukup terang\n• Objek sampah jelas terlihat\n• Aplikasi sudah diupdate ke versi terbaru\n• Restart aplikasi jika masalah berlanjut',
    ),
    FAQItem(
      category: 'technical',
      question: 'Aplikasi sering crash atau error, bagaimana mengatasinya?',
      answer:
          'Coba langkah berikut:\n1. Tutup aplikasi dan buka kembali\n2. Restart perangkat\n3. Update aplikasi ke versi terbaru\n4. Hapus cache aplikasi\n5. Hubungi tim support jika masalah berlanjut',
    ),
    FAQItem(
      category: 'technical',
      question: 'Bagaimana cara mengaktifkan notifikasi?',
      answer:
          '1. Buka Pengaturan perangkat\n2. Pilih Aplikasi > Smart Waste\n3. Aktifkan Notifikasi\n4. Atau buka aplikasi > Menu > Pengaturan > Notifikasi',
    ),

    // Lokasi dan Layanan
    FAQItem(
      category: 'location',
      question: 'Di mana saya bisa membuang sampah daur ulang?',
      answer:
          'Anda bisa membuang sampah daur ulang di:\n• Bank Sampah terdekat\n• TPS 3R (Tempat Pengelolaan Sampah)\n• Pusat daur ulang\n• Drop point sampah\n• Layanan pickup sampah',
    ),
    FAQItem(
      category: 'location',
      question: 'Apakah ada layanan pickup sampah?',
      answer:
          'Ya, beberapa bank sampah dan layanan komersial menyediakan layanan pickup sampah. Hubungi bank sampah terdekat atau gunakan fitur pencarian di aplikasi untuk menemukan layanan pickup.',
    ),
    FAQItem(
      category: 'location',
      question: 'Bagaimana cara menemukan bank sampah terdekat?',
      answer:
          'Gunakan fitur pencarian di aplikasi atau:\n• Cari di Google Maps dengan kata kunci "bank sampah"\n• Tanyakan kepada RT/RW setempat\n• Hubungi dinas kebersihan kota\n• Cek website resmi pemerintah daerah',
    ),

    // Edukasi
    FAQItem(
      category: 'education',
      question: 'Bagaimana cara membuat kompos dari sampah organik?',
      answer:
          '1. Siapkan wadah komposter\n2. Campur sampah organik dengan tanah\n3. Tambahkan cacing tanah (opsional)\n4. Aduk secara berkala\n5. Tunggu 2-3 bulan hingga menjadi kompos\n6. Saring dan gunakan sebagai pupuk',
    ),
    FAQItem(
      category: 'education',
      question: 'Apa manfaat daur ulang sampah?',
      answer:
          'Manfaat daur ulang:\n• Mengurangi polusi lingkungan\n• Menghemat sumber daya alam\n• Mengurangi volume sampah di TPA\n• Menciptakan lapangan kerja\n• Menghemat energi\n• Mengurangi emisi gas rumah kaca',
    ),
    FAQItem(
      category: 'education',
      question: 'Bagaimana cara mengurangi sampah plastik?',
      answer:
          '• Gunakan tas belanja kain\n• Bawa botol minum sendiri\n• Hindari sedotan plastik\n• Pilih kemasan yang bisa didaur ulang\n• Beli produk refill\n• Gunakan wadah makanan sendiri',
    ),
  ];

  final List<Map<String, dynamic>> _categories = [
    {'key': 'all', 'label': 'Semua', 'icon': Icons.all_inclusive},
    {'key': 'app', 'label': 'Aplikasi', 'icon': Icons.phone_android},
    {'key': 'waste', 'label': 'Sampah', 'icon': Icons.delete},
    {'key': 'technical', 'label': 'Teknis', 'icon': Icons.build},
    {'key': 'location', 'label': 'Lokasi', 'icon': Icons.location_on},
    {'key': 'education', 'label': 'Edukasi', 'icon': Icons.school},
  ];

  @override
  void initState() {
    super.initState();
    _filteredFAQs = _faqs;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterFAQs(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredFAQs = _faqs
            .where((faq) =>
                _selectedCategory == 'all' || faq.category == _selectedCategory)
            .toList();
      } else {
        _filteredFAQs = _faqs.where((faq) {
          final matchesCategory =
              _selectedCategory == 'all' || faq.category == _selectedCategory;
          final matchesQuery =
              faq.question.toLowerCase().contains(query.toLowerCase()) ||
                  faq.answer.toLowerCase().contains(query.toLowerCase());
          return matchesCategory && matchesQuery;
        }).toList();
      }
    });
  }

  void _filterByCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _filterFAQs(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ - Pertanyaan Umum'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari pertanyaan...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _filterFAQs('');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: _filterFAQs,
            ),
          ),

          // Category filter
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category['key'];

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category['label']),
                    avatar: Icon(
                      category['icon'],
                      size: 16,
                      color: isSelected ? Colors.white : AppTheme.primaryColor,
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      _filterByCategory(category['key']);
                    },
                    selectedColor: AppTheme.primaryColor,
                    checkmarkColor: Colors.white,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : Colors.grey[300]!,
                    ),
                  ),
                );
              },
            ),
          ),

          // FAQ List
          Expanded(
            child: _filteredFAQs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada FAQ yang ditemukan',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredFAQs.length,
                    itemBuilder: (context, index) {
                      final faq = _filteredFAQs[index];
                      return FAQCard(faq: faq);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class FAQCard extends StatefulWidget {
  final FAQItem faq;

  const FAQCard({super.key, required this.faq});

  @override
  State<FAQCard> createState() => _FAQCardState();
}

class _FAQCardState extends State<FAQCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        title: Text(
          widget.faq.question,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          _getCategoryLabel(widget.faq.category),
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getCategoryIcon(widget.faq.category),
            color: AppTheme.primaryColor,
            size: 20,
          ),
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.faq.answer,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
        onExpansionChanged: (expanded) {
          // Handle expansion change if needed
        },
      ),
    );
  }

  String _getCategoryLabel(String category) {
    switch (category) {
      case 'app':
        return 'Aplikasi';
      case 'waste':
        return 'Sampah';
      case 'technical':
        return 'Teknis';
      case 'location':
        return 'Lokasi';
      case 'education':
        return 'Edukasi';
      default:
        return 'Umum';
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'app':
        return Icons.phone_android;
      case 'waste':
        return Icons.delete;
      case 'technical':
        return Icons.build;
      case 'location':
        return Icons.location_on;
      case 'education':
        return Icons.school;
      default:
        return Icons.help;
    }
  }
}

class FAQItem {
  final String category;
  final String question;
  final String answer;

  FAQItem({
    required this.category,
    required this.question,
    required this.answer,
  });
}
