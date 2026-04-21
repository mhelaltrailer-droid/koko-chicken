import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:koko_chicken/core/app_config.dart';
import 'package:koko_chicken/core/app_strings.dart';
import 'package:koko_chicken/core/app_theme.dart';
import 'package:koko_chicken/features/app_state.dart';
import 'package:koko_chicken/models/entities.dart';
import 'package:koko_chicken/widgets/product_card.dart';
import 'package:koko_chicken/widgets/whatsapp_fab.dart';

class KokoApp extends StatelessWidget {
  const KokoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, child) {
        final isAr = state.lang == AppLang.ar;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: AppConfig.appName,
          theme: AppTheme.light(),
          home: Directionality(
            textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
            child: state.loading
                ? const SplashPage()
                : state.isAuthenticated
                ? const MainShell()
                : const LoginPage(),
          ),
        );
      },
    );
  }
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.charcoal,
      body: Center(
        child: Image.asset('assets/images/logo_dark.png', width: 240),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phone = TextEditingController();
  final pass = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              Image.asset('assets/images/logo_light.png', height: 180),
              const SizedBox(height: 12),
              Text(
                '${AppConfig.appNameAr} - ${AppConfig.sloganAr}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: s.startShopping,
                child: Text(AppStrings.tr('startShopping', s.lang)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phone,
                decoration: InputDecoration(
                  labelText: AppStrings.tr('phone', s.lang),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: pass,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => s.signIn(phone.text, pass.text),
                child: Text(AppStrings.tr('login', s.lang)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final pages = const [ShopPage(), CartPage(), OrdersPage(), ProfilePage()];
    return Scaffold(
      appBar: AppBar(
        title: Text(AppConfig.appName),
        actions: [
          IconButton(
            onPressed: () =>
                s.setLang(s.lang == AppLang.ar ? AppLang.en : AppLang.ar),
            icon: const Icon(Icons.language),
          ),
        ],
      ),
      body: pages[s.tab],
      floatingActionButton: const WhatsAppFab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: s.tab,
        onDestinationSelected: s.setTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.store),
            label: AppStrings.tr('shop', s.lang),
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_cart),
            label: AppStrings.tr('cart', s.lang),
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long),
            label: AppStrings.tr('orders', s.lang),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person),
            label: AppStrings.tr('profile', s.lang),
          ),
        ],
      ),
    );
  }
}

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          onChanged: s.setSearchQuery,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            labelText: AppStrings.tr('search', s.lang),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: s.categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final c = s.categories[i];
              final selected = s.selectedCategory == c;
              final label = c == 'all' ? AppStrings.tr('all', s.lang) : c;
              return ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) => s.setCategory(c),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        if (s.offers.isNotEmpty) ...[
          Text(
            AppStrings.tr('flashOffers', s.lang),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: s.offers.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, i) => ActionChip(
                label: Text(
                  s.lang == AppLang.ar
                      ? s.offers[i].titleAr
                      : s.offers[i].titleEn,
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FlashOffersPage(offers: s.offers),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: s.visibleProducts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.72,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, i) => ProductCard(
            product: s.visibleProducts[i],
            lang: s.lang,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    ProductDetailsPage(product: s.visibleProducts[i]),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key, required this.product});
  final Product product;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final p = widget.product;
    final title = s.lang == AppLang.ar ? p.nameAr : p.nameEn;
    final desc = s.lang == AppLang.ar ? p.descriptionAr : p.descriptionEn;
    final unit = p.salePrice ?? p.price;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 180,
            child: Image.asset('assets/images/logo_light.png'),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(desc),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                onPressed: qty > 1 ? () => setState(() => qty--) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$qty'),
              IconButton(
                onPressed: qty < p.stock ? () => setState(() => qty++) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
              const Spacer(),
              Text('${(unit * qty).toStringAsFixed(0)} EGP'),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              for (var i = 0; i < qty; i++) {
                s.addToCart(p);
              }
              Navigator.of(context).pop();
            },
            child: Text(AppStrings.tr('addToCart', s.lang)),
          ),
        ],
      ),
    );
  }
}

