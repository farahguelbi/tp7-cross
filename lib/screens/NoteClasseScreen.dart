import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/screens/NoteStudentScreen.dart';

class NoteClasseScreen extends StatefulWidget {
  final int depId;
  final String depNom;

  const NoteClasseScreen({
    super.key,
    required this.depId,
    required this.depNom,
  });

  @override
  State<NoteClasseScreen> createState() => _NoteClasseScreenState();
}

class _NoteClasseScreenState extends State<NoteClasseScreen> {
  // --- Palette Bordeaux Cacao ---
  final String baseUrl = "http://10.0.2.2:8088";
  final Color primaryColor = const Color(0xFF7B1FA2); // Prune/Bordeaux Profond
  final Color accentColor = const Color(0xFFFFB300); // Ambre Chaud
  final Color backgroundColor = const Color(0xFFFAFAFA); // Fond très clair
  final Color cardColor = const Color(0xFFFFFFFF); // Couleur de carte
  final Color textColor = const Color(0xFF212121); // Texte sombre
  final Color hintColor = const Color(0xFF757575); // Texte d'indice
  // ------------------------------
  
  List classes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchClasses();
  }

  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _fetchClasses() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/classes"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          classes = data;
          classes.sort(
              (a, b) => (a["nomClass"] ?? "").compareTo(b["nomClass"] ?? ""));
        });
      }
    } catch (e) {
      _showSnack("Erreur de chargement des classes : $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigateToEtudiantList(Map classe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteStudentScreen(
          classeId: classe["id"],
          classeNom: classe["nomClass"],
          // Je passe les couleurs pour la cohérence de l'écran suivant
         
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor, // Couleur de fond
      appBar: AppBar(
        title: Text('Classes de ${widget.depNom}'), // J'ai ajusté le titre pour le contexte
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18), // J'ai ajusté le padding pour le thème
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Classes disponibles (${classes.length})",
              style: TextStyle(
                  fontSize: 20, // J'ai ajusté la taille pour le thème
                  fontWeight: FontWeight.bold,
                  color: primaryColor),
            ),
            const SizedBox(height: 10), // Ajout d'un petit espace
            Divider(color: primaryColor.withOpacity(0.3), thickness: 1.5), // Ligne de séparation stylisée
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(color: primaryColor))
                  : classes.isEmpty
                      ? Center(child: Text("Aucune classe disponible.", style: TextStyle(color: hintColor))) // Couleur de texte
                      : ListView.builder(
                          itemCount: classes.length,
                          itemBuilder: (context, index) {
                            final c = classes[index];
                            return Card(
                              elevation: 4, // J'ai ajusté l'élévation pour le thème
                              color: cardColor, // Couleur de carte
                              margin: const EdgeInsets.symmetric(vertical: 8), // J'ai ajusté la marge pour le thème
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Coins arrondis
                              child: ListTile(
                                onTap: () => _navigateToEtudiantList(c),
                                leading: CircleAvatar(
                                  backgroundColor:
                                      primaryColor.withOpacity(0.15), // Couleur de fond du cercle
                                  child:
                                      Icon(Icons.class_rounded, color: primaryColor, size: 24), // Icône stylisée
                                ),
                                title: Text(c["nomClass"] ?? "Classe inconnue",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600, // J'ai ajusté le poids de police
                                        color: textColor)), // Couleur de texte
                                subtitle: Text(
                                    "Capacité: ${c["nbr_etud"] ?? 0} étudiants",
                                    style: TextStyle(color: hintColor)), // Couleur de sous-titre
                                trailing: Icon(Icons.arrow_forward_ios,
                                    size: 18, color: accentColor), // Utilisation de l'accentColor
                              ),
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