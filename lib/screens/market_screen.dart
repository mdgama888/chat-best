import 'package:flutter/material.dart';
import 'product_detail.dart';

class MarketplaceScreen extends StatelessWidget {
  final List<Map<String, String>> products;
  final Function(int) onDelete; // Функция удаления

  const MarketplaceScreen({
    super.key, 
    required this.products, 
    required this.onDelete
  });

  @override
  Widget build(BuildContext context) {
    // Показываем заглушку, если товаров нет
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[700]),
            const SizedBox(height: 16),
            Text(
              "Здесь пока пусто",
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              "Нажмите кнопку 'Продать' и добавьте товар",
              style: TextStyle(color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, 
        childAspectRatio: 0.75, // Немного изменил для лучшего вида
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: products.length,
      itemBuilder: (context, i) {
        final product = products[i];
        final hasImage = product['image'] != null && product['image']!.isNotEmpty;
        
        return GestureDetector(
          onTap: () => Navigator.push(
            context, 
            MaterialPageRoute(
              builder: (c) => ProductDetailScreen(product: product)
            )
          ),
          // ДОЛГОЕ НАЖАТИЕ ДЛЯ УДАЛЕНИЯ
          onLongPress: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Удалить товар?"),
                content: Text("Вы уверены, что хотите удалить ${product['name']}?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context), 
                    child: const Text("Отмена")
                  ),
                  TextButton(
                    onPressed: () {
                      onDelete(i);
                      Navigator.pop(context);
                      
                      // Показываем уведомление об удалении
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("${product['name']} удален"),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }, 
                    child: const Text(
                      "Удалить", 
                      style: TextStyle(color: Colors.red)
                    )
                  ),
                ],
              ),
            );
          },
          child: Card(
            clipBehavior: Clip.antiAlias,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                // Основной контент
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Фото товара
                    Expanded(
                      flex: 3,
                      child: Container(
                        width: double.infinity,
                        color: Colors.white10,
                        child: hasImage
                            ? Image.network(
                                product['image']!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: Colors.white10,
                                  child: const Icon(
                                    Icons.broken_image, 
                                    size: 40, 
                                    color: Colors.white24
                                  ),
                                ),
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    color: Colors.white10,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        value: loadingProgress.expectedTotalBytes != null
                                            ? loadingProgress.cumulativeBytesLoaded / 
                                              loadingProgress.expectedTotalBytes!
                                            : null,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  );
                                },
                              )
                            : const Icon(Icons.image, size: 40, color: Colors.white24),
                      ),
                    ),
                    // Информация о товаре
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Цена
                            Text(
                              product['price'] ?? '',
                              style: const TextStyle(
                                color: Colors.cyan, 
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            // Название
                            Text(
                              product['name'] ?? '', 
                              maxLines: 2, 
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14),
                            ),
                            // Локация
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on, 
                                  size: 12, 
                                  color: Colors.grey[600]
                                ),
                                const SizedBox(width: 2),
                                Expanded(
                                  child: Text(
                                    product['loc'] ?? '', 
                                    style: TextStyle(
                                      fontSize: 11, 
                                      color: Colors.grey[600]
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                // Индикатор "Новое" для самого свежего товара
                if (i == 0) // Пометим только самый свежий товар
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.cyan,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "НОВОЕ", 
                        style: TextStyle(
                          color: Colors.black, 
                          fontSize: 10, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ),
                // Кнопка быстрого удаления (опционально)
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => onDelete(i),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}