class FlashOffersPage extends StatelessWidget {
  const FlashOffersPage({super.key, required this.offers});
  final List<FlashOffer> offers;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tr('flashOffers', s.lang))),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: offers.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, i) => Card(
          child: ListTile(
            title: Text(
              s.lang == AppLang.ar ? offers[i].titleAr : offers[i].titleEn,
            ),
            subtitle: Text(
              '${offers[i].discountedPrice.toStringAsFixed(0)} EGP (was ${offers[i].originalPrice.toStringAsFixed(0)})',
            ),
          ),
        ),
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: s.cart.length,
              itemBuilder: (context, i) {
                final line = s.cart[i];
                final name = s.lang == AppLang.ar
                    ? line.product.nameAr
                    : line.product.nameEn;
                return Card(
                  child: ListTile(
                    title: Text(name),
                    subtitle: Row(
                      children: [
                        IconButton(
                          onPressed: () => s.updateQty(
                            line.product.id,
                            (line.quantity - 1).clamp(1, 99),
                          ),
                          icon: const Icon(Icons.remove),
                        ),
                        Text('x${line.quantity}'),
                        IconButton(
                          onPressed: () =>
                              s.updateQty(line.product.id, line.quantity + 1),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      onPressed: () => s.removeFromCart(line.product.id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                );
              },
            ),
          ),
          Text(
            '${AppStrings.tr('subtotal', s.lang)}: ${s.subtotal.toStringAsFixed(0)} EGP',
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: s.cart.isEmpty
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CheckoutPage()),
                  ),
            child: Text(AppStrings.tr('checkout', s.lang)),
          ),
        ],
      ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final lat = TextEditingController();
  final lng = TextEditingController();
  String? districtId;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    if (lat.text.isEmpty) {
      lat.text = s.location.lat.toStringAsFixed(6);
      lng.text = s.location.lng.toStringAsFixed(6);
    }
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tr('checkout', s.lang))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: name,
            decoration: InputDecoration(
              labelText: AppStrings.tr('name', s.lang),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: phone,
            decoration: InputDecoration(
              labelText: AppStrings.tr('phone', s.lang),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: address,
            decoration: InputDecoration(
              labelText: AppStrings.tr('address', s.lang),
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: districtId,
            decoration: InputDecoration(
              labelText: AppStrings.tr('districts', s.lang),
            ),
            items: s.districts
                .map(
                  (e) => DropdownMenuItem<String>(
                    value: e.id,
                    child: Text(s.lang == AppLang.ar ? e.nameAr : e.nameEn),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => districtId = value),
          ),
          const SizedBox(height: 14),
          Text(
            AppStrings.tr('location', s.lang),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: lat,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppStrings.tr('latitude', s.lang),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: lng,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppStrings.tr('longitude', s.lang),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: () async {
                  await s.refreshLocation();
                  lat.text = s.location.lat.toStringAsFixed(6);
                  lng.text = s.location.lng.toStringAsFixed(6);
                },
                child: Text(AppStrings.tr('useMyLocation', s.lang)),
              ),
              OutlinedButton(
                onPressed: () {
                  final newLat =
                      (double.tryParse(lat.text) ?? s.location.lat) + 0.001;
                  final newLng =
                      (double.tryParse(lng.text) ?? s.location.lng) + 0.001;
                  s.setManualPin(newLat, newLng);
                  lat.text = s.location.lat.toStringAsFixed(6);
                  lng.text = s.location.lng.toStringAsFixed(6);
                },
                child: Text(AppStrings.tr('manualPin', s.lang)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty ||
                  phone.text.trim().isEmpty ||
                  address.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.tr('requiredFields', s.lang)),
                  ),
                );
                return;
              }
              final parsedLat = double.tryParse(lat.text.trim());
              final parsedLng = double.tryParse(lng.text.trim());
              if (parsedLat != null && parsedLng != null) {
                s.setManualPin(parsedLat, parsedLng);
              }
              await s.saveGuestContact(name.text.trim(), phone.text.trim());
              await s.placeOrder(
                name: name.text.trim(),
                phone: phone.text.trim(),
                address: address.text.trim(),
              );
              if (context.mounted) {
                Navigator.of(context).pop();
                s.setTab(2);
              }
            },
            child: Text(AppStrings.tr('placeOrder', s.lang)),
          ),
        ],
      ),
    );
  }
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    if (s.orders.isEmpty) {
      return Center(child: Text(AppStrings.tr('noOrdersYet', s.lang)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: s.orders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final o = s.orders[i];
        return Card(
          child: ListTile(
            title: Text('${o.orderNumber} - ${o.total.toStringAsFixed(0)} EGP'),
            subtitle: Text('${o.status} • ${o.createdAt.toLocal()}'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => OrderDetailsPage(order: o)),
            ),
          ),
        );
      },
    );
  }
}

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({super.key, required this.order});
  final OrderRecord order;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tr('orderDetails', s.lang))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${AppStrings.tr('status', s.lang)}: ${order.status}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text('${AppStrings.tr('customer', s.lang)}: ${order.customerName}'),
          Text('${AppStrings.tr('phone', s.lang)}: ${order.customerPhone}'),
          Text('${AppStrings.tr('address', s.lang)}: ${order.address}'),
          const SizedBox(height: 8),
          Text(
            AppStrings.tr('items', s.lang),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          ...order.items.map(
            (e) => ListTile(
              title: Text(
                (s.lang == AppLang.ar ? e['nameAr'] : e['nameEn']).toString(),
              ),
              subtitle: Text('x${e['quantity']}'),
              trailing: Text('${e['unitPrice']}'),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          title: Text(s.guestName ?? 'Guest'),
          subtitle: Text(s.guestPhone ?? '-'),
        ),
        ListTile(
          title: Text(AppStrings.tr('modeLabel', s.lang)),
          subtitle: Text(
            AppConfig.mode == AppMode.demo
                ? AppStrings.tr('demoMode', s.lang)
                : AppStrings.tr('liveMode', s.lang),
          ),
        ),
        if (s.isAdmin)
          FilledButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AdminPanelPage())),
            child: Text(AppStrings.tr('openAdminPanel', s.lang)),
          ),
      ],
    );
  }
}

