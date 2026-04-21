import 'package:koko_chicken/core/app_config.dart';
import 'package:koko_chicken/data/api/api_client.dart';
import 'package:koko_chicken/data/local_json/local_json_service.dart';
import 'package:koko_chicken/models/entities.dart';

class ShopRepository {
  ShopRepository({required this.api, required this.local});

  final ApiClient api;
  final LocalJsonService local;

  Future<List<Product>> fetchProducts() async {
    final rows = await _load(
      apiPath: '/api/products',
      localAsset: 'assets/mock/products.json',
    );
    return rows
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Product>> searchProducts(String query) async {
    final rows = await _load(
      apiPath: '/api/products?q=${Uri.encodeQueryComponent(query)}',
      localAsset: 'assets/mock/products.json',
    );
    final all = rows
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where(
          (p) =>
              p.nameEn.toLowerCase().contains(q) ||
              p.nameAr.toLowerCase().contains(q) ||
              p.descriptionEn.toLowerCase().contains(q) ||
              p.descriptionAr.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<List<FlashOffer>> fetchFlashOffers() async {
    final rows = await _load(
      apiPath: '/api/flash-offers',
      localAsset: 'assets/mock/flash_offers.json',
    );
    return rows
        .map((e) => FlashOffer.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<District>> fetchDistricts() async {
    final rows = await _load(
      apiPath: '/api/districts',
      localAsset: 'assets/mock/districts.json',
    );
    return rows
        .map((e) => District.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OrderRecord?> placeOrder({
    required Map<String, dynamic> payload,
    required OrderRecord localFallback,
  }) async {
    if (AppConfig.mode == AppMode.demo) return localFallback;
    try {
      final res = await api.postJson('/api/orders/guest', payload);
      final map = res['order'] is Map
          ? Map<String, dynamic>.from(res['order'] as Map)
          : <String, dynamic>{};
      if (map.isEmpty) return localFallback;
      return OrderRecord(
        id: (map['_id'] ?? map['id'] ?? localFallback.id).toString(),
        orderNumber: (map['orderNumber'] ?? localFallback.orderNumber)
            .toString(),
        customerName: (map['guestName'] ?? localFallback.customerName)
            .toString(),
        customerPhone: (map['guestPhone'] ?? localFallback.customerPhone)
            .toString(),
        address:
            (map['deliveryAddress'] ?? map['address'] ?? localFallback.address)
                .toString(),
        lat: localFallback.lat,
        lng: localFallback.lng,
        total: (map['total'] is num)
            ? (map['total'] as num).toDouble()
            : localFallback.total,
        status: (map['status'] ?? localFallback.status).toString(),
        createdAt:
            DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
            localFallback.createdAt,
        items: localFallback.items,
      );
    } catch (_) {
      return localFallback;
    }
  }

  Future<bool> updateAdminOrderStatus({
    required String orderId,
    required String status,
  }) async {
    if (AppConfig.mode == AppMode.demo) return false;
    try {
      await api.patchJson('/api/admin/orders/$orderId/status', {
        'status': status,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Product?> createAdminProduct({
    required String nameEn,
    required String nameAr,
    required double price,
    required String category,
  }) async {
    if (AppConfig.mode == AppMode.demo) return null;
    try {
      final res = await api.postJson('/api/admin/products', {
        'name': nameEn,
        'nameEn': nameEn,
        'nameAr': nameAr,
        'price': price,
        'category': category,
        'stock': 0,
      });
      final map = (res['product'] is Map)
          ? Map<String, dynamic>.from(res['product'] as Map)
          : (res['data'] is Map)
          ? Map<String, dynamic>.from(res['data'] as Map)
          : <String, dynamic>{};
      if (map.isEmpty) return null;
      return Product.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteAdminProduct(String id) async {
    if (AppConfig.mode == AppMode.demo) return false;
    try {
      await api.delete('/api/admin/products/$id');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<FlashOffer?> createAdminOffer({
    required String titleEn,
    required String titleAr,
    required double originalPrice,
    required double discountedPrice,
  }) async {
    if (AppConfig.mode == AppMode.demo) return null;
    try {
      final res = await api.postJson('/api/admin/flash-offers', {
        'title': titleEn,
        'titleEn': titleEn,
        'titleAr': titleAr,
        'originalPrice': originalPrice,
        'discountedPrice': discountedPrice,
        'isEnabled': true,
      });
      final map = (res['offer'] is Map)
          ? Map<String, dynamic>.from(res['offer'] as Map)
          : (res['data'] is Map)
          ? Map<String, dynamic>.from(res['data'] as Map)
          : <String, dynamic>{};
      if (map.isEmpty) return null;
      return FlashOffer.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteAdminOffer(String id) async {
    if (AppConfig.mode == AppMode.demo) return false;
    try {
      await api.delete('/api/admin/flash-offers/$id');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> createAdminCustomer({
    required String name,
    required String phone,
  }) async {
    if (AppConfig.mode == AppMode.demo) return false;
    try {
      await api.postJson('/api/admin/customers', {
        'name': name,
        'phone': phone,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteAdminCustomer(String phoneOrId) async {
    if (AppConfig.mode == AppMode.demo) return false;
    try {
      await api.delete('/api/admin/customers/$phoneOrId');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<dynamic>> _load({
    required String apiPath,
    required String localAsset,
  }) async {
    if (AppConfig.mode == AppMode.demo) {
      return local.loadList(localAsset);
    }
    try {
      return await api.getList(apiPath);
    } catch (_) {
      return local.loadList(localAsset);
    }
  }
}
