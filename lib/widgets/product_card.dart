import 'package:flutter/material.dart';
import 'package:koko_chicken/core/app_strings.dart';
import 'package:koko_chicken/models/entities.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.lang,
    required this.onTap,
  });

  final Product product;
  final AppLang lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = lang == AppLang.ar ? product.nameAr : product.nameEn;
    final price = product.salePrice ?? product.price;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: Image.asset('assets/images/logo_light.png'),
                ),
              ),
              const SizedBox(height: 8),
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('${price.toStringAsFixed(0)} EGP'),
            ],
          ),
        ),
      ),
    );
  }
}