class AdminPanelPage extends StatelessWidget {
  const AdminPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return DefaultTabController(
      length: 7,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.tr('admin', s.lang)),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: AppStrings.tr('orders', s.lang)),
              Tab(text: AppStrings.tr('products', s.lang)),
              Tab(text: AppStrings.tr('users', s.lang)),
              Tab(text: AppStrings.tr('customers', s.lang)),
              Tab(text: AppStrings.tr('stock', s.lang)),
              Tab(text: AppStrings.tr('districts', s.lang)),
              Tab(text: AppStrings.tr('offers', s.lang)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _AdminOrdersTab(orders: s.orders),
            const _AdminProductsTab(),
            const _SimpleListTab(items: ['app_admin', 'ops_admin', 'customer']),
            const _AdminCustomersTab(),
            _SimpleListTab(
              items: s.products
                  .map(
                    (e) =>
                        '${s.lang == AppLang.ar ? e.nameAr : e.nameEn}: ${e.stock}',
                  )
                  .toList(),
            ),
            _SimpleListTab(
              items: s.districts
                  .map((e) => s.lang == AppLang.ar ? e.nameAr : e.nameEn)
                  .toList(),
            ),
            const _AdminOffersTab(),
          ],
        ),
      ),
    );
  }
}

class _AdminOrdersTab extends StatelessWidget {
  const _AdminOrdersTab({required this.orders});
  final List<OrderRecord> orders;

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    if (orders.isEmpty) {
      return const Center(child: Text('No orders'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, i) {
        final o = orders[i];
        return Card(
          child: ListTile(
            title: Text(o.orderNumber),
            subtitle: Text(o.status),
            trailing: DropdownButton<String>(
              value: o.status,
              items: const [
                DropdownMenuItem(value: 'pending', child: Text('pending')),
                DropdownMenuItem(value: 'confirmed', child: Text('confirmed')),
                DropdownMenuItem(
                  value: 'out_for_delivery',
                  child: Text('out_for_delivery'),
                ),
                DropdownMenuItem(value: 'delivered', child: Text('delivered')),
              ],
              onChanged: (value) async {
                if (value == null) {
                  return;
                }
                await s.updateOrderStatus(o.id, value);
              },
            ),
          ),
        );
      },
    );
  }
}

