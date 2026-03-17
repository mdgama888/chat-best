import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_detail.dart';
import 'create_group_screen.dart';
import 'select_contact_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});
  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> with SingleTickerProviderStateMixin {
  TabController? _tabController;
  
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  
  int _unreadPrivate = 3;
  int _unreadGroups = 1;

  final List<Map<String, dynamic>> _allChats = [
    {
      "name": "Магомед",
      "lastMsg": "Брат, за сколько Приору отдашь?",
      "time": "12:45",
      "avatar": "М",
      "unreadCount": 2,
      "isOnline": true,
      "isTyping": false,
      "avatarColor": Colors.blue,
    },
    {
      "name": "Ахмед (Маркет)",
      "lastMsg": "Салам! Велосипед в наличии?",
      "time": "10:20",
      "avatar": "А",
      "unreadCount": 0,
      "isOnline": false,
      "isTyping": false,
      "avatarColor": Colors.green,
    },
    {
      "name": "Патимат",
      "lastMsg": "Спасибо, кроссовки подошли!",
      "time": "Вчера",
      "avatar": "П",
      "unreadCount": 1,
      "isOnline": true,
      "isTyping": true,
      "avatarColor": Colors.purple,
    },
  ];

  List<Map<String, dynamic>> get _filteredChats {
    if (_searchQuery.isEmpty) return _allChats;
    return _allChats.where((chat) {
      return chat['name'].toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  late List<Map<String, dynamic>> communityGroups;

  // --- ЛОГИКА СОХРАНЕНИЯ ---
  Future<void> _loadGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString('saved_groups_list');
    if (savedData != null) {
      setState(() {
        List<dynamic> decoded = jsonDecode(savedData);
        communityGroups = decoded.map((item) => Map<String, dynamic>.from(item)).toList();
      });
    }
  }

  Future<void> _saveGroups() async {
    final prefs = await SharedPreferences.getInstance();
    String encoded = jsonEncode(communityGroups);
    await prefs.setString('saved_groups_list', encoded);
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    communityGroups = [
      {
        "name": "Рынок Хасавюрт 🛒", 
        "members": "12.4K", 
        "lastMsg": "Почем сегодня помидоры?",
        "lastUser": "Магомед",
        "time": "5 мин", 
        "img": "🍎", 
        "unreadCount": 3, 
        "category": "Торговля",
        "isVerified": true,
      },
      {
        "name": "Попутчики Махачкала 🚗", 
        "members": "5.2K", 
        "lastMsg": "Выезжаю через 10 мин, есть 2 места",
        "lastUser": "Ахмед",
        "time": "15 мин", 
        "img": "🚘", 
        "unreadCount": 0, 
        "category": "Транспорт",
        "isVerified": false,
      },
    ];

    _loadGroups();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {Color backgroundColor = Colors.green}) {
    if (_scaffoldMessengerKey.currentState != null) {
      _scaffoldMessengerKey.currentState!.showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _archiveChat(int index) {
    final chatName = _allChats[index]['name'];
    _showSnackBar("Чат с $chatName архивирован", backgroundColor: Colors.blue);
  }

  void _deleteChat(int index) {
    final chatName = _allChats[index]['name'];
    setState(() {
      _allChats.removeAt(index);
    });
    _showSnackBar("Чат с $chatName удален", backgroundColor: Colors.red);
  }

  void _deleteGroup(int index) {
    setState(() {
      communityGroups.removeAt(index);
    });
    _saveGroups();
    _showSnackBar("Группа удалена", backgroundColor: Colors.red);
  }

  void _showArchivedChats() {
    _showSnackBar("Архив чатов (скоро будет)", backgroundColor: Colors.cyan);
  }

  void _showCreateMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))
      ),
      builder: (context) => Column(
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
            "Создать новое",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 20),
          
          // Новый личный чат с поиском контактов
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.cyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.person_add, color: Colors.cyan),
            ),
            title: const Text(
              "Новый личный чат",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
            subtitle: const Text(
              "Начните общение с другом",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            onTap: () async {
              Navigator.pop(context);
              
              final selectedUser = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SelectContactScreen()),
              );

              if (selectedUser != null) {
                bool exists = _allChats.any((chat) => chat['name'] == selectedUser['name']);
                
                if (!exists) {
                  setState(() {
                    _allChats.insert(0, {
                      "name": selectedUser['name'],
                      "lastMsg": "Начните общение",
                      "time": "только что",
                      "avatar": selectedUser['avatar'],
                      "unreadCount": 0,
                      "isOnline": selectedUser['status'] == "в сети",
                      "isTyping": false,
                      "avatarColor": selectedUser['color'],
                    });
                  });
                }
                
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatDetailScreen(
                      userName: selectedUser['name'],
                    ),
                  ),
                );
              }
            },
          ),
          
          // Создать группу
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.cyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.group_add, color: Colors.cyan),
            ),
            title: const Text(
              "Создать группу",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
            subtitle: const Text(
              "Общайтесь с друзьями",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            onTap: () async {
              Navigator.pop(context); // Закрываем меню
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateGroupScreen()),
              );

              if (result != null) {
                setState(() {
                  communityGroups.insert(0, {
                    "name": result['name'],
                    "members": "1",
                    "lastMsg": result['desc'] ?? "Группа создана",
                    "lastUser": "Вы",
                    "time": "только что",
                    "img": result['img'] ?? "👥",
                    "unreadCount": 0,
                    "isVerified": false,
                    "category": result['category'] ?? "Общение",
                  });
                });
                _saveGroups(); // Сохраняем в SharedPreferences
                _tabController?.animateTo(1); // Переключаем на вкладку групп
                _showSnackBar("Группа '${result['name']}' создана!");
              }
            },
          ),
          
          // Архив чатов
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.cyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.archive, color: Colors.cyan),
            ),
            title: const Text(
              "Архив чатов",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
            subtitle: const Text(
              "Скрытые и архивные чаты",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            onTap: () {
              Navigator.pop(context);
              _showArchivedChats();
            },
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: _scaffoldMessengerKey,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
          title: const Text(
            "Aqua Messenger",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.archive_outlined, color: Colors.cyan),
              onPressed: _showArchivedChats,
            ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.cyan,
            indicatorWeight: 3,
            labelColor: Colors.cyan,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: "ЛИЧНЫЕ"),
              Tab(text: "ГРУППЫ"),
            ],
          ),
        ),
        body: Column(
          children: [
            // Поисковая строка в стиле WhatsApp
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Поиск сообщений...",
                  hintStyle: const TextStyle(color: Colors.grey),
                  prefixIcon: const Icon(Icons.search, color: Colors.cyan, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            setState(() {
                              _searchQuery = '';
                              _searchController.clear();
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.1),
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildChatList(_filteredChats, false),
                  _buildChatList(communityGroups, true),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.cyan,
          onPressed: () => _showCreateMenu(context),
          child: const Icon(Icons.edit_note, color: Colors.black, size: 30),
        ),
      ),
    );
  }

  Widget _buildChatList(List<Map<String, dynamic>> chats, bool isGroup) {
    if (chats.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isGroup ? Icons.group_off : Icons.chat_bubble_outline,
              color: Colors.white10,
              size: 80,
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty 
                  ? (isGroup ? "Нет активных групп" : "Нет активных чатов")
                  : "Ничего не найдено",
              style: const TextStyle(color: Colors.grey),
            ),
            if (_searchQuery.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                  });
                },
                child: const Text("Сбросить поиск", style: TextStyle(color: Colors.cyan)),
              ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: chats.length,
      itemBuilder: (context, index) {
        final chat = chats[index];
        final isUnread = chat['unreadCount'] > 0;
        
        return Slidable(
          key: ValueKey(chat['name']),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              SlidableAction(
                onPressed: (_) => _archiveChat(index),
                backgroundColor: Colors.blueAccent,
                icon: Icons.archive,
                label: 'В архив',
              ),
              SlidableAction(
                onPressed: (_) => isGroup ? _deleteGroup(index) : _deleteChat(index),
                backgroundColor: Colors.redAccent,
                icon: Icons.delete,
                label: 'Удалить',
              ),
            ],
          ),
          child: ListTile(
            onTap: () {
              setState(() {
                chat['unreadCount'] = 0;
                if (isGroup) {
                  _unreadGroups = communityGroups.fold(0, (sum, g) => sum + (g['unreadCount'] as int));
                } else {
                  _unreadPrivate = _allChats.fold(0, (sum, c) => sum + (c['unreadCount'] as int));
                }
              });
              
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatDetailScreen(
                    userName: chat['name'],
                    isGroup: isGroup,
                  ),
                ),
              );
            },
            leading: Stack(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: isGroup 
                      ? Colors.cyan.withOpacity(0.2) 
                      : (chat['avatarColor'] ?? Colors.cyan).withOpacity(0.2),
                  child: Text(
                    isGroup ? (chat['img'] ?? "👥") : (chat['avatar'] ?? "?"),
                    style: TextStyle(
                      color: isGroup ? Colors.white : (chat['avatarColor'] ?? Colors.cyan),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (!isGroup && (chat['isOnline'] ?? false))
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    chat['name'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  chat['time'] ?? "только что",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            subtitle: Row(
              children: [
                if (chat['isTyping'] == true)
                  const Text(
                    "печатает...",
                    style: TextStyle(
                      color: Colors.cyan,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                else
                  Expanded(
                    child: Text(
                      chat['lastMsg'] ?? (isGroup ? "Группа создана" : ""),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isUnread ? Colors.white70 : Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ),
                if ((chat['unreadCount'] ?? 0) > 0)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.cyan,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${chat['unreadCount']}",
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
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