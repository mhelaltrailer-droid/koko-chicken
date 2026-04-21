import 'package:flutter_test/flutter_test.dart';
import 'package:koko_chicken/core/app_config.dart';
import 'package:koko_chicken/data/api/api_client.dart';
import 'package:koko_chicken/data/local_json/local_json_service.dart';
import 'package:koko_chicken/models/entities.dart';
import 'package:koko_chicken/services/shop_repository.dart';

class _FakeApiClient extends ApiClient {
  _FakeApiClient({required this.throwOnGet, required this.listResponse})
    : super('http://fake');

  final bool throwOnGet;
  final List<dynamic> listResponse;

  @override
  Future<List<dynamic>> getList(String path) async {
    if (throwOnGet) throw Exception('api failed');
    return listResponse;
  }
}

class _FakeLocalJsonService extends LocalJsonService {
  _FakeLocalJsonService(this.rows);
  final List<dynamic> rows;

  @override
  Future<List<dynamic>> loadList(String assetPath) async => rows;
}

void main() {
  tearDown(() {
    AppConfig.setModeOverrideForTesting(null);
  });

  test('demo mode uses local data directly', () async {
    AppConfig.setModeOverrideForTesting(AppMode.demo);
    final repo = ShopRepository(
      api: _FakeApiClient(throwOnGet: false, listResponse: const []),
      local: _FakeLocalJsonService([
        {
          'id': 'p1',
          'nameEn': 'Local Product',
          'nameAr': 'منتج محلي',
          'descriptionEn': 'desc',
          'descriptionAr': 'وصف',
          'price': 100,
          'stock': 2,
          'imageUrl': '',
          'category': 'whole',
        },
      ]),
    );

    final products = await repo.fetchProducts();
    expect(products.length, 1);
    expect(products.first.nameEn, 'Local Product');
  });

  test('live mode falls back to local when API fails', () async {
    AppConfig.setModeOverrideForTesting(AppMode.live);
    final repo = ShopRepository(
      api: _FakeApiClient(throwOnGet: true, listResponse: const []),
      local: _FakeLocalJsonService([
        {
          'id': 'p2',
          'nameEn': 'Fallback Product',
          'nameAr': 'منتج احتياطي',
          'descriptionEn': 'desc',
          'descriptionAr': 'وصف',
          'price': 120,
          'stock': 3,
          'imageUrl': '',
          'category': 'cuts',
        },
      ]),
    );

    final products = await repo.fetchProducts();
    expect(products.length, 1);
    expect(products.first.nameEn, 'Fallback Product');
  });

  test('live mode uses API data when available', () async {
    AppConfig.setModeOverrideForTesting(AppMode.live);
    final repo = ShopRepository(
      api: _FakeApiClient(
        throwOnGet: false,
        listResponse: [
          {
            'id': 'p3',
            'nameEn': 'Api Product',
            'nameAr': 'منتج API',
            'descriptionEn': 'desc',
            'descriptionAr': 'وصف',
            'price': 150,
            'stock': 4,
            'imageUrl': '',
            'category': 'general',
          },
        ],
      ),
      local: _FakeLocalJsonService(const []),
    );

    final products = await repo.fetchProducts();
    expect(products.length, 1);
    expect(products.first.nameEn, 'Api Product');
  });

  test('demo mode placeOrder returns local fallback order', () async {
    AppConfig.setModeOverrideForTesting(AppMode.demo);
    final repo = ShopRepository(
      api: _FakeApiClient(throwOnGet: false, listResponse: const []),
      local: _FakeLocalJsonService(const []),
    );
    final fallback = OrderRecord(
      id: '1',
      orderNumber: '#KC1',
      customerName: 'Guest',
      customerPhone: '0100',
      address: 'Address',
      lat: 1,
      lng: 2,
      total: 10,
      status: 'pending',
      createdAt: DateTime(2026, 1, 1),
      items: const [],
    );
    final placed = await repo.placeOrder(
      payload: const {},
      localFallback: fallback,
    );
    expect(placed?.orderNumber, '#KC1');
  });
}
