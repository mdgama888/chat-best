import 'package:flutter/material.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedEmoji = "👥";
  bool _isPrivate = false;
  String _selectedCategory = "Общение";

  final List<String> _emojis = [
    "👥", "🛒", "🚗", "📢", "🍲", "⚽", "🕌", "🏗️",
    "💻", "📚", "🎮", "🎵", "✈️", "🏕️", "🍳", "👨‍🍳"
  ];

  final List<String> _categories = [
    "Общение", "Торговля", "Транспорт", "Новости", 
    "Кулинария", "Спорт", "Религия", "Строительство",
    "IT", "Образование", "Игры", "Музыка", "Путешествия"
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Создать группу"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            
            // Заголовок секции
            const Text(
              "Иконка группы",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.cyan),
            ),
            const SizedBox(height: 10),
            
            // Выбор иконки
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.cyan.withOpacity(0.2),
                    child: Text(_selectedEmoji, style: const TextStyle(fontSize: 50)),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.cyan,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: const Icon(Icons.edit, size: 20, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                "Нажмите на иконку для смены",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            const SizedBox(height: 20),
            
            // Горизонтальный список эмодзи
            Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                itemCount: _emojis.length,
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => setState(() => _selectedEmoji = _emojis[i]),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _selectedEmoji == _emojis[i] 
                          ? Colors.cyan.withOpacity(0.3) 
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: _selectedEmoji == _emojis[i]
                          ? Border.all(color: Colors.cyan, width: 2)
                          : null,
                    ),
                    child: Text(_emojis[i], style: const TextStyle(fontSize: 30)),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 25),
            
            // Поле названия
            const Text(
              "Название группы",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.cyan),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: "Например: Рынок Кизляр",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white10,
                prefixIcon: const Icon(Icons.group, color: Colors.cyan),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Поле описания
            const Text(
              "Описание группы",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.cyan),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Расскажите о группе...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white10,
                prefixIcon: const Icon(Icons.description, color: Colors.cyan),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Выбор категории
            const Text(
              "Категория",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.cyan),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  dropdownColor: Colors.grey[900],
                  style: const TextStyle(color: Colors.white),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.cyan),
                  items: _categories.map((String category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedCategory = newValue;
                      });
                    }
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Переключатель приватности
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(_isPrivate ? Icons.lock : Icons.public, color: Colors.cyan),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_isPrivate ? "Приватная" : "Публичная", 
                               style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(_isPrivate ? "Только по приглашению" : "Видна всем", 
                               style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                  Switch(
                    value: _isPrivate,
                    activeColor: Colors.cyan,
                    onChanged: (v) => setState(() => _isPrivate = v),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),

            // ФИНАЛЬНАЯ КНОПКА
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  if (_nameController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Напишите название группы!")),
                    );
                    return;
                  }
                  // Возвращаем данные новой группы
                  Navigator.pop(context, {
                    "name": _nameController.text,
                    "img": _selectedEmoji,
                    "category": _selectedCategory,
                    "desc": _descriptionController.text,
                    "isPrivate": _isPrivate,
                    "members": "1",
                    "lastMsg": "Группа создана",
                    "lastUser": "Вы",
                    "time": "только что",
                    "unreadCount": 0,
                    "isVerified": false,
                  });
                },
                child: const Text("СОЗДАТЬ ГРУППУ", 
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}