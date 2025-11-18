import 'package:flutter/material.dart';
import 'package:tp7_front/models/user.dart'; // Importez le modèle User
import 'package:tp7_front/screens/departement_list_screen.dart';

import 'package:tp7_front/screens/etudiants_screen.dart';
import 'package:tp7_front/screens/formations_screen.dart';
import 'package:tp7_front/screens/matieres_screen.dart';
import 'package:tp7_front/screens/login.dart';
import 'package:tp7_front/services/auth_service.dart';

class AppDrawer extends StatelessWidget {
  final User user; // Nouvelle propriété requise
  const AppDrawer({required this.user, super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color.fromARGB(255, 58, 183, 106);

    // Fonction pour créer les éléments de la liste
    Widget _buildDrawerItem(
        {required String title,
        required IconData icon,
        required VoidCallback onTap}) {
      return ListTile(
        title: Text(title, style: const TextStyle(fontSize: 16)),
        leading: Icon(icon, color: primaryColor),
        onTap: onTap,
      );
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // En-tête du Drawer Amélioré
          UserAccountsDrawerHeader(
            accountName: Text(
              'Nom Utilisateur',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(user.email ?? 'Email non disponible'),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: primaryColor, size: 40),
            ),
            decoration: const BoxDecoration(
              color: primaryColor,
            ),
          ),

          // ✅ Formations
          _buildDrawerItem(
            title: 'Formations',
            icon: Icons.school,
            onTap: () {
              Navigator.pop(context); // Ferme le drawer
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const FormationScreen()),
              );
            },
          ),

          // ✅ Étudiants
          _buildDrawerItem(
            title: 'Étudiants',
            icon: Icons.people,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EtudiantScreen()),
              );
            },
          ),

          // ✅ Matières
          _buildDrawerItem(
            title: 'Matières',
            icon: Icons.book_rounded,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MatiereScreen()),
              );
            },
          ),

          // ✅ Absences
          _buildDrawerItem(
            title: 'Absences',
            icon: Icons.calendar_today,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => DepartementListScreen()),
              );
            },
          ),

          const Divider(height: 1), // Séparation fine

          // 🚪 Logout
          _buildDrawerItem(
            title: 'Déconnexion',
            icon: Icons.logout,
            onTap: () async {
              await AuthService.logout(); // Supprime le token
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const Login()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
