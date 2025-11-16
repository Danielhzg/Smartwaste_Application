class WasteCategory {
  final String id;
  final String name;
  final String description;
  final String imageUrl;

  WasteCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
  });
}

List<WasteCategory> dummyWasteCategories = [
  WasteCategory(
    id: '1',
    name: 'Organik',
    description:
        'Sampah yang berasal dari sisa makhluk hidup yang mudah terurai secara alami.',
    imageUrl: 'https://picsum.photos/seed/organic/300/200',
  ),
  WasteCategory(
    id: '2',
    name: 'Anorganik',
    description:
        'Sampah yang tidak mudah terurai secara alami dan membutuhkan proses daur ulang khusus.',
    imageUrl: 'https://picsum.photos/seed/inorganic/300/200',
  ),
  WasteCategory(
    id: '3',
    name: 'B3 (Bahan Berbahaya dan Beracun)',
    description:
        'Sampah yang mengandung bahan berbahaya dan beracun yang memerlukan penanganan khusus.',
    imageUrl: 'https://picsum.photos/seed/hazardous/300/200',
  ),
  WasteCategory(
    id: '4',
    name: 'Daur Ulang',
    description:
        'Sampah yang dapat didaur ulang menjadi produk baru yang bermanfaat.',
    imageUrl: 'https://picsum.photos/seed/recycle/300/200',
  ),
];
