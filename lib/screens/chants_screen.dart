import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chant.dart';
import 'chant_detail_screen.dart';

class ChantsScreen extends StatefulWidget {
  const ChantsScreen({super.key});

  @override
  State<ChantsScreen> createState() => _ChantsScreenState();
}

class _ChantsScreenState extends State<ChantsScreen> {
  final TextEditingController searchController = TextEditingController();
  final firestore = FirebaseFirestore.instance;
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chants'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openAddChantForm(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Barre de recherche
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: (val) {
                setState(() => searchQuery = val.toLowerCase());
              },
              decoration: InputDecoration(
                hintText: 'Rechercher un chant...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          setState(() => searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // 📜 Liste des chants
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore.collection('chants').orderBy('title').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Aucun chant trouvé'));
                }

                final allChants = snapshot.data!.docs
                    .map((doc) => Chant.fromMap(doc.data() as Map<String, dynamic>, doc.id))
                    .where((chant) => chant.title.toLowerCase().contains(searchQuery))
                    .toList();

                if (allChants.isEmpty) {
                  return const Center(child: Text('Aucun chant trouvé'));
                }

                return ListView.builder(
                  itemCount: allChants.length,
                  itemBuilder: (context, index) {
                    final chant = allChants[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          chant.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text('${chant.author ?? "Auteur inconnu"} • ${chant.year ?? ""}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChantDetailScreen(chant: chant),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- FORMULAIRE AJOUT CHANT ---
  void _openAddChantForm(BuildContext context) {
    final titleController = TextEditingController();
    final authorController = TextEditingController();
    final yearController = TextEditingController();
    final styleController = TextEditingController();
    final keyController = TextEditingController();
    final tempoController = TextEditingController();
    final themeController = TextEditingController();
    final lyricsController = TextEditingController();
    final translationController = TextEditingController();
    final audioSController = TextEditingController();
    final audioAController = TextEditingController();
    final audioTController = TextEditingController();
    final audioBController = TextEditingController();
    final audioFullController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un chant'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _buildTextField(titleController, 'Titre', required: true),
              _buildTextField(authorController, 'Auteur'),
              _buildTextField(yearController, 'Année', keyboardType: TextInputType.number),
              _buildTextField(styleController, 'Style'),
              _buildTextField(keyController, 'Tonalité'),
              _buildTextField(tempoController, 'Tempo'),
              _buildTextField(themeController, 'Thème'),
              _buildTextField(lyricsController, 'Paroles'),
              _buildTextField(translationController, 'Traduction'),
              _buildTextField(audioSController, 'Audio Soprano'),
              _buildTextField(audioAController, 'Audio Alto'),
              _buildTextField(audioTController, 'Audio Tenor'),
              _buildTextField(audioBController, 'Audio Bass'),
              _buildTextField(audioFullController, 'Audio Full'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Le titre est obligatoire')),
                );
                return;
              }

              final newChant = Chant(
                id: '', // Firestore générera l'ID
                title: titleController.text,
                author: authorController.text.isEmpty ? null : authorController.text,
                year: int.tryParse(yearController.text),
                style: styleController.text.isEmpty ? null : styleController.text,
                key: keyController.text.isEmpty ? null : keyController.text,
                tempo: tempoController.text.isEmpty ? null : tempoController.text,
                theme: themeController.text.isEmpty ? null : themeController.text,
                lyrics: lyricsController.text.isEmpty ? null : lyricsController.text,
                translation: translationController.text.isEmpty ? null : translationController.text,
                audioSoprano: audioSController.text.isEmpty ? null : audioSController.text,
                audioAlto: audioAController.text.isEmpty ? null : audioAController.text,
                audioTenor: audioTController.text.isEmpty ? null : audioTController.text,
                audioBass: audioBController.text.isEmpty ? null : audioBController.text,
                audioFull: audioFullController.text.isEmpty ? null : audioFullController.text,
              );

              try {
                await firestore.collection('chants').add(newChant.toMap());
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chant ajouté avec succès !')),
                );
              } catch (e) {
                print('Erreur ajout chant : $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Erreur lors de l\'ajout du chant')),
                );
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {bool required = false, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label + (required ? ' *' : ''),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

