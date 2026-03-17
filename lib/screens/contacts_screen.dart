import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat_detail.dart';
import 'add_contact_screen.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  // 👇 МЕТОД УДАЛЕНИЯ КОНТАКТА
  Future<void> _deleteContact(BuildContext context, String contactId) async {
    try {
      await FirebaseFirestore.instance.collection('contacts').doc(contactId).delete();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Контакт удален"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Ошибка: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // 👇 МЕТОД ОЧИСТКИ ДУБЛИКАТОВ
  Future<void> _removeDuplicates(BuildContext context) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('contacts')
          .where('ownerId', isEqualTo: currentUser.uid)
          .get();

      final batch = FirebaseFirestore.instance.batch();
      final Set<String> seenPhones = {};
      bool hasDuplicates = false;

      for (var doc in snapshot.docs) {
        String phone = doc['phone'] ?? '';
        if (seenPhones.contains(phone)) {
          batch.delete(doc.reference);
          hasDuplicates = true;
        } else {
          seenPhones.add(phone);
        }
      }

      if (hasDuplicates) {
        await batch.commit();
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("✅ Дубликаты удалены"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("ℹ️ Дубликатов не найдено"),
              backgroundColor: Colors.blue,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Ошибка: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: const Text("Контакты", style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.cleaning_services, color: Colors.cyan),
            onPressed: () => _removeDuplicates(context),
            tooltip: "Очистить дубликаты",
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.cyan),
            onPressed: () {
              // TODO: реализовать поиск
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_add, color: Colors.cyan),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AddContactScreen()),
              );
              if (result == true && context.mounted) {
                // Контакт добавлен
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('contacts')
            .where('ownerId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),
                  const SizedBox(height: 16),
                  Text(
                    "Ошибка: ${snapshot.error}",
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Проверьте индекс Firebase",
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
              ),
            );
          }
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.cyan),
            );
          }

          final contacts = snapshot.data?.docs ?? [];

          if (contacts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.contacts, size: 80, color: Colors.grey[700]),
                  const SizedBox(height: 16),
                  const Text(
                    "Контактов пока нет",
                    style: TextStyle(color: Colors.grey, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Нажмите + чтобы добавить",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contactData = contacts[index].data() as Map<String, dynamic>;
              final contactId = contacts[index].id;
              
              return Card(
                color: Colors.grey[900],
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.cyan.withOpacity(0.2),
                    child: Text(
                      (contactData['name'] as String)[0].toUpperCase(),
                      style: const TextStyle(color: Colors.cyan, fontSize: 18),
                    ),
                  ),
                  title: Text(
                    contactData['name'],
                    style: const TextStyle(
                      color: Colors.white, 
                      fontWeight: FontWeight.bold
                    ),
                  ),
                  subtitle: Text(
                    contactData['phone'] ?? '',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  trailing: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                    color: Colors.grey[900],
                    onSelected: (value) {
                      if (value == 'chat') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatDetailScreen(
                              userName: contactData['name'],
                            ),
                          ),
                        );
                      } else if (value == 'delete') {
                        _deleteContact(context, contactId);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'chat',
                        child: ListTile(
                          leading: Icon(Icons.chat, color: Colors.cyan),
                          title: Text("Написать", style: TextStyle(color: Colors.white)),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'call',
                        child: ListTile(
                          leading: Icon(Icons.call, color: Colors.cyan),
                          title: Text("Позвонить", style: TextStyle(color: Colors.white)),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'video',
                        child: ListTile(
                          leading: Icon(Icons.videocam, color: Colors.cyan),
                          title: Text("Видеозвонок", style: TextStyle(color: Colors.white)),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete, color: Colors.redAccent),
                          title: Text("Удалить", style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ], // 👈 ЗАКРЫТА СКОБКА
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}