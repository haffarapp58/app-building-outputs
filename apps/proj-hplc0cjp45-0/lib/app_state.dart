import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'models.dart';

class AppState extends ChangeNotifier {
  AppState() {
    _seed();
    _loadTimer = Timer(const Duration(milliseconds: 550), () {
      _loading = false;
      notifyListeners();
    });
  }

  final List<Product> _products = <Product>[];
  final List<Sale> _sales = <Sale>[];
  int _productCounter = 101;
  int _saleCounter = 1;
  Timer? _loadTimer;
  bool _loading = true;

  bool get loading => _loading;

  UnmodifiableListView<Product> get products => UnmodifiableListView(_products);

  UnmodifiableListView<Sale> get sales => UnmodifiableListView(_sales);

  Product? productById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  List<Product> get attentionProducts {
    final items = _products
        .where((product) => product.status != StockStatus.inStock)
        .toList();
    items.sort((a, b) {
      final rankA = a.status == StockStatus.out ? 0 : 1;
      final rankB = b.status == StockStatus.out ? 0 : 1;
      if (rankA != rankB) return rankA.compareTo(rankB);
      final stockCompare = a.stock.compareTo(b.stock);
      if (stockCompare != 0) return stockCompare;
      return a.name.compareTo(b.name);
    });
    return items;
  }

  int get lowStockCount =>
      _products.where((product) => product.status == StockStatus.low).length;

  int get outOfStockCount =>
      _products.where((product) => product.status == StockStatus.out).length;

  int get attentionCount => lowStockCount + outOfStockCount;

  List<Product> get sellableProducts =>
      _products.where((product) => product.stock > 0).toList();

  List<Sale> get todaySales {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    return _sales
        .where(
          (sale) => !sale.soldAt.isBefore(start) && sale.soldAt.isBefore(end),
        )
        .toList();
  }

  double get inventoryValue =>
      _products.fold(0, (sum, product) => sum + product.price * product.stock);

  double get totalRevenue => _sales.fold(0, (sum, sale) => sum + sale.total);

  int get totalItemsSold => _sales.fold(0, (sum, sale) => sum + sale.quantity);

  Product addProduct({
    required String name,
    required String category,
    required String emoji,
    required double price,
    required int stock,
    required int lowStockThreshold,
  }) {
    final product = Product(
      id: 'p${_productCounter++}',
      name: name,
      category: category,
      emoji: emoji,
      price: price,
      stock: stock,
      lowStockThreshold: lowStockThreshold,
    );
    _products.insert(0, product);
    notifyListeners();
    return product;
  }

  Product? updateProduct(Product updated) {
    final index = _products.indexWhere((product) => product.id == updated.id);
    if (index == -1) return null;
    _products[index] = updated;
    notifyListeners();
    return updated;
  }

  bool deleteProduct(String id) {
    final before = _products.length;
    _products.removeWhere((product) => product.id == id);
    if (_products.length == before) return false;
    notifyListeners();
    return true;
  }

  Sale? recordSale(String productId, int quantity) {
    if (quantity <= 0) return null;
    final index = _products.indexWhere((product) => product.id == productId);
    if (index == -1) return null;
    final product = _products[index];
    if (quantity > product.stock) return null;
    _products[index] = product.copyWith(stock: product.stock - quantity);
    final sale = Sale(
      id: 's${_saleCounter++}',
      productId: product.id,
      productName: product.name,
      emoji: product.emoji,
      quantity: quantity,
      unitPrice: product.price,
      soldAt: DateTime.now(),
    );
    _sales.insert(0, sale);
    notifyListeners();
    return sale;
  }

  bool voidSale(String saleId) {
    final index = _sales.indexWhere((sale) => sale.id == saleId);
    if (index == -1) return false;
    final sale = _sales.removeAt(index);
    final productIndex = _products.indexWhere(
      (product) => product.id == sale.productId,
    );
    if (productIndex != -1) {
      final product = _products[productIndex];
      _products[productIndex] = product.copyWith(
        stock: product.stock + sale.quantity,
      );
    }
    notifyListeners();
    return true;
  }

