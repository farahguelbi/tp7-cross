import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/screens/NoteClasseScreen.dart';

class NoteDepartementScreen extends StatefulWidget {
  const NoteDepartementScreen({super.key});

  @override
  State<NoteDepartementScreen> createState() => _NoteDepartementScreenState();
}

class _NoteDepartementScreenState extends State<NoteDepartementScreen> {
  // --- Palette de Couleurs (Bordeaux Cacao - Thème Clair) ---
  final Color primaryColor = const Color(0xFF7B1FA2); // Prune/Bordeaux Profond
  final Color accentColor = const Color(0xFFFFB300); // Ambre Chaud
  final Color backgroundColor = const Color(0xFFFAFAFA); // Fond très clair
  final Color cardColor = const Color(0xFFFFFFFF); // Couleur de carte
  final Color textColor = const Color(0xFF212121); // Texte sombre
  final Color hintColor = const Color(0xFF757575); // Texte d'indice

  final String baseUrl = "http://10.0.2.2:8088";

  List departements = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDepartements();
  }

  Future<void> _fetchDepartements() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/departements"));
      if (res.statusCode == 200) {
        setState(() => departements = json.decode(res.body));
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Échec du chargement des départements.")));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Erreur de connexion : $e")));
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigate(Map dep) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteClasseScreen(
          depId: dep["id"],
          depNom: dep["nomDept"],
          
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor, // Utilisation du fond clair
      appBar: AppBar(
        title: const Text("Départements - Notes"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white, // Texte blanc sur AppBar foncée
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : departements.isEmpty
              ? Center(
                  child: Text("Aucun département trouvé.", style: TextStyle(color: hintColor)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: departements.length,
                  itemBuilder: (context, i) {
                    final dep = departements[i];
                    return Card(
                      color: cardColor, // Couleur de carte claire
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: primaryColor.withOpacity(0.15),
                          child: Icon(Icons.apartment_rounded, color: primaryColor),
                        ),
                        title: Text(
                          dep["nomDept"] ?? "Département inconnu", 
                          style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                        subtitle: Text("ID: ${dep["id"] ?? 'N/A'}", style: TextStyle(color: hintColor)),
                        trailing: Icon(Icons.arrow_forward_ios, size: 18, color: accentColor), // Utilisation de l'accentColor
                        onTap: () => _navigate(dep),
                      ),
                    );
                  },
                ),
    );
  }
}