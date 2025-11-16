enum ArticleCategory {
  waste,
  recycling,
  environment,
  innovation,
  education,
}

class NewsArticle {
  final String id;
  final String title;
  final String summary;
  final String content;
  final String imageUrl;
  final DateTime publishDate;
  final String author;
  final ArticleCategory category;
  final int readTimeMinutes;
  final List<String> tags;

  NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.imageUrl,
    required this.publishDate,
    required this.author,
    required this.category,
    required this.readTimeMinutes,
    required this.tags,
  });
}

List<NewsArticle> dummyNewsArticles = [
  NewsArticle(
    id: '1',
    title: 'Cara Menggolongkan Sampah: Apa yang Bisa Didaur?',
    summary:
        'Langkah tepat memilah pembuangan adalah prasyarat daur ulang yang efektif. Mari kenali 4 kategori sampah untuk memudahkan proses daur ulang lingkungan.',
    content: '''
      Menggolongkan sampah dengan benar merupakan langkah awal yang penting dalam proses daur ulang. Secara umum, sampah dapat dibagi menjadi empat kategori utama:
      
      1. Sampah Organik: Sampah yang berasal dari sisa makhluk hidup yang mudah terurai secara alami. Contoh: sisa makanan, daun-daunan, dan kertas tidak berlaminasi.
      
      2. Sampah Anorganik: Sampah yang tidak mudah terurai secara alami dan membutuhkan proses daur ulang khusus. Contoh: plastik, kaca, dan logam.
      
      3. Sampah B3 (Bahan Berbahaya dan Beracun): Sampah yang mengandung bahan berbahaya dan beracun yang memerlukan penanganan khusus. Contoh: baterai, lampu neon, dan kemasan pestisida.
      
      4. Sampah Daur Ulang: Sampah yang dapat didaur ulang menjadi produk baru yang bermanfaat. Contoh: botol plastik, kertas, dan kaleng.
      
      Dengan menggolongkan sampah dengan benar, kita dapat membantu mengurangi jumlah sampah yang berakhir di tempat pembuangan akhir dan meningkatkan efisiensi proses daur ulang.
    ''',
    imageUrl: 'https://picsum.photos/seed/waste_sort/400/200',
    publishDate: DateTime.now().subtract(const Duration(days: 2)),
    author: 'Dina Rahmawati',
    category: ArticleCategory.waste,
    readTimeMinutes: 5,
    tags: ['pemilahan sampah', 'daur ulang', 'lingkungan'],
  ),
  NewsArticle(
    id: '2',
    title: '5 Inovasi Terbaru dalam Pengelolaan Sampah',
    summary:
        'Teknologi modern memberikan solusi baru untuk masalah pengelolaan sampah yang semakin mendesak. Temukan 5 inovasi terkini yang mengubah cara kita membuang sampah.',
    content: '''
      Inovasi dalam pengelolaan sampah terus berkembang seiring dengan meningkatnya kesadaran akan pentingnya menjaga kelestarian lingkungan. Berikut adalah lima inovasi terbaru dalam pengelolaan sampah:
      
      1. Tempat Sampah Pintar: Dilengkapi dengan teknologi IoT, tempat sampah ini dapat memilah sampah secara otomatis, memadatkan sampah untuk menghemat ruang, dan memberi tahu petugas kebersihan ketika sudah penuh.
      
      2. Mesin Pengolah Sampah Plastik Menjadi Bahan Bakar: Teknologi ini dapat mengubah sampah plastik menjadi bahan bakar yang dapat digunakan untuk berbagai keperluan.
      
      3. Aplikasi Pengelolaan Sampah: Berbagai aplikasi telah dikembangkan untuk memudahkan masyarakat dalam membuang dan mendaur ulang sampah, termasuk fitur untuk meminta penjemputan sampah daur ulang.
      
      4. Biodigester Skala Rumah Tangga: Alat ini dapat mengubah sampah organik menjadi biogas yang dapat digunakan untuk memasak atau menghasilkan listrik.
      
      5. Kemasan Ramah Lingkungan: Berbagai perusahaan telah mengembangkan kemasan yang dapat terurai secara alami atau bahkan dapat dimakan, sebagai alternatif dari kemasan plastik.
      
      Dengan mengadopsi inovasi-inovasi ini, kita dapat mengurangi dampak negatif sampah terhadap lingkungan dan bergerak menuju masa depan yang lebih berkelanjutan.
    ''',
    imageUrl: 'https://picsum.photos/seed/waste_innovation/400/200',
    publishDate: DateTime.now().subtract(const Duration(days: 5)),
    author: 'Ahmad Fauzi',
    category: ArticleCategory.innovation,
    readTimeMinutes: 7,
    tags: ['inovasi', 'teknologi', 'pengelolaan sampah'],
  ),
  NewsArticle(
    id: '3',
    title: 'Bank Sampah: Solusi Ekonomis untuk Lingkungan Bersih',
    summary:
        'Bank sampah menjadi alternatif pengelolaan sampah yang menguntungkan secara ekonomi dan ekologi. Pelajari cara kerjanya dan manfaatnya bagi masyarakat.',
    content: '''
      Bank Sampah adalah konsep pengumpulan sampah kering dan dipilah yang memiliki nilai ekonomi. Bank sampah dikembangkan berdasarkan prinsip pemberdayaan masyarakat dan ekonomi sirkular.
      
      Cara Kerja Bank Sampah:
      
      1. Pemilahan Sampah: Masyarakat memilah sampah rumah tangga menjadi beberapa kategori seperti kertas, plastik, logam, dan kaca.
      
      2. Penyetoran: Sampah yang telah dipilah kemudian disetor ke bank sampah terdekat.
      
      3. Penimbangan: Sampah yang disetor akan ditimbang untuk menentukan nilai ekonomisnya.
      
      4. Pencatatan: Hasil penjualan sampah akan dicatat dalam buku tabungan milik penabung.
      
      5. Pemberdayaan: Sebagian hasil dari penjualan sampah dapat dimanfaatkan untuk kegiatan pemberdayaan masyarakat atau diambil oleh penabung.
      
      Manfaat Bank Sampah:
      
      • Lingkungan: Mengurangi volume sampah yang berakhir di TPA (Tempat Pembuangan Akhir).
      • Ekonomi: Memberikan nilai ekonomis pada sampah dan menjadi sumber pendapatan tambahan bagi masyarakat.
      • Sosial: Membangun kesadaran kolektif masyarakat tentang pentingnya pengelolaan sampah yang baik.
      • Edukasi: Menjadi sarana pendidikan lingkungan bagi masyarakat khususnya generasi muda.
      
      Keberhasilan bank sampah sangat bergantung pada partisipasi aktif masyarakat dan dukungan dari pemerintah serta pihak swasta. Dengan kolaborasi yang baik, bank sampah dapat menjadi solusi efektif untuk permasalahan sampah di Indonesia.
    ''',
    imageUrl: 'https://picsum.photos/seed/waste_bank/400/200',
    publishDate: DateTime.now().subtract(const Duration(days: 10)),
    author: 'Siti Nurhaliza',
    category: ArticleCategory.recycling,
    readTimeMinutes: 6,
    tags: ['bank sampah', 'ekonomi sirkular', 'pemberdayaan masyarakat'],
  ),
  NewsArticle(
    id: '4',
    title: 'Krisis Mikroplastik: Bahaya Tersembunyi di Perairan Kita',
    summary:
        'Partikel plastik mikroskopis mencemari lautan dan sumber air minum kita. Ketahui dampaknya terhadap ekosistem dan kesehatan manusia.',
    content: '''
      Mikroplastik adalah partikel plastik yang berukuran kurang dari 5 milimeter. Partikel-partikel kecil ini berasal dari berbagai sumber, termasuk:
      
      • Degradasi produk plastik yang lebih besar di lingkungan
      • Microbeads yang digunakan dalam produk perawatan pribadi
      • Serat sintetis dari pakaian saat dicuci
      • Produksi dan pemrosesan plastik
      
      Dampak Mikroplastik pada Lingkungan:
      
      Mikroplastik telah ditemukan di hampir semua ekosistem di bumi, dari puncak Gunung Everest hingga Palung Mariana yang terdalam. Di laut, mikroplastik diserap oleh plankton dan masuk ke rantai makanan, akhirnya mencapai organisme yang lebih besar termasuk ikan yang dikonsumsi manusia.
      
      Mikroplastik dapat mengakumulasi dan mentransportasikan bahan kimia berbahaya, seperti:
      
      • Bisphenol A (BPA)
      • Phthalates
      • Polychlorinated biphenyls (PCBs)
      • Logam berat
      
      Dampak pada Kesehatan Manusia:
      
      Penelitian tentang dampak mikroplastik pada kesehatan manusia masih berlangsung, tetapi beberapa studi awal menunjukkan potensi risiko seperti:
      
      • Gangguan sistem endokrin
      • Peradangan
      • Stres oksidatif
      • Perubahan pada mikrobioma usus
      
      Langkah Mengurangi Mikroplastik:
      
      • Hindari produk sekali pakai berbahan plastik
      • Pilih produk perawatan pribadi tanpa microbeads
      • Gunakan pakaian berbahan alami seperti katun dan wol
      • Dukung kebijakan yang membatasi penggunaan plastik sekali pakai
      • Pastikan daur ulang plastik dengan benar
      
      Mengatasi masalah mikroplastik memerlukan pendekatan terintegrasi yang melibatkan individu, industri, dan pemerintah. Langkah kecil yang kita ambil hari ini dapat memiliki dampak besar pada masa depan planet kita.
    ''',
    imageUrl: 'https://picsum.photos/seed/microplastic/400/200',
    publishDate: DateTime.now().subtract(const Duration(days: 15)),
    author: 'Dr. Bambang Sutrisno',
    category: ArticleCategory.environment,
    readTimeMinutes: 8,
    tags: ['mikroplastik', 'pencemaran laut', 'kesehatan'],
  ),
];