  bool restock(String productId, int added) {
    if (added <= 0) return false;
    final index = _products.indexWhere((product) => product.id == productId);
    if (index == -1) return false;
    final product = _products[index];
    _products[index] = product.copyWith(stock: product.stock + added);
    notifyListeners();
    return true;
  }

  void _seed() {
    _products.addAll(const <Product>[
      Product(
        id: 'p1',
        name: 'تمر سكري',
        category: 'أغذية',
        emoji: '🌴',
        price: 8.50,
        stock: 24,
        lowStockThreshold: 6,
      ),
      Product(
        id: 'p2',
        name: 'زيت زيتون 500 مل',
        category: 'أغذية',
        emoji: '🫒',
        price: 14.00,
        stock: 5,
        lowStockThreshold: 5,
      ),
      Product(
        id: 'p3',
        name: 'حليب طازج 1 لتر',
        category: 'ألبان',
        emoji: '🥛',
        price: 3.25,
        stock: 2,
        lowStockThreshold: 6,
      ),
      Product(
        id: 'p4',
        name: 'خبز أبيض',
        category: 'مخبوزات',
        emoji: '🍞',
        price: 1.50,
        stock: 14,
        lowStockThreshold: 5,
      ),
      Product(
        id: 'p5',
        name: 'قهوة عربية 250غ',
        category: 'مشروبات',
        emoji: '☕',
        price: 9.75,
        stock: 8,
        lowStockThreshold: 4,
      ),
      Product(
        id: 'p6',
        name: 'ماء معدني 6 عبوات',
        category: 'مشروبات',
        emoji: '💧',
        price: 2.50,
        stock: 30,
        lowStockThreshold: 8,
      ),
      Product(
        id: 'p7',
        name: 'شاي أسود 100 كيس',
        category: 'مشروبات',
        emoji: '🍵',
        price: 7.00,
        stock: 0,
        lowStockThreshold: 5,
      ),
      Product(
        id: 'p8',
        name: 'جبن مثلثات',
        category: 'ألبان',
        emoji: '🧀',
        price: 5.50,
        stock: 11,
        lowStockThreshold: 4,
      ),
      Product(
        id: 'p9',
        name: 'عسل جبلي 250غ',
        category: 'أغذية',
        emoji: '🍯',
        price: 15.00,
        stock: 4,
        lowStockThreshold: 5,
      ),
      Product(
        id: 'p10',
        name: 'منظف أرضيات',
        category: 'منظفات',
        emoji: '🧼',
        price: 6.25,
        stock: 9,
        lowStockThreshold: 3,
      ),
    ]);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    void addSale(Product product, int quantity, DateTime soldAt) {
      _sales.add(
        Sale(
          id: 's${_saleCounter++}',
          productId: product.id,
          productName: product.name,
          emoji: product.emoji,
          quantity: quantity,
          unitPrice: product.price,
          soldAt: soldAt,
        ),
      );
    }

    const todayPlan = <List<int>>[
      <int>[3, 2],
      <int>[0, 1],
      <int>[2, 2],
      <int>[4, 1],
      <int>[5, 3],
      <int>[7, 1],
    ];
    final elapsedMinutes = now.difference(today).inMinutes;
    for (var i = 0; i < todayPlan.length; i++) {
      final fraction = (i + 1) / (todayPlan.length + 1);
      final minute = (elapsedMinutes * fraction).round();
      final soldAt = today.add(Duration(minutes: minute));
      addSale(
        _products[todayPlan[i][0]],
        todayPlan[i][1],
        soldAt.isAfter(now) ? now : soldAt,
      );
    }

    for (var dayOffset = 1; dayOffset < 30; dayOffset++) {
      final day = today.subtract(Duration(days: dayOffset));
      final count = 2 + ((dayOffset * 5 + 1) % 4);
      for (var j = 0; j < count; j++) {
        final product =
            _products[(dayOffset * 3 + j * 4 + 1) % _products.length];
        final quantity = 1 + ((dayOffset + j * 2) % 3);
        final hour = 9 + ((dayOffset * 2 + j * 3) % 11);
        final minute = (dayOffset * 7 + j * 13) % 60;
        addSale(
          product,
          quantity,
          DateTime(day.year, day.month, day.day, hour, minute),
        );
      }
    }

    _sales.sort((a, b) => b.soldAt.compareTo(a.soldAt));
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }
}
