import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = true;

  late TextEditingController nameController;
  late TextEditingController emailController;

  String? selectedVoice;
  String? avatarUrl;
  String? choristeId;

  final List<String> voices = ['Soprano', 'Alto', 'Tenor', 'Bass'];

  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    loadChoristeData();
  }

  // 🔥 LOAD DATA
  Future<void> loadChoristeData() async {
    try {
      final user = auth.currentUser;
      if (user == null) throw Exception("Utilisateur non connecté");

      // 🔍 Cherche le choriste lié
      final query = await firestore
          .collection('choristes')
          .where('userId', isEqualTo: user.uid)
          .limit(1)
          .get();

      Map<String, dynamic> choristeData;

      if (query.docs.isEmpty) {
        // 🚨 Création automatique si inexistant
        final doc = await firestore.collection('choristes').add({
          'userId': user.uid,
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'voice': 'Soprano',
          'createdAt': FieldValue.serverTimestamp(),
        });

        choristeId = doc.id;

        choristeData = {
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'voice': 'Soprano',
        };
      } else {
        final doc = query.docs.first;
        choristeId = doc.id;
        choristeData = doc.data();
      }

      // 🧠 Initialisation
      nameController =
          TextEditingController(text: choristeData['name'] ?? '');
      emailController =
          TextEditingController(text: user.email ?? '');

      selectedVoice = choristeData['voice'];
      avatarUrl = choristeData['avatar']; // si tu stockes une URL

      setState(() => isLoading = false);
    } catch (e) {
      print('Erreur chargement profil : $e');

      nameController = TextEditingController();
      emailController = TextEditingController();
      selectedVoice = null;
      avatarUrl = null;

      setState(() => isLoading = false);
    }
  }

  // 🔥 UPDATE PROFILE
  Future<void> updateProfile() async {
    try {
      final user = auth.currentUser;

      if (user == null || choristeId == null) {
        throw Exception("Utilisateur ou choriste introuvable");
      }

      // 🔹 Update choriste
      await firestore.collection('choristes').doc(choristeId).update({
        'name': nameController.text.trim(),
        'voice': selectedVoice,
      });

      // 🔹 Update user (Firestore)
      await firestore.collection('users').doc(user.uid).update({
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
      });

      // 🔹 Update Firebase Auth email
      await user.updateEmail(emailController.text.trim());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour avec succès')),
      );
    } catch (e) {
      print('Erreur update profil : $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de la mise à jour')),
      );
    }
  }

  // 🔥 LOGOUT
  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content:
            const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await auth.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  // UI
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (avatarUrl != null)
              CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(avatarUrl!),
              ),

            const SizedBox(height: 10),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration:
                        const InputDecoration(labelText: 'Nom'),
                    validator: (v) =>
                        v!.isEmpty ? 'Veuillez entrer un nom' : null,
                  ),

                  const SizedBox(height: 10),

                  TextFormField(
                    controller: emailController,
                    decoration:
                        const InputDecoration(labelText: 'Email'),
                    validator: (v) =>
                        v!.isEmpty ? 'Veuillez entrer un email' : null,
                  ),

                  const SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    value: selectedVoice,
                    items: voices
                        .map((v) =>
                            DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => selectedVoice = v),
                    decoration:
                        const InputDecoration(labelText: 'Voix'),
                    validator: (v) => v == null
                        ? 'Veuillez sélectionner une voix'
                        : null,
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: updateProfile,
                      child: const Text('Mettre à jour'),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: logout,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              '© Golden Voices de Biyem Assi',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

/*
import 'package:flutter/material.dart';
//import '../services/pocketbase_service.dart';
import '../services/firebase_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = true;

  late TextEditingController nameController;
  late TextEditingController emailController;
  String? selectedVoice;
  String? avatarUrl;
  String? choristeId;

  final List<String> voices = ['Soprano', 'Alto', 'Tenor', 'Bass'];

  @override
  void initState() {
    super.initState();
    loadChoristeData();
  }

  Future<void> loadChoristeData() async {
    try {
      final user = pb.authStore.model;
      if (user == null) throw Exception("Utilisateur non connecté");

      // Récupère le choriste lié à ce user
      final res = await pb.collection('choristes').getList(
        page: 1,
        perPage: 1,
        filter: 'user="${user.id}"',
      );

      Map<String, dynamic> choristeData;
      if (res.items.isEmpty) {
        // Choriste introuvable → création automatique
        final newChoriste = await pb.collection('choristes').create(body: {
          'name': user.getStringValue('name') ?? '',
          'voice': 'Soprano',
          'user': user.id,
        });
        choristeId = newChoriste.id;
        choristeData = newChoriste.data;
      } else {
        final choriste = res.items.first;
        choristeId = choriste.id;
        choristeData = choriste.data;
      }

      // Initialisation des contrôleurs
      nameController = TextEditingController(text: choristeData['name'] ?? '');
      emailController = TextEditingController(text: user.getStringValue('email') ?? '');
      selectedVoice = choristeData['voice'];
      avatarUrl = choristeData['avatar']?['url'];

      setState(() => isLoading = false);
    } catch (e) {
      print('Erreur chargement profil : $e');
      // Initialisation minimale pour éviter les erreurs
      nameController = TextEditingController();
      emailController = TextEditingController();
      selectedVoice = null;
      avatarUrl = null;
      setState(() => isLoading = false);
    }
  }

  Future<void> updateProfile() async {
    try {
      final user = pb.authStore.model;
      if (user == null || choristeId == null) {
        throw Exception("Impossible de mettre à jour : utilisateur ou choriste introuvable");
      }

      // Mise à jour côté choriste
      await pb.collection('choristes').update(choristeId!, body: {
        'name': nameController.text,
        'voice': selectedVoice,
      });

      // Mise à jour côté user
      await pb.collection('users').update(user.id, body: {
        'name': nameController.text,
        'email': emailController.text,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour avec succès')),
      );
    } catch (e) {
      print('Erreur update profil : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de la mise à jour')),
      );
    }
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      pb.authStore.clear();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (avatarUrl != null)
              CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(avatarUrl!),
              ),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator: (v) => v!.isEmpty ? 'Veuillez entrer un nom' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => v!.isEmpty ? 'Veuillez entrer un email' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedVoice,
                    items: voices.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                    onChanged: (v) => setState(() => selectedVoice = v),
                    decoration: const InputDecoration(labelText: 'Voix'),
                    validator: (v) => v == null ? 'Veuillez sélectionner une voix' : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                      child: ElevatedButton(
                      onPressed: updateProfile,
                      child: const Text('Mettre à jour'),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: logout,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '© Golden Voices de Biyem Assi',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
*/