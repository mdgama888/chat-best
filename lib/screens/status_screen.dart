import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> with TickerProviderStateMixin {
  // Список моих опубликованных статусов
  final List<Map<String, dynamic>> _myStatuses = [];

  // Статусы контактов
  final List<Map<String, dynamic>> _contactsStatuses = [
    {"name": "Магомед", "avatar": "М", "time": "10 мин назад", "viewed": false, "color": Colors.blue, "hasStatus": true},
    {"name": "Ахмед", "avatar": "А", "time": "1 час назад", "viewed": true, "color": Colors.green, "hasStatus": true},
    {"name": "Патимат", "avatar": "П", "time": "3 часа назад", "viewed": false, "color": Colors.purple, "hasStatus": true},
    {"name": "Ислам", "avatar": "И", "time": "Вчера", "viewed": true, "color": Colors.orange, "hasStatus": false},
  ];

  // Для анимаций
  late AnimationController _animationController;
  Timer? _statusTimer;
  int _currentStatusIndex = 0;

  // Список цветов для веба (вместо Colors.primaries)
  final List<Color> _statusColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.purple,
    Colors.orange,
    Colors.pink,
    Colors.teal,
    Colors.amber,
    Colors.cyan,
    Colors.indigo,
  ];

  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Статусы",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            color: Colors.grey[900],
            itemBuilder: (context) => [
              const PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.settings, color: Colors.cyan),
                    SizedBox(width: 8),
                    Text("Настройки"),
                  ],
                ),
              ),
              const PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.lock, color: Colors.cyan),
                    SizedBox(width: 8),
                    Text("Конфиденциальность"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // РАЗДЕЛ: МОЙ СТАТУС
          Card(
            color: Colors.grey[900],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: Stack(
                children: [
                  _buildAvatarCircle(_myStatuses.isNotEmpty, _myStatuses.any((s) => !s['viewed']), "Я"),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.cyan,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: const Icon(Icons.add, size: 16, color: Colors.black),
                    ),
                  ),
                ],
              ),
              title: const Text(
                "Мой статус",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
              ),
              subtitle: Text(
                _myStatuses.isEmpty ? "Нажмите, чтобы добавить статус" : "Обновлено: ${_myStatuses.first['time']}",
                style: TextStyle(color: Colors.grey[400], fontSize: 13),
              ),
              trailing: _myStatuses.isNotEmpty
                  ? Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.cyan,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _myStatuses.length.toString(),
                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    )
                  : null,
              onTap: _myStatuses.isEmpty ? _addStatus : () => _viewStatus(_myStatuses.first),
            ),
          ),

          const SizedBox(height: 20),

          // РАЗДЕЛ: НЕДАВНИЕ ОБНОВЛЕНИЯ
          Row(
            children: [
              Container(
                width: 3,
                height: 20,
                color: Colors.cyan,
              ),
              const SizedBox(width: 8),
              const Text(
                "НЕДАВНИЕ ОБНОВЛЕНИЯ",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // СПИСОК КОНТАКТОВ СО СТАТУСАМИ
          ..._contactsStatuses.where((c) => c['hasStatus']).map((contact) => Card(
            color: Colors.grey[900],
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(8),
              leading: _buildAvatarCircle(contact['hasStatus'], contact['viewed'], contact['avatar'], color: contact['color']),
              title: Text(
                contact['name'],
                style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 15),
              ),
              subtitle: Text(
                contact['time'],
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
              trailing: const Icon(Icons.more_vert, color: Colors.grey),
              onTap: contact['hasStatus'] ? () => _viewStatus(contact, name: contact['name']) : null,
            ),
          )),

          // РАЗДЕЛ: ПРОСМОТРЕННЫЕ
          if (_contactsStatuses.any((c) => !c['hasStatus']))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 20,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "ПРОСМОТРЕННЫЕ",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

          // КОНТАКТЫ БЕЗ СТАТУСОВ
          ..._contactsStatuses.where((c) => !c['hasStatus']).map((contact) => Card(
            color: Colors.grey[900],
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(8),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: contact['color'].withOpacity(0.2),
                child: Text(
                  contact['avatar'],
                  style: TextStyle(color: contact['color'], fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              title: Text(
                contact['name'],
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
              subtitle: const Text(
                "Нет статусов",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey),
              onTap: () {},
            ),
          )),

          const SizedBox(height: 20),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addStatus,
        backgroundColor: Colors.cyan,
        icon: const Icon(Icons.camera_alt, color: Colors.black),
        label: const Text(
          "Добавить",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // Виджет красивой обводки вокруг аватарки
  Widget _buildAvatarCircle(bool hasStatus, bool viewed, String label, {Color? color}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: hasStatus 
          ? Border.all(color: viewed ? Colors.grey : Colors.cyan, width: 2.5)
          : null,
      ),
      child: CircleAvatar(
        radius: 28,
        backgroundColor: color ?? Colors.grey[800],
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // Логика добавления статуса
  void _addStatus() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Добавить статус",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            _buildMenuTile(
              icon: Icons.photo,
              label: "Из галереи",
              onTap: () {
                Navigator.pop(context);
                _addFakeImageStatus();
              },
            ),
            _buildMenuTile(
              icon: Icons.text_fields,
              label: "Текстовый статус",
              onTap: () {
                Navigator.pop(context);
                _showTextStatusDialog();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile({required IconData icon, required String label, required VoidCallback onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.cyan.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.cyan),
      ),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }

  // Добавление фейкового фото-статуса
  void _addFakeImageStatus() {
    final now = DateTime.now();
    setState(() {
      _myStatuses.insert(0, {
        "color": _statusColors[_random.nextInt(_statusColors.length)],
        "time": "${now.hour}:${now.minute.toString().padLeft(2, '0')}",
        "viewed": false,
        "type": "image",
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("✅ Статус опубликован!"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Диалог для текстового статуса
  void _showTextStatusDialog() {
    final TextEditingController textController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          "Новый статус",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: textController,
          autofocus: true,
          maxLines: 3,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: "О чем вы думаете?",
            hintStyle: TextStyle(color: Colors.grey[600]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.grey[800],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Отмена", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyan,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              if (textController.text.isNotEmpty) {
                setState(() {
                  _myStatuses.insert(0, {
                    "text": textController.text,
                    "time": "Только что",
                    "viewed": false,
                    "type": "text",
                  });
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Опубликовать"),
          ),
        ],
      ),
    );
  }

  // Продвинутый просмотр статуса
  void _viewStatus(Map<String, dynamic> status, {String? name}) {
    _animationController.forward();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            // Основной контент
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black,
              child: status['type'] == 'text'
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: FadeTransition(
                          opacity: _animationController,
                          child: Text(
                            status['text'],
                            style: const TextStyle(fontSize: 28, color: Colors.white, height: 1.5),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            color: status['color'] ?? Colors.cyan,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.image, size: 100, color: Colors.white54),
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          "Фото-статус",
                          style: TextStyle(color: Colors.white54, fontSize: 16),
                        ),
                      ],
                    ),
            ),

            // Верхняя панель
            Positioned(
              top: 40,
              left: 20,
              right: 20,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.cyan,
                    child: Text(
                      name != null ? name[0] : "Я",
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name ?? "Мой статус",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          status['time'],
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      _animationController.reverse();
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),

            // Нижняя панель с кнопками
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(Icons.favorite_border, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("❤️ Лайк"), duration: Duration(seconds: 1)),
                    );
                  }),
                  _buildActionButton(Icons.comment, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("💬 Ответ"), duration: Duration(seconds: 1)),
                    );
                  }),
                  _buildActionButton(Icons.share, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("📤 Поделиться"), duration: Duration(seconds: 1)),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    ).then((_) {
      // Отмечаем как просмотренный
      if (name != null && mounted) {
        setState(() {
          for (var c in _contactsStatuses) {
            if (c['name'] == name) {
              c['viewed'] = true;
            }
          }
        });
      }
    });
  }

  Widget _buildActionButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onTap,
      ),
    );
  }
}