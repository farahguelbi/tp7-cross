import 'package:flutter/material.dart';
import 'package:tp7_front/components/drawer.dart'; 
import 'package:tp7_front/models/user.dart';
import 'package:tp7_front/screens/%E2%80%8ENoteDepartementScreen%E2%80%8E.dart';

import 'package:tp7_front/screens/classe_screen.dart';
import 'package:tp7_front/screens/departement_list_screen.dart';
import 'package:tp7_front/screens/etudiants_screen.dart';
import 'package:tp7_front/screens/formations_screen.dart';
import 'package:tp7_front/screens/matieres_screen.dart';

class Dashboard extends StatelessWidget {
  final User user;
  const Dashboard({required this.user, Key? key}) : super(key: key);

  // Widget pour construire les cartes de la grille avec le nouveau design
  Widget _buildDashboardCard(BuildContext context,
      {required String title,
      required IconData icon,
      required Widget screen,
      required Color color}) {
    // La couleur d'accent pour le fond de l'icône
    final Color accentColor = color.withOpacity(0.15); 
    
    return Card(
      // Augmentation de l'élévation pour un effet plus "flottant"
      elevation: 8, 
      // Coins plus arrondis
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            // Ajout d'une bordure colorée subtile
            border: Border.all(color: color.withOpacity(0.1), width: 1),
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Conteneur pour l'icône avec un fond d'accent
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, size: 36, color: color),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700, // Gras plus marqué
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- Nouvelle palette de couleurs ---
    // Bleu Profond (Matérial Blue 700)
    const Color primaryColor = Color(0xFF1976D2); 
    // Couleur de fond légère
    const Color lightBackgroundColor = Color(0xFFF5F7FA); 

    // Définir les éléments de navigation sous forme de liste de cartes
    // J'ai mis à jour les icônes pour un look plus "outlined" ou moderne
    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Formations',
        'icon': Icons.school_outlined,
        'screen': const FormationScreen()
      },
      {
        'title': 'Classes',
        'icon': Icons.groups_2_outlined,
        'screen': const ClasseScreen()
      },
      {
        'title': 'Étudiants',
        'icon': Icons.person_3_outlined,
        'screen': const EtudiantScreen()
      },
      {
        'title': 'Matières',
        'icon': Icons.book_outlined,
        'screen': const MatiereScreen()
      },
      {
        'title': 'Absences',
        'icon': Icons.calendar_today_outlined,
        'screen': DepartementListScreen()
      },
      {
        'title': 'Notes',
        'icon': Icons.score_outlined, // Icône plus pertinente pour les notes
        'screen': NoteDepartementScreen()
      },
    ];

    return Scaffold(
      backgroundColor: lightBackgroundColor, // Utilisation du fond clair
      appBar: AppBar(
        title: const Text("Tableau de Bord"),
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: Colors.white), // Icône du drawer en blanc
      ),
      // Passez l'utilisateur au AppDrawer pour afficher les infos
      drawer: AppDrawer(user: user),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0), // Marge légèrement augmentée
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Carte de Bienvenue (Design élégant) ---
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: primaryColor.withOpacity(0.1),
                    child: Icon(Icons.waving_hand_rounded,
                        color: primaryColor, size: 30),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Bonjour, vous êtes connecté en tant que:",
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email ?? 'Utilisateur',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900, // Très gras
                              color: primaryColor),
                              overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // --- Titre de Section ---
            Text(
              "🚀 Accès Rapide",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 15),

            // Grille des fonctionnalités
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 cartes par ligne
                crossAxisSpacing: 18.0, // Espacement légèrement augmenté
                mainAxisSpacing: 18.0,
                childAspectRatio: 1.1, // Légèrement plus carré
              ),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];
                return _buildDashboardCard(
                  context,
                  title: item['title'],
                  icon: item['icon'],
                  screen: item['screen'],
                  color: primaryColor,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}