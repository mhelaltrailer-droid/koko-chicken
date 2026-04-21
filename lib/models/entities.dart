class Product {
  final String id;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;
  final double price;
  final double? salePrice;
  final int stock;
  final String imageUrl;
  final String category;

  Product({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.price,
    this.salePrice,
    required this.stock,
    required this.imageUrl,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'].toString(),
    nameEn: (j['nameEn'] ?? j['name'] ?? '').toString(),
    nameAr: (j['nameAr'] ?? j['name'] ?? '').toString(),
    descriptionEn: (j['descriptionEn'] ?? j['description'] ?? '').toString(),
    descriptionAr: (j['descriptionAr'] ?? j['description'] ?? '').toString(),
    price: (j['price'] as num).toDouble(),
    salePrice: j['salePrice'] == null
        ? null
        : (j['salePrice'] as num).toDouble(),
    stock: (j['stock'] ?? 0) as int,
    imageUrl: (j['imageUrl'] ?? '').toString(),
    category: (j['category'] ?? 'general').toString(),
  );

  String get categoryOrDefault => category.isEmpty ? 'general' : category;
}

class FlashOffer {
  final String id;
  final String titleEn;
  final String titleAr;
  final double originalPrice;
  final double discountedPrice;
  final bool isLive;

  FlashOffer({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.originalPrice,
    required this.discountedPrice,
    required this.isLive,
  });

  factory FlashOffer.fromJson(Map<String, dynamic> j) => FlashOffer(
    id: j['id'].toString(),
    titleEn: (j['titleEn'] ?? j['title'] ?? '').toString(),
    titleAr: (j['titleAr'] ?? j['title'] ?? '').toString(),
    originalPrice: (j['originalPrice'] as num).toDouble(),
    discountedPrice: (j['discountedPrice'] as num).toDouble(),
    isLive: (j['isLive'] ?? true) as bool,
  );
}

class CartLine {
  final Product product;
  int quantity;
  CartLine({required this.product, required this.quantity});
}

class District {
  final String id;
  final String nameEn;
  final String nameAr;

  District({required this.id, required this.nameEn, required this.nameAr});

  factory District.fromJson(Map<String, dynamic> j) => District(
    id: j['id'].toString(),
    nameEn: (j['nameEn'] ?? j['name'] ?? '').toString(),
    nameAr: (j['nameAr'] ?? j['name'] ?? '').toString(),
  );
}

class OrderRecord {
  final String id;
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String address;
  final double lat;
  final double lng;
  final double total;
  final String status;
  final DateTime createdAt;
  final List<Map<String, dynamic>> items;

  OrderRecord({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.lat,
    required this.lng,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'orderNumber': orderNumber,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'address': address,
    'lat': lat,
    'lng': lng,
    'total': total,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
    'items': items,
  };

  factory OrderRecord.fromJson(Map<String, dynamic> j) => OrderRecord(
    id: j['id'].toString(),
    orderNumber: (j['orderNumber'] ?? '').toString(),
    customerName: (j['customerName'] ?? '').toString(),
    customerPhone: (j['customerPhone'] ?? '').toString(),
    address: (j['address'] ?? '').toString(),
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
    total: (j['total'] as num).toDouble(),
    status: (j['status'] ?? 'pending').toString(),
    createdAt: DateTime.parse((j['createdAt']).toString()),
    items: ((j['items'] ?? const []) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList(),
  );
}
