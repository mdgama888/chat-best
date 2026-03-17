import 'package:flutter/material.dart';
import 'chat_detail.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, String> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product['name'] ?? 'Товар')),
      body: Column(
        children: [
          // БЛОК ФОТО: Теперь показывает реальное изображение
          Container(
            height: 300, // Увеличил высоту для красоты
            width: double.infinity,
            color: Colors.black12,
            child: (product['image'] != null && product['image']!.isNotEmpty)
                ? Image.network(
                    product['image']!,
                    fit: BoxFit.contain, // Чтобы фото не обрезалось
                    errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.broken_image, size: 80, color: Colors.white24),
                  )
                : const Icon(Icons.image, size: 80, color: Colors.white24),
          ),
          
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['price'] ?? '', 
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.cyan)
                ),
                const SizedBox(height: 8),
                Text(product['name'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    Text(" ${product['loc']}", style: const TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
                const Divider(height: 30),
                const Text("ОПИСАНИЕ:", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Colors.grey)),
                const SizedBox(height: 8),
                Text(
                  product['desc'] != null && product['desc']!.isNotEmpty 
                      ? product['desc']! 
                      : "Продавец не добавил описание, но товар точно достойный!", 
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatDetailScreen(
                        userName: product['name'] ?? 'Продавец',
                        productData: product, 
                      ),
                    ),
                  );
                },
                child: const Text(
                  "НАПИСАТЬ ПРОДАВЦУ", 
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
