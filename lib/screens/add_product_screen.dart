import 'package:flutter/material.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _cityController = TextEditingController();
  final _descController = TextEditingController();
  final _imageController = TextEditingController();
  
  String? _previewUrl;
  bool _isAiLoading = false;

  Future<void> _generateAiDescription() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Сначала напишите название!")));
      return;
    }
    setState(() => _isAiLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _descController.text = "Салам алейкум! Продаю свой ${_nameController.text}. Состояние идеальное, любые проверки. Реальному покупателю из г. ${_cityController.text} будет торг!";
      _isAiLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImage = _previewUrl?.isNotEmpty == true && 
                          _previewUrl!.length > 10;

    return Scaffold(
      appBar: AppBar(title: const Text("Новое объявление"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ТЕПЕРЬ НА ЭТО МОЖНО НАЖАТЬ
            GestureDetector(
              onTap: () {
                // При нажатии на иконку фокус переходит в поле ссылки
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Вставьте ссылку в поле 'Ссылка на фото' ниже")),
                );
              },
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                  image: hasImage 
                    ? DecorationImage(
                        image: NetworkImage(_previewUrl!), 
                        fit: BoxFit.cover
                      ) 
                    : null,
                ),
                child: !hasImage 
                  ? const Icon(Icons.add_a_photo, size: 40, color: Colors.cyan) 
                  : null,
              ),
            ),
            const SizedBox(height: 20),
            
            TextField(
              controller: _imageController,
              onChanged: (value) => setState(() {
                _previewUrl = value;
              }),
              decoration: const InputDecoration(
                labelText: "Ссылка на фото (URL)",
                prefixIcon: Icon(Icons.link),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Название товара", 
                border: OutlineInputBorder()
              ),
            ),
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Цена (₽)", 
                      border: OutlineInputBorder()
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: "Город", 
                      border: OutlineInputBorder()
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Описание",
                border: const OutlineInputBorder(),
                suffixIcon: _isAiLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12), 
                        child: CircularProgressIndicator(strokeWidth: 2)
                      )
                    : IconButton(
                        icon: const Icon(Icons.auto_awesome, color: Colors.cyan), 
                        onPressed: _generateAiDescription
                      ),
              ),
            ),
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan, 
                  foregroundColor: Colors.black
                ),
                onPressed: () {
                  if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Заполни поля, брат!"))
                    );
                    return;
                  }
                  Navigator.pop(context, {
                    "name": _nameController.text,
                    "price": "${_priceController.text} ₽",
                    "loc": _cityController.text,
                    "desc": _descController.text,
                    "image": _previewUrl ?? "",
                  });
                },
                child: const Text(
                  "Опубликовать", 
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}