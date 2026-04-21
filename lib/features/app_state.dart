import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:koko_chicken/core/app_strings.dart';
import 'package:koko_chicken/models/entities.dart';
import 'package:koko_chicken/services/location_service.dart';
import 'package:koko_chicken/services/shop_repository.dart';

class AppState extends ChangeNotifier {
  AppLang lang = AppLang.ar;
  bool isAdmin = false;
  bool isAuthenticated = false;
  int tab = 0;
  bool loading = false;
  String? guestName;
  String? guestPhone;
  LocationState location = const LocationState(
    lat: 30.0444,
    lng: 31.2357,
    fromGps: false,
  );
  List<Product> products = [];
  List<Product> visibleProducts = [];
  List<FlashOffer> offers = [];
  List<District> districts = [];
  List<OrderRecord> orders = [];
  List<Map<String, String>> customers = [];
  final List<CartLine> cart = [];
  final LocationService _locationService = LocationService();
  ShopRepository? _repo;
  String searchQuery = '';
  String selectedCategory = 'all';

  Future<void> init(
    ShopRepository repo,
    LocationService locationService,
  ) async {
    _repo = repo;
    loading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    lang = (prefs.getString('lang') ?? 'ar') == 'ar' ? AppLang.ar : AppLang.en;
    guestName = prefs.getString('guestName');
    guestPhone = prefs.getString('guestPhone');
    location = await locationService.detectOrFallback();
    products = await repo.fetchProducts();
    offers = await repo.fetchFlashOffers();
    districts = await repo.fetchDistricts();
    final rawProducts = prefs.getString('products');
    if (rawProducts != null && rawProducts.isNotEmpty) {
      final parsed = jsonDecode(rawProducts) as List<dynamic>;
      products = parsed
          .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final rawOffers = prefs.getString('offers');
    if (rawOffers != null && rawOffers.isNotEmpty) {
      final parsed = jsonDecode(rawOffers) as List<dynamic>;
      offers = parsed
          .map((e) => FlashOffer.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    visibleProducts = [...products];
    final rawOrders = prefs.getString('orders');
    if (rawOrders != null && rawOrders.isNotEmpty) {
      final parsed = jsonDecode(rawOrders) as List<dynamic>;
      orders = parsed
          .map((e) => OrderRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final rawCustomers = prefs.getString('customers');
    if (rawCustomers != null && rawCustomers.isNotEmpty) {
      final parsed = jsonDecode(rawCustomers) as List<dynamic>;
      customers = parsed
          .map(
            (e) => Map<String, String>.from((e as Map).cast<String, dynamic>()),
          )
          .toList();
    } else {
      customers = [
        {
          'name': guestName ?? 'Guest User',
          'phone': guestPhone ?? '01000000000',
        },
      ];
    }
    loading = false;
    notifyListeners();
  }

  Future<void> setLang(AppLang l) async {
    lang = l;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', l == AppLang.ar ? 'ar' : 'en');
    notifyListeners();
  }

  Future<void> startShopping() async {
    isAuthenticated = true;
    notifyListeners();
  }

  Future<void> signIn(String phone, String password) async {
    isAuthenticated = true;
    isAdmin = phone.endsWith('94') || password == '123456';
    notifyListeners();
  }

  void setTab(int i) {
    tab = i;
    notifyListeners();
  }

  void addToCart(Product product) {
    final existing = cart.where((e) => e.product.id == product.id).firstOrNull;
    if (existing == null) {
      cart.add(CartLine(product: product, quantity: 1));
    } else {
      existing.quantity += 1;
    }
    notifyListeners();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    _applyFilters();
  }

  void setCategory(String value) {
    selectedCategory = value;
    _applyFilters();
  }

  List<String> get categories {
    final vals = products.map((e) => e.categoryOrDefault).toSet().toList()
      ..sort();
    return ['all', ...vals];
  }

  void updateQty(String productId, int qty) {
    final line = cart.where((e) => e.product.id == productId).firstOrNull;
    if (line == null) return;
    line.quantity = qty.clamp(1, 99);
    notifyListeners();
  }

  void removeFromCart(String productId) {
    cart.removeWhere((e) => e.product.id == productId);
    notifyListeners();
  }

  double get subtotal => cart.fold(
    0,
    (p, e) => p + (e.product.salePrice ?? e.product.price) * e.quantity,
  );

  Future<void> saveGuestContact(String name, String phone) async {
    guestName = name;
    guestPhone = phone;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('guestName', name);
    await prefs.setString('guestPhone', phone);
    final exists = customers.any((e) => e['phone'] == phone);
    if (!exists) {
      customers = [
        {'name': name, 'phone': phone},
        ...customers,
      ];
      await prefs.setString('customers', jsonEncode(customers));
    }
    notifyListeners();
  }

  void setManualPin(double lat, double lng) {
    location = LocationState(lat: lat, lng: lng, fromGps: false);
    notifyListeners();
  }

  Future<void> refreshLocation() async {
    location = await _locationService.detectOrFallback();
    notifyListeners();
  }

  Future<void> placeOrder({
    required String name,
    required String phone,
    required String address,
  }) async {
    final now = DateTime.now();
    final localOrder = OrderRecord(
      id: '${now.microsecondsSinceEpoch}',
      orderNumber: '#KC${now.millisecondsSinceEpoch.toString().substring(6)}',
      customerName: name,
      customerPhone: phone,
      address: address,
      lat: location.lat,
      lng: location.lng,
      total: subtotal,
      status: 'pending',
      createdAt: now,
      items: cart
          .map(
            (e) => {
              'productId': e.product.id,
              'nameEn': e.product.nameEn,
              'nameAr': e.product.nameAr,
              'quantity': e.quantity,
              'unitPrice': e.product.salePrice ?? e.product.price,
            },
          )
          .toList(),
    );
    final repo = _repo;
    final placed = repo == null
        ? localOrder
        : await repo.placeOrder(
            payload: {
              'guestName': name,
              'guestPhone': phone,
              'deliveryAddress': address,
              'locale': lang == AppLang.ar ? 'ar' : 'en',
              'items': cart
                  .map(
                    (e) => {'productId': e.product.id, 'quantity': e.quantity},
                  )
                  .toList(),
            },
            localFallback: localOrder,
          );
    orders = [placed ?? localOrder, ...orders];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'orders',
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );
    cart.clear();
    notifyListeners();
  }

  Future<void> updateOrderStatus(String id, String status) async {
    final repo = _repo;
    if (repo != null) {
      await repo.updateAdminOrderStatus(orderId: id, status: status);
    }
    orders = orders
        .map(
          (e) => e.id == id
              ? OrderRecord(
                  id: e.id,
                  orderNumber: e.orderNumber,
                  customerName: e.customerName,
                  customerPhone: e.customerPhone,
                  address: e.address,
                  lat: e.lat,
                  lng: e.lng,
                  total: e.total,
                  status: status,
                  createdAt: e.createdAt,
                  items: e.items,
                )
              : e,
        )
        .toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'orders',
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> refreshProductsFromSource() async {
    final repo = _repo;
    if (repo == null) return;
    products = await repo.fetchProducts();
    _applyFilters();
    notifyListeners();
  }

  Future<void> createProduct({
    required String nameEn,
    required String nameAr,
    required double price,
    String category = 'general',
  }) async {
    final repo = _repo;
    final created = repo == null
        ? null
        : await repo.createAdminProduct(
            nameEn: nameEn,
            nameAr: nameAr,
            price: price,
            category: category,
          );
    products = [
      created ??
          Product(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            nameEn: nameEn,
            nameAr: nameAr,
            descriptionEn: '',
            descriptionAr: '',
            price: price,
            salePrice: null,
            stock: 0,
            imageUrl: '',
            category: category,
          ),
      ...products,
    ];
    await _persistProducts();
    _applyFilters();
    notifyListeners();
  }

  Future<void> deleteProduct(String id) async {
    final repo = _repo;
    if (repo != null) {
      await repo.deleteAdminProduct(id);
    }
    products.removeWhere((e) => e.id == id);
    cart.removeWhere((e) => e.product.id == id);
    await _persistProducts();
    _applyFilters();
    notifyListeners();
  }

  Future<void> createOffer({
    required String titleEn,
    required String titleAr,
    required double originalPrice,
    required double discountedPrice,
  }) async {
    final repo = _repo;
    final created = repo == null
        ? null
        : await repo.createAdminOffer(
            titleEn: titleEn,
            titleAr: titleAr,
            originalPrice: originalPrice,
            discountedPrice: discountedPrice,
          );
    offers = [
      created ??
          FlashOffer(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            titleEn: titleEn,
            titleAr: titleAr,
            originalPrice: originalPrice,
            discountedPrice: discountedPrice,
            isLive: true,
          ),
      ...offers,
    ];
    await _persistOffers();
    notifyListeners();
  }

  Future<void> deleteOffer(String id) async {
    final repo = _repo;
    if (repo != null) {
      await repo.deleteAdminOffer(id);
    }
    offers.removeWhere((e) => e.id == id);
    await _persistOffers();
    notifyListeners();
  }

  Future<void> createCustomer({
    required String name,
    required String phone,
  }) async {
    final repo = _repo;
    if (repo != null) {
      await repo.createAdminCustomer(name: name, phone: phone);
    }
    customers = [
      {'name': name, 'phone': phone},
      ...customers,
    ];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customers', jsonEncode(customers));
    notifyListeners();
  }

  Future<void> deleteCustomer(String phone) async {
    final repo = _repo;
    if (repo != null) {
      await repo.deleteAdminCustomer(phone);
    }
    customers.removeWhere((e) => e['phone'] == phone);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customers', jsonEncode(customers));
    notifyListeners();
  }

  void _applyFilters() {
    var list = [...products];
    if (selectedCategory != 'all') {
      list = list
          .where((e) => e.categoryOrDefault == selectedCategory)
          .toList();
    }
    final q = searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where(
            (e) =>
                e.nameEn.toLowerCase().contains(q) ||
                e.nameAr.toLowerCase().contains(q) ||
                e.descriptionEn.toLowerCase().contains(q) ||
                e.descriptionAr.toLowerCase().contains(q),
          )
          .toList();
    }
    visibleProducts = list;
  }

  Future<void> _persistProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = products
        .map(
          (e) => {
            'id': e.id,
            'nameEn': e.nameEn,
            'nameAr': e.nameAr,
            'descriptionEn': e.descriptionEn,
            'descriptionAr': e.descriptionAr,
            'price': e.price,
            'salePrice': e.salePrice,
            'stock': e.stock,
            'imageUrl': e.imageUrl,
            'category': e.category,
          },
        )
        .toList();
    await prefs.setString('products', jsonEncode(encoded));
  }

  Future<void> _persistOffers() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = offers
        .map(
          (e) => {
            'id': e.id,
            'titleEn': e.titleEn,
            'titleAr': e.titleAr,
            'originalPrice': e.originalPrice,
            'discountedPrice': e.discountedPrice,
            'isLive': e.isLive,
          },
        )
        .toList();
    await prefs.setString('offers', jsonEncode(encoded));
  }
}

extension _FirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
