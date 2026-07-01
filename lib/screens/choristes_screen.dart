import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChoristesScreen extends StatefulWidget {
  const ChoristesScreen({super.key});

  @override
  State<ChoristesScreen> createState() => _ChoristesScreenState();
}

class _ChoristesScreenState extends State<ChoristesScreen> {
  bool isLoading = true;
  List allChoristes = [];
  List filteredChoristes = [];

  final List<String> voices = ['Toutes', 'Soprano', 'Alto', 'Tenor', 'Bass'];
  String selectedVoice = 'Toutes';
  String searchQuery = '';

  final firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    fetchChoristes();
  }

  Future<void> fetchChoristes() async {
    try {
      final snapshot = await firestore
          .collection('choristes')
          .orderBy('name')
          .get();

      final data = snapshot.docs.map((doc) {
        final map = doc.data();
        map['id'] = doc.id; // utile si tu veux modifier/supprimer plus tard
        return map;
      }).toList();

      setState(() {
        allChoristes = data;
        applyFilters();
        isLoading = false;
      });
    } catch (e) {
      print('Erreur fetch choristes : $e');
      setState(() => isLoading = false);
    }
  }

  void applyFilters() {
    setState(() {
      filteredChoristes = allChoristes.where((r) {
        final name = (r['name'] ?? '').toString().toLowerCase();
        final voice = (r['voice'] ?? '').toString();
        final matchesSearch = name.contains(searchQuery.toLowerCase());
        final matchesVoice = selectedVoice == 'Toutes' || voice == selectedVoice;
        return matchesSearch && matchesVoice;
      }).toList();
    });
  }

  String avatarUrl(Map r) {
    if (r['avatar'] == null || r['avatar'].toString().isEmpty) return '';
    return r['avatar'];
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(title: const Text('Choristes')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // --- Recherche ---
            TextField(
              decoration: const InputDecoration(
                labelText: 'Rechercher par nom',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                searchQuery = val;
                applyFilters();
              },
            ),
            const SizedBox(height: 10),

            // --- Filtre par voix ---
            DropdownButtonFormField<String>(
              value: selectedVoice,
              items: voices
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  selectedVoice = val;
                  applyFilters();
                }
              },
              decoration: const InputDecoration(
                labelText: 'Filtrer par voix',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // --- Liste des choristes ---
            Expanded(
              child: filteredChoristes.isEmpty
                  ? const Center(child: Text('Aucun choriste trouvé'))
                  : ListView.builder(
                      itemCount: filteredChoristes.length,
                      itemBuilder: (context, index) {
                        final r = filteredChoristes[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: avatarUrl(r).isNotEmpty
                                ? NetworkImage(avatarUrl(r))
                                : null,
                            child: avatarUrl(r).isEmpty
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          title: Text(r['name'] ?? ''),
                          subtitle: Text(r['voice'] ?? ''),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}