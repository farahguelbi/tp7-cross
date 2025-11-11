import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class FormationScreen extends StatefulWidget {
  const FormationScreen({super.key});

  @override
  State<FormationScreen> createState() => _FormationScreenState();
}

class _FormationScreenState extends State<FormationScreen> {
  List formations = [];
  bool isLoading = true; // Indicateur de chargement
  final TextEditingController _titreController = TextEditingController();
  final String apiUrl = "http://10.0.2.2:8088/formations";
  final Color primaryColor = Color.fromARGB(255, 58, 183, 106);

  @override
  void initState() {
    super.initState();
    getFormations();
  }

  @override
  void dispose() {
    _titreController.dispose();
    super.dispose();
  }

  Future<void> getFormations() async {
    setState(() {
      isLoading = true; // Début du chargement
    });
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        setState(() {
          formations = json.decode(res.body);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de connexion : $e')),
        );
      }
    } finally {
      setState(() {
        isLoading = false; // Fin du chargement
      });
    }
  }

  Future<void> addFormation() async {
    if (_titreController.text.isEmpty) return;
    try {
      final res = await http.post(
        Uri.parse('$apiUrl/add'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'titre': _titreController.text}),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        Navigator.pop(context); // Fermer la modale
        await getFormations();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Formation ajoutée avec succès !")),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Échec de l'ajout: ${res.statusCode}")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur réseau lors de l\'ajout: $e')),
        );
      }
    }
  }

  void _showAddFormationDialog() {
    _titreController.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Ajouter une Formation"),
        content: TextField(
          controller: _titreController,
          decoration: InputDecoration(
            labelText: "Titre de la formation",
            border: const OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: primaryColor, width: 2.0),
            ),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: addFormation,
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
            child: const Text("Ajouter"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des Formations"),
        backgroundColor: primaryColor,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : formations.isEmpty
              ? const Center(child: Text("Aucune formation disponible."))
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: formations.length,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 4),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: Icon(Icons.class_rounded, color: primaryColor),
                        title: Text(
                          formations[index]["titre"] ?? "Titre inconnu",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        // Ajoutez ici des actions si vous souhaitez modifier/supprimer
                        trailing: const Icon(Icons.arrow_forward_ios,
                            size: 16, color: Colors.grey),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddFormationDialog,
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
