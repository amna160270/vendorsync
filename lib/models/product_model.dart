class ProductModel {
  final String id;
  final String vendorId;
  final String vendorName;
  final String name;
  final String category;
  final double pricePkr;
  final double? originalPricePkr;
  final int stock;
  final String? imageUrl;
  final String imageEmoji;
  final double rating;
  final int reviewCount;
  final String description;
  final DateTime? createdAt;

  const ProductModel({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.name,
    required this.category,
    required this.pricePkr,
    required this.stock,
    this.imageUrl,
    this.imageEmoji = '📦',
    this.originalPricePkr,
    this.rating = 4.6,
    this.reviewCount = 128,
    this.description =
        'Premium quality product from a trusted Pakistani vendor. Fast delivery nationwide.',
    this.createdAt,
  });

  bool get onSale =>
      originalPricePkr != null && originalPricePkr! > pricePkr;

  int get discountPercent => onSale
      ? (((originalPricePkr! - pricePkr) / originalPricePkr!) * 100).round()
      : 0;

  bool get hasNetworkImage =>
      imageUrl != null &&
      imageUrl!.isNotEmpty &&
      (imageUrl!.startsWith('http://') || imageUrl!.startsWith('https://'));

  String get displayImage => hasNetworkImage
      ? imageUrl!
      : (imageUrl != null && imageUrl!.isNotEmpty ? imageUrl! : imageEmoji);

  String get priceLabel => 'PKR ${pricePkr.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      )}';

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final vendor = json['vendors'];
    String vendorName = 'Vendor';
    if (vendor is Map<String, dynamic>) {
      vendorName = vendor['shop_name'] as String? ?? vendorName;
    } else if (json['vendor_name'] is String) {
      vendorName = json['vendor_name'] as String;
    }

    final imageUrl = json['image_url'] as String?;
    final emoji = _emojiFromImageUrl(imageUrl);

    DateTime? createdAt;
    final createdRaw = json['created_at'];
    if (createdRaw is String) {
      createdAt = DateTime.tryParse(createdRaw);
    }

    return ProductModel(
      id: json['id'] as String,
      vendorId: json['vendor_id'] as String,
      vendorName: vendorName,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'General',
      pricePkr: (json['price'] as num).toDouble(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      imageUrl: imageUrl,
      imageEmoji: emoji,
      description: json['description'] as String? ?? '',
      createdAt: createdAt,
    );
  }

  static String _emojiFromImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) return '📦';
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return '📦';
    }
    return imageUrl;
  }

  Map<String, dynamic> toInsertMap() => {
        'vendor_id': vendorId,
        'name': name,
        'description': description,
        'category': category,
        'price': pricePkr,
        'stock': stock,
        'image_url': imageUrl ?? imageEmoji,
        'is_active': true,
      };

  Map<String, dynamic> toUpdateMap() => {
        'name': name,
        'description': description,
        'category': category,
        'price': pricePkr,
        'stock': stock,
        'image_url': imageUrl ?? imageEmoji,
      };

  ProductModel copyWith({
    String? name,
    String? category,
    double? pricePkr,
    int? stock,
    String? imageUrl,
    String? imageEmoji,
    String? description,
  }) {
    return ProductModel(
      id: id,
      vendorId: vendorId,
      vendorName: vendorName,
      name: name ?? this.name,
      category: category ?? this.category,
      pricePkr: pricePkr ?? this.pricePkr,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      imageEmoji: imageEmoji ?? this.imageEmoji,
      originalPricePkr: originalPricePkr,
      rating: rating,
      reviewCount: reviewCount,
      description: description ?? this.description,
      createdAt: createdAt,
    );
  }
}
