import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/chat_screen.dart';
import 'screens/market_screen.dart';
import 'screens/ai_screen.dart';
import 'screens/add_product_screen.dart';
import 'screens/status_screen.dart';
import 'screens/contacts_screen.dart'; // 👈 ИМПОРТ НОВОГО ЭКРАНА КОНТАКТОВ

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp();
    print("✅ Firebase готов");
    
    await FirebaseAuth.instance.signInAnonymously();
    print("✅ Вход выполнен");
    
  } catch (e) {
    print("❌ Ошибка при старте: $e");
  }

  runApp(const AquaApp());
}

class AquaApp extends StatelessWidget {
  const AquaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorSchemeSeed: Colors.cyan,
        textTheme: GoogleFonts.robotoTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  Future<void> _createProfileIfNew(User user) async {
    try {
      final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final doc = await userDoc.get();

      if (!doc.exists) {
        await userDoc.set({
          'uid': user.uid,
          'name': 'Пользователь ${user.uid.substring(0, 5)}',
          'status': 'в сети',
          'avatar': user.email?[0].toUpperCase() ?? '?',
          'lastSeen': FieldValue.serverTimestamp(),
          'email': user.email ?? '',
        });
        print("✅ Профиль создан");
      }
    } catch (e) {
      print("❌ Ошибка создания профиля: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: CircularProgressIndicator(color: Colors.cyan),
            ),
          );
        }
        
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 80),
                  const SizedBox(height: 20),
                  const Text(
                    "Ошибка подключения",
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Проверьте интернет и перезапустите",
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const AuthWrapper()),
                      );
                    },
                    child: const Text("Повторить"),
                  ),
                ],
              ),
            ),
          );
        }
        
        if (snapshot.hasData) {
          _createProfileIfNew(snapshot.data!);
          return MainLayout();
        }
        
        return const LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Future<void> _signInAnonymously(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка входа: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.chat, size: 100, color: Colors.cyan),
              const SizedBox(height: 30),
              const Text(
                "Добро пожаловать в Aqua!",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              const Text(
                "Бесплатный мессенджер с AI-помощником и встроенным маркетом",
                style: TextStyle(color: Colors.grey, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => _signInAnonymously(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "Войти анонимно",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});
  
  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _index = 0;
  String searchQuery = "";

  List<Map<String, String>> allProducts = [
    {"name": "iPhone 15 Pro", "price": "95 000 ₽", "loc": "Хасавюрт", "image": ""},
    {"name": "Велосипед", "price": "12 500 ₽", "loc": "Махачкала", "image": ""},
    {"name": "Приора", "price": "450 000 ₽", "loc": "Хасавюрт", "image": ""},
  ];

  void _addNewProduct(Map<String, String> newProduct) {
    setState(() => allProducts.insert(0, newProduct));
  }

  void _deleteProduct(int index) {
    setState(() => allProducts.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> filteredProducts = allProducts.where((p) {
      final productName = p['name'] ?? '';
      return productName.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    // 👇 ДОБАВЛЯЕМ ЭКРАН КОНТАКТОВ В СПИСОК ВКЛАДОК
    final List<Widget> _tabs = [
      const ChatListScreen(),
      MarketplaceScreen(
        products: filteredProducts,
        onDelete: _deleteProduct,
      ),
      const AiChatScreen(),
      const StatusScreen(),
      const ContactsScreen(), // 👈 НОВАЯ ВКЛАДКА "КОНТАКТЫ"
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: _index == 1 
          ? TextField(
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: const InputDecoration(
                hintText: "Поиск в Aqua...",
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.cyan),
              ),
            )
          : const Text("Aqua Friends", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: _index != 1,
      ),
      body: _tabs[_index],
      floatingActionButton: _index == 1 
        ? FloatingActionButton.extended(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddProductScreen()),
              );
              if (result != null && result is Map<String, String>) {
                _addNewProduct(result);
              }
            },
            icon: const Icon(Icons.add_a_photo, color: Colors.black),
            label: const Text("Продать", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.cyan,
          )
        : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (v) => setState(() {
          _index = v;
          searchQuery = "";
        }),
        // 👇 ДОБАВЛЯЕМ НОВЫЙ ПУНКТ НАВИГАЦИИ
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: "Чаты"),
          NavigationDestination(icon: Icon(Icons.storefront), label: "Маркет"),
          NavigationDestination(icon: Icon(Icons.smart_toy_outlined), label: "AI"),
          NavigationDestination(icon: Icon(Icons.camera_alt), label: "Статусы"),
          NavigationDestination(icon: Icon(Icons.contacts), label: "Контакты"), // 👈 НОВЫЙ ПУНКТ
          NavigationDestination(icon: Icon(Icons.person_outline), label: "Я"),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.cyan,
            child: Icon(Icons.person, size: 50, color: Colors.black),
          ),
          const SizedBox(height: 15),
          const Text(
            "Магомед Гаджиев",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text(
            "Хасавюрт, Дагестан",
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 25),

          Row(
            children: [
              _buildStatCard("Объявления", "12", Icons.shopping_bag),
              _buildStatCard("Рейтинг", "5.0", Icons.star),
            ],
          ),
          const SizedBox(height: 20),

          _buildProfileMenu(Icons.location_on, "Сменить регион", "Хасавюрт"),
          _buildProfileMenu(Icons.notifications, "Уведомления", "Включены"),
          _buildProfileMenu(Icons.security, "Безопасность", ""),
          _buildProfileMenu(Icons.help_outline, "Помощь и поддержка", ""),
          
          const SizedBox(height: 30),
          
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () {},
              child: const Text("Выйти из аккаунта", style: TextStyle(color: Colors.redAccent)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, color: Colors.cyan),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileMenu(IconData icon, String title, String trailing) {
    return ListTile(
      leading: Icon(icon, color: Colors.cyan),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(trailing, style: const TextStyle(color: Colors.grey)),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: () {},
    );
  }
}