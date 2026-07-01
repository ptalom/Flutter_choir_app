import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chant.dart';
import 'dart:math';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeTab> {
  bool isLoading = true;

  List<Chant> derniersChants = [];
  int totalChoristes = 0;
  int totalChants = 0;
  String verset = '';
  Map<String, dynamic>? choristeDuMois;

  final firestore = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  String userName = 'Choriste'; // ← variable pour le nom
  String? userAvatar;

  final List<String> versets = [
    'Philippiens 4:13 - Je puis tout par celui qui me fortifie.',
    'Psaume 23:1 - L’Éternel est mon berger, je ne manquerai de rien.',
    'Ésaïe 40:31 - Mais ceux qui espèrent en l’Éternel renouvellent leur force.',
    'Matthieu 5:16 - Que votre lumière brille devant les hommes.'
  ];

  @override
  void initState() {
    super.initState();
    verset = versets[Random().nextInt(versets.length)];
    fetchUserName();
    fetchHomeData();
  }

  // 🔹 Récupérer le nom et l'avatar de l'utilisateur depuis Firestore
  Future<void> fetchUserName() async {
    try {
      final user = auth.currentUser;
      if (user == null) return;

      final doc = await firestore.collection('users').doc(user.uid).get();

      if (doc.exists) {
        setState(() {
          userName = doc.data()?['name'] ?? 'Choriste';
          userAvatar = doc.data()?['avatar']; // si tu stockes un URL d'avatar
        });
      }
    } catch (e) {
      print('Erreur récupération nom utilisateur : $e');
    }
  }

  // 🔹 Récupérer les données de l'accueil
  Future<void> fetchHomeData() async {
    try {
      // 🎵 Deux derniers chants
      final chantsSnapshot = await firestore
          .collection('chants')
          .orderBy('createdAt', descending: true)
          .limit(2)
          .get();

      derniersChants = chantsSnapshot.docs
          .map((doc) => Chant.fromMap(doc.data(), doc.id))
          .toList();

      // 👥 Total choristes
      final choristesSnapshot =
          await firestore.collection('choristes').get();
      totalChoristes = choristesSnapshot.size;

      // 🎵 Total chants
      final chantsAllSnapshot =
          await firestore.collection('chants').get();
      totalChants = chantsAllSnapshot.size;

      // 🎤 Choriste du mois (random)
      if (choristesSnapshot.docs.isNotEmpty) {
        final randomDoc = choristesSnapshot.docs[
            Random().nextInt(choristesSnapshot.docs.length)];

        choristeDuMois = randomDoc.data();
      }

      setState(() => isLoading = false);
    } catch (e) {
      print('Erreur fetch home data : $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accueil')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 👋 Bienvenue
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundImage: userAvatar != null
                            ? NetworkImage(userAvatar!)
                            : null,
                        child: userAvatar == null
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Bienvenue, $userName !',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // 📖 Verset
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        verset,
                        style: const TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🎵 Derniers chants
                  const Text(
                    '🎵 Derniers chants ajoutés',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...derniersChants.map((chant) => Card(
                        child: ListTile(
                          title: Text(
                            chant.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle:
                              Text('${chant.author ?? ""} • ${chant.year ?? ""}'),
                          trailing: Text(chant.style ?? ''),
                        ),
                      )),

                  const SizedBox(height: 20),

                  // 🎤 Choriste du mois
                  if (choristeDuMois != null) ...[
                    const Text(
                      '🎤 Choriste du mois',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      color: Colors.purple.shade50,
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person),
                        ),
                        title: Text(
                          choristeDuMois!['name'] ?? 'Choriste',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(choristeDuMois!['voice'] ?? ''),
                        trailing:
                            const Icon(Icons.star, color: Colors.orange),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // 📊 Stats
                  Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text(
                                'Total des Choristes',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$totalChoristes',
                                style: const TextStyle(
                                  fontSize: 40, // ← taille agrandie
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text(
                                'Total des Chants',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$totalChants',
                                style: const TextStyle(
                                  fontSize: 40, // ← taille agrandie
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 📢 Rappel
                  Card(
                    color: Colors.orange.shade50,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        '🎵 Grandes activités à venir : \n  - Concert du 20e Anniversaire'
                        '\n  - Concert de Pâques \n  - Concert Tripatite',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}