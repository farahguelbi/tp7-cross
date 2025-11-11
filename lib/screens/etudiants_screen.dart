import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EtudiantScreen extends StatefulWidget {
  const EtudiantScreen({super.key});

  @override
  State<EtudiantScreen> createState() => _EtudiantScreenState();
}

class _EtudiantScreenState extends State<EtudiantScreen> {
  List classes = [];
  List etudiants = [];
  int? selectedClasse;
  Future<void>? _classesFuture;

  final TextEditingController newClasseController = TextEditingController();
  final TextEditingController newClasseControllernb = TextEditingController();

  final String baseUrl = "http://10.0.2.2:8088";
  final Color primaryColor = Color.fromARGB(255, 58, 183, 106);
  final GlobalKey<FormState> _etudiantFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _classesFuture = getClasses();
  }

  @override
  void dispose() {
    newClasseController.dispose();
    newClasseControllernb.dispose();
    super.dispose();
  }

  Future<void> getClasses() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/classes"));
      if (res.statusCode == 200) {
        setState(() {
          classes = json.decode(res.body);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de chargement des classes: $e')),
        );
      }
    }
  }

  Future<void> getEtudiantsByClasse() async {
    if (selectedClasse == null) return;
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/api/etudiants/classe/$selectedClasse"),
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

  Future<void> addClasse() async {
    if (newClasseController.text.isEmpty ||
        newClasseControllernb.text.isEmpty ||
        int.tryParse(newClasseControllernb.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Veuillez remplir correctement les champs.")),
      );
      return;
    }
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/api/classes/add"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "nomClass": newClasseController.text,
          "nbr_etud": int.parse(newClasseControllernb.text),
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        newClasseController.clear();
        newClasseControllernb.clear();
        await getClasses();
        setState(() {
          selectedClasse = null;
          etudiants.clear();
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Classe ajoutée avec succès !")),
          );
        }
      }
    } catch (e) {
      debugPrint("Exception addClasse: $e");
    }
  }

  Future<void> deleteClasse() async {
    if (selectedClasse == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation"),
        content: const Text(
            "Êtes-vous sûr de vouloir supprimer cette classe et tous les étudiants associés ?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Annuler")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final res = await http
            .delete(Uri.parse("$baseUrl/api/classes/$selectedClasse"));
        if (res.statusCode == 200) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Classe supprimée avec succès !")),
            );
          }
          await getClasses();
          setState(() {
            selectedClasse = null;
            etudiants.clear();
          });
        }
      } catch (e) {
        debugPrint("Exception deleteClasse: $e");
      }
    }
  }

  Future<void> addOrUpdateEtudiant({
    int? id,
    required String prenom,
    required String nom,
    required String dateNais,
    required String lieuNais,
  }) async {
    if (selectedClasse == null) return;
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
        "classe": {"id": selectedClasse},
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des Étudiants 🧑‍🎓"),
        backgroundColor: primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- Section Ajout/Sélection de Classe ---
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- Sélection d'une classe ---
                    FutureBuilder(
                      future: _classesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(
                              child:
                                  LinearProgressIndicator(color: primaryColor));
                        }
                        return DropdownButtonFormField<int>(
                          decoration: InputDecoration(
                            border: const OutlineInputBorder(),
                            labelText: "Choisir une classe",
                            prefixIcon: Icon(Icons.list, color: primaryColor),
                          ),
                          value: selectedClasse,
                          items: classes.map<DropdownMenuItem<int>>((c) {
                            return DropdownMenuItem<int>(
                              value: c["id"],
                              child: Text(
                                  '${c["nomClass"] ?? "Classe inconnue"} (${c["nbr_etud"] ?? 0} places)'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedClasse = value;
                              etudiants
                                  .clear(); // Clear old list while loading new
                              getEtudiantsByClasse();
                            });
                          },
                        );
                      },
                    ),

                    // --- Suppression de classe ---
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // --- En-tête et Bouton d'Ajout Étudiant ---
            if (selectedClasse != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Étudiants de la classe (${etudiants.length})",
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
            if (selectedClasse != null) const Divider(),

            // --- Liste des étudiants ---
            Expanded(
              child: etudiants.isEmpty && selectedClasse != null
                  ? const Center(
                      child: Text("Aucun étudiant inscrit dans cette classe."))
                  : etudiants.isEmpty && selectedClasse == null
                      ? const Center(
                          child: Text(
                              "Sélectionnez une classe pour voir les étudiants."))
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
                                  backgroundColor:
                                      primaryColor.withOpacity(0.1),
                                  child: Icon(Icons.person_outline,
                                      color: primaryColor),
                                ),
                                title: Text(
                                  "${e["prenom"] ?? ""} ${e["nom"] ?? ""}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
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
