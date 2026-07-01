import 'package:flutter/material.dart';
import 'home_tab.dart';
import 'chants_screen.dart';
import 'choristes_screen.dart';
import 'profil_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const HomeTab(),
    const ChantsScreen(),
    const ChoristesScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: Colors.blue,      // couleur de l'icône sélectionnée
        unselectedItemColor: Colors.grey,    // couleur des icônes non sélectionnées
        type: BottomNavigationBarType.fixed, // garde toutes les icônes visibles
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.music_note), label: 'Chants'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Choristes'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
