import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Importez ou définissez l'écran de liste des étudiants (à créer)
// Assurez-vous d'avoir une classe EtudiantListScreen qui prend un ID de classe.
import 'etudiant_list_screen.dart'; // Remplacez par le nom de fichier correct si nécessaire

class ClasseScreen extends StatefulWidget {
  const ClasseScreen({super.key});

  @override
  State<ClasseScreen> createState() => _ClasseScreenState();
}

class _ClasseScreenState extends State<ClasseScreen> {
  List classes = [];
  Future<void>? _classesFuture;

  final TextEditingController newClasseController = TextEditingController();
  final TextEditingController newClasseControllernb = TextEditingController();

  // Pour la modification
  final GlobalKey<FormState> _classeFormKey = GlobalKey<FormState>();

  final String baseUrl = "http://10.0.2.2:8088";
  final Color primaryColor = const Color.fromARGB(255, 58, 183, 106);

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

  // --- Logique d'API ---

  Future<void> getClasses() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/classes"));
      if (res.statusCode == 200) {
        setState(() {
          classes = json.decode(res.body);
          classes.sort(
              (a, b) => (a["nomClass"] ?? "").compareTo(b["nomClass"] ?? ""));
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

  Future<void> addClasse() async {
    if (newClasseController.text.isEmpty ||
        newClasseControllernb.text.isEmpty ||
        int.tryParse(newClasseControllernb.text) == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Veuillez remplir correctement les champs.")),
        );
      }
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

  Future<void> updateClasse({
    required int id,
    required String nomClass,
    required int nbrEtud,
  }) async {
    try {
      final res = await http.put(
        Uri.parse("$baseUrl/api/classes/$id"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "nomClass": nomClass,
          "nbr_etud": nbrEtud,
        }),
      );
      if (res.statusCode == 200) {
        await getClasses();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Classe modifiée avec succès !")),
          );
        }
      }
    } catch (e) {
      debugPrint("Exception updateClasse: $e");
    }
  }

  Future<void> deleteClasse(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation de suppression"),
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
        final res = await http.delete(Uri.parse("$baseUrl/api/classes/$id"));
        if (res.statusCode == 200) {
          await getClasses();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Classe supprimée avec succès !")),
            );
          }
        }
      } catch (e) {
        debugPrint("Exception deleteClasse: $e");
      }
    }
  }

  // --- Fonctions d'UI ---

  void showEditClasseDialog(Map classe) {
    final nomController = TextEditingController(text: classe["nomClass"] ?? "");
    final nbrController =
        TextEditingController(text: (classe["nbr_etud"] ?? 0).toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Modifier la classe ${classe["nomClass"]}",
            style: TextStyle(color: primaryColor)),
        content: Form(
          key: _classeFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nomController,
                decoration:
                    const InputDecoration(labelText: "Nom de la Classe"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Champ obligatoire" : null,
              ),
              TextFormField(
                controller: nbrController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: "Nombre d'étudiants"),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Champ obligatoire";
                  if (int.tryParse(val) == null) return "Doit être un nombre";
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () {
              if (_classeFormKey.currentState!.validate()) {
                updateClasse(
                  id: classe["id"],
                  nomClass: nomController.text,
                  nbrEtud: int.parse(nbrController.text),
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
            child: const Text("Modifier"),
          ),
        ],
      ),
    );
  }

  void _navigateToEtudiantList(Map classe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EtudiantListScreen(
          classeId: classe["id"],
          classeNom: classe["nomClass"],
        ),
      ),
    );
  }

  // --- Widget build ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des Classes "),
        backgroundColor: primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- Section Ajout de Classe ---
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: newClasseController,
                        decoration:
                            const InputDecoration(labelText: "Nom Classe"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: newClasseControllernb,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: "Nb Etud"),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add_circle, color: primaryColor),
                      onPressed: addClasse,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // --- En-tête de la liste ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Classes disponibles (${classes.length})",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor)),
                IconButton(
                  icon: Icon(Icons.refresh, color: primaryColor),
                  onPressed: () {
                    setState(() {
                      _classesFuture = getClasses();
                    });
                  },
                )
              ],
            ),
            const Divider(),

            // --- Liste des classes ---
            Expanded(
              child: FutureBuilder(
                future: _classesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                        child: CircularProgressIndicator(color: primaryColor));
                  }
                  if (classes.isEmpty) {
                    return const Center(
                        child: Text("Aucune classe disponible."));
                  }
                  return ListView.builder(
                    itemCount: classes.length,
                    itemBuilder: (context, index) {
                      final c = classes[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          onTap: () => _navigateToEtudiantList(c),
                          leading: CircleAvatar(
                            backgroundColor: primaryColor.withOpacity(0.1),
                            child: Icon(Icons.school, color: primaryColor),
                          ),
                          title: Text(c["nomClass"] ?? "Classe inconnue",
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("Places max: ${c["nbr_etud"] ?? 0}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.blueAccent),
                                onPressed: () => showEditClasseDialog(c),
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteClasse(c["id"]),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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
