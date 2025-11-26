import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EtudiantListScreen extends StatefulWidget {
  final int classeId;
  final String classeNom;

  const EtudiantListScreen({
    super.key,
    required this.classeId,
    required this.classeNom,
  });

  @override
  State<EtudiantListScreen> createState() => _EtudiantListScreenState();
}

class _EtudiantListScreenState extends State<EtudiantListScreen> {
  // --- Palette de Couleurs (Bordeaux Cacao - Thème Clair) ---
  final Color primaryColor = const Color(0xFF7B1FA2); // Prune/Bordeaux Profond
  final Color accentColor = const Color(0xFFFFB300); // Ambre Chaud (pour icônes/accents)
  final Color backgroundColor = const Color(0xFFFAFAFA); // Fond très clair
  final Color cardColor = const Color(0xFFFFFFFF); // Couleur de carte sur fond clair
  final Color textColor = const Color(0xFF212121); // Texte sombre
  final Color hintColor = const Color(0xFF757575); // Texte d'indice
  final Color errorColor = const Color(0xFFD32F2F); // Rouge classique
  
  List etudiants = [];
  final GlobalKey<FormState> _etudiantFormKey = GlobalKey<FormState>();

  final String baseUrl = "http://10.0.2.2:8088";

  @override
  void initState() {
    super.initState();
    getEtudiantsByClasse();
  }

  // --- Logique d'API ---