class _AdminProductsTab extends StatefulWidget {
  const _AdminProductsTab();

  @override
  State<_AdminProductsTab> createState() => _AdminProductsTabState();
}

class _AdminProductsTabState extends State<_AdminProductsTab> {
  final en = TextEditingController();
  final ar = TextEditingController();
  final price = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: en,
          decoration: const InputDecoration(labelText: 'Name EN'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: ar,
          decoration: const InputDecoration(labelText: 'Name AR'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: price,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Price'),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () async {
            final p = double.tryParse(price.text.trim());
            if (en.text.trim().isEmpty || ar.text.trim().isEmpty || p == null) {
              return;
            }
            await s.createProduct(
              nameEn: en.text.trim(),
              nameAr: ar.text.trim(),
              price: p,
            );
            en.clear();
            ar.clear();
            price.clear();
          },
          child: Text(AppStrings.tr('create', s.lang)),
        ),
        const Divider(height: 24),
        ...s.products.map(
          (e) => Card(
            child: ListTile(
              title: Text(s.lang == AppLang.ar ? e.nameAr : e.nameEn),
              subtitle: Text('${e.price} EGP'),
              trailing: IconButton(
                onPressed: () => s.deleteProduct(e.id),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminOffersTab extends StatefulWidget {
  const _AdminOffersTab();

  @override
  State<_AdminOffersTab> createState() => _AdminOffersTabState();
}

class _AdminOffersTabState extends State<_AdminOffersTab> {
  final en = TextEditingController();
  final ar = TextEditingController();
  final oldP = TextEditingController();
  final newP = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: en,
          decoration: const InputDecoration(labelText: 'Title EN'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: ar,
          decoration: const InputDecoration(labelText: 'Title AR'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: oldP,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Original Price'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: newP,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Discounted Price'),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () async {
            final o = double.tryParse(oldP.text.trim());
            final n = double.tryParse(newP.text.trim());
            if (en.text.trim().isEmpty ||
                ar.text.trim().isEmpty ||
                o == null ||
                n == null) {
              return;
            }
            await s.createOffer(
              titleEn: en.text.trim(),
              titleAr: ar.text.trim(),
              originalPrice: o,
              discountedPrice: n,
            );
            en.clear();
            ar.clear();
            oldP.clear();
            newP.clear();
          },
          child: Text(AppStrings.tr('create', s.lang)),
        ),
        const Divider(height: 24),
        ...s.offers.map(
          (e) => Card(
            child: ListTile(
              title: Text(s.lang == AppLang.ar ? e.titleAr : e.titleEn),
              subtitle: Text('${e.discountedPrice}'),
              trailing: IconButton(
                onPressed: () => s.deleteOffer(e.id),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminCustomersTab extends StatefulWidget {
  const _AdminCustomersTab();

  @override
  State<_AdminCustomersTab> createState() => _AdminCustomersTabState();
}

class _AdminCustomersTabState extends State<_AdminCustomersTab> {
  final name = TextEditingController();
  final phone = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: name,
          decoration: InputDecoration(labelText: AppStrings.tr('name', s.lang)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: phone,
          decoration: InputDecoration(
            labelText: AppStrings.tr('phone', s.lang),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () async {
            if (name.text.trim().isEmpty || phone.text.trim().isEmpty) {
              return;
            }
            await s.createCustomer(
              name: name.text.trim(),
              phone: phone.text.trim(),
            );
            name.clear();
            phone.clear();
          },
          child: Text(AppStrings.tr('create', s.lang)),
        ),
        const Divider(height: 24),
        ...s.customers.map(
          (e) => Card(
            child: ListTile(
              title: Text(e['name'] ?? '-'),
              subtitle: Text(e['phone'] ?? '-'),
              trailing: IconButton(
                onPressed: () => s.deleteCustomer(e['phone'] ?? ''),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SimpleListTab extends StatelessWidget {
  const _SimpleListTab({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) => Card(child: ListTile(title: Text(items[i]))),
    );
  }
}
