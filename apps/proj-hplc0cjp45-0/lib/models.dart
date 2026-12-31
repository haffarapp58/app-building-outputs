enum StockStatus { inStock, low, out }

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.emoji,
    required this.price,
    required this.stock,
    required this.lowStockThreshold,
  });

  final String id;
  final String name;
  final String category;
  final String emoji;
  final double price;
  final int stock;
  final int lowStockThreshold;

  StockStatus get status {
    if (stock <= 0) return StockStatus.out;
    if (stock <= lowStockThreshold) return StockStatus.low;
    return StockStatus.inStock;
  }

  Product copyWith({
    String? name,
    String? category,
    String? emoji,
    double? price,
    int? stock,
    int? lowStockThreshold,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      emoji: emoji ?? this.emoji,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    );
  }
}

class Sale {
  const Sale({
    required this.id,
    required this.productId,
    required this.productName,
    required this.emoji,
    required this.quantity,
    required this.unitPrice,
    required this.soldAt,
  });

  final String id;
  final String productId;
  final String productName;
  final String emoji;
  final int quantity;
  final double unitPrice;
  final DateTime soldAt;

  double get total => unitPrice * quantity;
}

const List<String> kCategories = <String>[
  'أغذية',
  'مشروبات',
  'ألبان',
  'مخبوزات',
  'منظفات',
  'أخرى',
];

const List<String> kProductEmojis = <String>[
  '🛒',
  '🍞',
  '🥛',
  '🧀',
  '🌴',
  '🫒',
  '🍯',
  '☕',
  '🍵',
  '💧',
  '🧼',
  '🍪',
  '🍫',
  '🧂',
  '🥫',
  '🍎',
];
