import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final Map<String, String> product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Проверяем, есть ли ссылка на фото
    final String? imageUrl = product['image'];

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // БЛОК ФОТО
            Expanded(
              child: (imageUrl != null && imageUrl.isNotEmpty)
                  ? Image.network(imageUrl, fit: BoxFit.cover, width: double.infinity)
                  : Container(
                      color: Colors.white10,
                      width: double.infinity,
                      child: const Icon(Icons.image, color: Colors.white24),
                    ),
            ),
            // ТЕКСТ ТОВАРА
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product['price'] ?? '0 ₽', 
                       style: const TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold)),
                  Text(product['name'] ?? 'Товар', 
                       maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
