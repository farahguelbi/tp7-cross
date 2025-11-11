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
  List etudiants = [];
  final GlobalKey<FormState> _etudiantFormKey = GlobalKey<FormState>();

  final String baseUrl = "http://10.0.2.2:8088";
  final Color primaryColor = const Color.fromARGB(255, 58, 183, 106);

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

  void showEtudiantDialog({Map? etudiant}) {
    final prenomController = TextEditingController(text: etudiant?["prenom"]);
    final nomController = TextEditingController(text: etudiant?["nom"]);
    final dateController = TextEditingController(text: etudiant?["dateNais"]);
    final lieuController = TextEditingController(text: etudiant?["lieuNais"]);
    final bool isEditing = etudiant != null;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEditing ? "Modifier étudiant" : "Ajouter un étudiant",
            style: TextStyle(color: primaryColor)),
        content: SingleChildScrollView(
          child: Form(
            key: _etudiantFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextFormField(prenomController, "Prénom"),
                _buildTextFormField(nomController, "Nom"),
                _buildTextFormField(lieuController, "Lieu de naissance"),
                // Champ Date de Naissance
                TextFormField(
                  controller: dateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Date de naissance",
                    icon: Icon(Icons.calendar_today),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Champ obligatoire" : null,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1970),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      dateController.text =
                          picked.toIso8601String().split('T')[0];
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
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
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
            child: Text(isEditing ? "Modifier" : "Ajouter"),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFormField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        validator: (val) =>
            val == null || val.isEmpty ? "Champ obligatoire" : null,
      ),
    );
  }

  // --- Widget build ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Étudiants - ${widget.classeNom} "),
        backgroundColor: primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- En-tête et Bouton d'Ajout Étudiant ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Liste des étudiants (${etudiants.length})",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor)),
                ElevatedButton.icon(
                  onPressed: () => showEtudiantDialog(),
                  icon: const Icon(Icons.person_add, size: 18),
                  label: const Text("Ajouter"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white),
                ),
              ],
            ),
            const Divider(),

            // --- Liste des étudiants ---
            Expanded(
              child: etudiants.isEmpty
                  ? const Center(
                      child: Text("Aucun étudiant inscrit dans cette classe."))
                  : ListView.builder(
                      itemCount: etudiants.length,
                      itemBuilder: (context, index) {
                        final e = etudiants[index];
                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 4, horizontal: 16),
                            leading: CircleAvatar(
                              backgroundColor: primaryColor.withOpacity(0.1),
                              child: Icon(Icons.person_outline,
                                  color: primaryColor),
                            ),
                            title: Text(
                              "${e["prenom"] ?? ""} ${e["nom"] ?? ""}",
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                                "Né le: ${e["dateNais"] ?? "?"} à ${e["lieuNais"] ?? "?"}"),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.blueAccent),
                                  onPressed: () =>
                                      showEtudiantDialog(etudiant: e),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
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