  Future<void> getEtudiantsByClasse() async {
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/api/etudiants/classe/${widget.classeId}"),
      );
      if (res.statusCode == 200) {
        setState(() {
          etudiants = json.decode(res.body);
          // Tri par nom
          etudiants.sort((a, b) => (a["nom"] ?? "").compareTo(b["nom"] ?? ""));
        });
      } else {
        etudiants.clear();
      }
    } catch (e) {
      debugPrint("Exception getEtudiantsByClasse: $e");
    }
  }

  Future<void> addOrUpdateEtudiant({
    int? id,
    required String prenom,
    required String nom,
    required String dateNais,
    required String lieuNais,
  }) async {
    final url = id == null
        ? "$baseUrl/api/etudiants/add"
        : "$baseUrl/api/etudiants/$id";
    final method = id == null ? "POST" : "PUT";

    try {
      final bodyData = json.encode({
        "prenom": prenom,
        "nom": nom,
        "dateNais": dateNais,
        "lieuNais": lieuNais,
        // Utilise l'ID de classe passé au widget
        "classe": {"id": widget.classeId},
      });

      final res = await (method == "POST"
          ? http.post(Uri.parse(url),
              headers: {"Content-Type": "application/json"}, body: bodyData)
          : http.put(Uri.parse(url),
              headers: {"Content-Type": "application/json"}, body: bodyData));

      if (res.statusCode == 200 || res.statusCode == 201) {
        getEtudiantsByClasse();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(id == null
                  ? "Étudiant ajouté avec succès !"
                  : "Étudiant modifié avec succès !"),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Exception addOrUpdateEtudiant: $e");
    }
  }

  Future<void> deleteEtudiant(int id) async {
    try {
      final res = await http.delete(Uri.parse("$baseUrl/api/etudiants/$id"));
      if (res.statusCode == 200) {
        getEtudiantsByClasse();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Étudiant supprimé avec succès !")),
          );
        }
      }
    } catch (e) {
      debugPrint("Exception deleteEtudiant: $e");
    }
  }

  // --- Fonctions d'UI ---
  
  // Style de décoration pour les champs de formulaire (centralisé)
  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: primaryColor),
      hintStyle: TextStyle(color: hintColor),
      prefixIcon: Icon(icon, color: primaryColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: hintColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: primaryColor, width: 2.0),
      ),
    );
  }

  void showEtudiantDialog({Map? etudiant}) {
    final prenomController = TextEditingController(text: etudiant?["prenom"]);
    final nomController = TextEditingController(text: etudiant?["nom"]);
    final dateController = TextEditingController(text: etudiant?["dateNais"]);
    final lieuController = TextEditingController(text: etudiant?["lieuNais"]);
    final bool isEditing = etudiant != null;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(isEditing ? "✏️ Modifier étudiant" : "➕ Ajouter un étudiant",
            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Form(
            key: _etudiantFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextFormField(prenomController, "Prénom", Icons.person_outline),
                _buildTextFormField(nomController, "Nom", Icons.person_outline),
                _buildTextFormField(lieuController, "Lieu de naissance", Icons.location_on_outlined),
                // Champ Date de Naissance
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: TextFormField(
                    controller: dateController,
                    readOnly: true,
                    decoration: _inputDecoration("Date de naissance", Icons.calendar_today_rounded),
                    validator: (val) =>
                        val == null || val.isEmpty ? "Champ obligatoire" : null,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(1970),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            // Utilise le thème pour le DatePicker
                            data: ThemeData.light().copyWith(
                              colorScheme: ColorScheme.light(
                                primary: primaryColor, // Couleur principale
                                onPrimary: Colors.white,
                                surface: cardColor,
                                onSurface: textColor,
                              ),
                              dialogBackgroundColor: cardColor,
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        dateController.text =
                            picked.toIso8601String().split('T')[0];
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Annuler", style: TextStyle(color: hintColor)),
          ),
          ElevatedButton(
            onPressed: () {
              if (_etudiantFormKey.currentState!.validate()) {
                addOrUpdateEtudiant(
                  id: etudiant?["id"],
                  prenom: prenomController.text,
                  nom: nomController.text,
                  dateNais: dateController.text,
                  lieuNais: lieuController.text,
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor, foregroundColor: Colors.white),
            child: Text(isEditing ? "Modifier" : "Ajouter"),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFormField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: _inputDecoration(label, icon),
        style: TextStyle(color: textColor),
        validator: (val) =>
            val == null || val.isEmpty ? "Champ obligatoire" : null,
      ),
    );
  }

  // --- Widget build ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text("Étudiants - ${widget.classeNom} "),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- En-tête et Bouton d'Ajout Étudiant ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Liste des étudiants (${etudiants.length})",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryColor)),
                ElevatedButton.icon(
                  onPressed: () => showEtudiantDialog(),
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                  label: const Text("Ajouter"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8))),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Divider(color: primaryColor.withOpacity(0.3), thickness: 1.5),

            // --- Liste des étudiants ---
            Expanded(
              child: etudiants.isEmpty
                  ? Center(
                      child: Text("Aucun étudiant inscrit dans cette classe.",
                          style: TextStyle(color: hintColor)))
                  : ListView.builder(
                      itemCount: etudiants.length,
                      itemBuilder: (context, index) {
                        final e = etudiants[index];
                        return Card(
                          elevation: 4,
                          color: cardColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 16),
                            leading: CircleAvatar(
                              backgroundColor: primaryColor.withOpacity(0.15),
                              child: Icon(Icons.school,
                                  color: primaryColor, size: 24),
                            ),
                            title: Text(
                              "${e["prenom"] ?? ""} **${e["nom"] ?? ""}**",
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, color: textColor),
                            ),
                            subtitle: Text(
                                "NCE: ${e["id"] ?? "?"} | Né le: ${e["dateNais"] ?? "?"} à ${e["lieuNais"] ?? "?"}",
                                style: TextStyle(color: hintColor)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Icône Modifier (utilise accentColor)
                                IconButton(
                                  icon: Icon(Icons.edit_note_rounded,
                                      color: accentColor),
                                  onPressed: () =>
                                      showEtudiantDialog(etudiant: e),
                                ),
                                // Icône Supprimer (utilise errorColor)
                                IconButton(
                                  icon: Icon(Icons.delete_forever_rounded,
                                      color: errorColor),
                                  onPressed: () {
                                    if (e["id"] != null) {
                                      deleteEtudiant(e["id"]);
                                    }
                                  },
                                ),
                              ],
                            ),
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