import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SelectContactScreen extends StatefulWidget {
  const SelectContactScreen({super.key});

  @override
  State<SelectContactScreen> createState() => _SelectContactScreenState();
}

class _SelectContactScreenState extends State<SelectContactScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredUsers = [];

  void _runFilter(String query) async {
    if (query.isEmpty) {
      setState(() => _filteredUsers = []);
      return;
    }

    // Ищем в Firebase людей, чьё имя начинается на введенный текст
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: query + '\uf8ff')
        .get();

    setState(() {
      _filteredUsers = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: const Text("Новый чат", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.cyan),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: _runFilter,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Поиск людей...",
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.cyan),
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredUsers.length,
              itemBuilder: (context, index) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.cyan,
                  child: Text(
                    _filteredUsers[index]['avatar'] ?? "?",
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(
                  _filteredUsers[index]['name'] ?? "Без имени",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  _filteredUsers[index]['status'] ?? "в сети",
                  style: TextStyle(
                    color: (_filteredUsers[index]['status'] == "в сети") 
                        ? Colors.cyan : Colors.grey
                  ),
                ),
                onTap: () {
                  Navigator.pop(context, _filteredUsers[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}