import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/models/note.dart';
import 'package:tp7_front/screens/DashboardScreen.dart';
import 'package:tp7_front/services/note_api_service.dart';

class NoteFormScreen extends StatefulWidget {
  final Map etudiant;
  final VoidCallback onNoteAdded;

  const NoteFormScreen({
    super.key,
    required this.etudiant,
    required this.onNoteAdded,
  });

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final NoteApiService service = NoteApiService();
  
  // --- Nouvelle Palette de Couleurs (Bordeaux Cacao - Thème Clair) ---
  final Color primaryColor = const Color(0xFF7B1FA2); // Prune/Bordeaux Profond
  final Color accentColor = const Color(0xFFFFB300); // Ambre Chaud (pour icônes/accents)
  final Color backgroundColor = const Color(0xFFFAFAFA); // Fond très clair
  final Color cardColor = const Color(0xFFFFFFFF); // Couleur de carte sur fond clair
  final Color textColor = const Color(0xFF212121); // Texte sombre
  final Color hintColor = const Color(0xFF757575); // Texte d'indice
  final Color errorColor = const Color(0xFFD32F2F); // Rouge classique
  final Color successColor = const Color(0xFF388E3C); // Vert forêt pour le succès

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List matieres = [];
  Map<String, dynamic>? selectedMatiere;

  // Historique des notes
  List<Note> notesEtudiant = [];
  bool isNotesLoading = true;

  // Filtre par matière (Null = Toutes les matières)
  Map<String, dynamic>? selectedFilterMatiere;

  final String baseUrl = "http://10.0.2.2:8088";

  // Champ de formulaire
  double? valeurNote;

  @override
  void initState() {
    super.initState();
    _fetchMatieres();
    _loadNotesEtudiant();
  }

  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _fetchMatieres() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/matieres"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          matieres = data;
        });
      }
    } catch (e) {
      _showSnack("Erreur chargement matières : $e");
    }
  }

  Future<void> _loadNotesEtudiant() async {
    setState(() => isNotesLoading = true);
    try {
      final nce = widget.etudiant["id"] as int;
      final list = await service.getNotesByNce(nce);
      setState(() {
        notesEtudiant = list;
      });
    } catch (e) {
      _showSnack("Erreur de chargement des notes : $e");
    } finally {
      setState(() => isNotesLoading = false);
    }
  }

  List<Note> get filteredNotes {
    if (selectedFilterMatiere == null ||
        selectedFilterMatiere!['codMat'] == -1) {
      return notesEtudiant;
    }

    final int filterCodMat = selectedFilterMatiere!["codMat"];
    return notesEtudiant.where((note) => note.codMat == filterCodMat).toList();
  }

  // Calcul de la moyenne générale
  double get moyenneGenerale {
    if (notesEtudiant.isEmpty) return 0.0;
    double total = notesEtudiant.fold(0, (sum, n) => sum + n.valeurNote);
    return total / notesEtudiant.length;
  }

  // Calcul de la moyenne par matière
  double moyenneParMatiere(int codMat) {
    final notesMatiere = notesEtudiant.where((n) => n.codMat == codMat).toList();
    if (notesMatiere.isEmpty) return 0.0;
    double total = notesMatiere.fold(0, (sum, n) => sum + n.valeurNote);
    return total / notesMatiere.length;
  }

  // Statistiques par matière
  Map<int, Map<String, dynamic>> get statistiquesParMatiere {
    Map<int, Map<String, dynamic>> stats = {};

    for (var matiere in matieres) {
      int codMat = matiere['codMat'];
      final notesMatiere = notesEtudiant.where((n) => n.codMat == codMat).toList();

      if (notesMatiere.isNotEmpty) {
        double total = notesMatiere.fold(0, (sum, n) => sum + n.valeurNote);
        double moyenne = total / notesMatiere.length;
        double min = notesMatiere.map((n) => n.valeurNote).reduce((a, b) => a < b ? a : b);
        double max = notesMatiere.map((n) => n.valeurNote).reduce((a, b) => a > b ? a : b);

        stats[codMat] = {
          'nomMatiere': matiere['intMat'],
          'nombre': notesMatiere.length,
          'moyenne': moyenne,
          'total': total,
          'min': min,
          'max': max,
        };
      }
    }

    return stats;
  }

  Future<void> _insertNote() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedMatiere == null) {
      _showSnack("Veuillez sélectionner une matière.");
      return;
    }

    try {
      final nce = widget.etudiant["id"];
      final codMat = selectedMatiere!["codMat"];

      if (nce == null) {
        _showSnack("Erreur: ID étudiant manquant");
        return;
      }
      if (codMat == null) {
        _showSnack("Erreur: ID matière manquant");
        return;
      }
      if (valeurNote == null) {
        _showSnack("Erreur: Valeur de note manquante");
        return;
      }

      final note = Note(
        nce: nce,
        codMat: codMat,
        valeurNote: valeurNote!,
      );

      await service.insert(note);
      await _loadNotesEtudiant(); // Recharge pour mettre à jour la moyenne
      widget.onNoteAdded();
      _showSnack("Note ajoutée pour ${widget.etudiant['nom']} !");

      // Réinitialiser le formulaire
      setState(() {
        valeurNote = null;
        selectedMatiere = null;
      });
      _formKey.currentState!.reset();
    } catch (e) {
      _showSnack("Erreur d'ajout : $e");
      print("Erreur détaillée: $e");
    }
  }

  Future<void> _deleteNote(Note note) async {
    try {
      await service.delete(note);
      await _loadNotesEtudiant(); // Recharge pour mettre à jour la moyenne
      _showSnack("Note supprimée");
    } catch (e) {
      _showSnack("Erreur de suppression : $e");
    }
  }

  Future<void> _editNoteDialog(Note note) async {
    double? newValue = note.valeurNote;
    final TextEditingController controller =
        TextEditingController(text: newValue.toString());
    final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>(); // Ajout de la clé pour le formulaire de dialogue

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        // Style de la boîte de dialogue
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            Icon(Icons.edit_note, color: primaryColor),
            const SizedBox(width: 10),
            Text("Modifier la Note", style: TextStyle(color: textColor)),
          ],
        ),
        content: Form(
          key: dialogFormKey,
          child: TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: "Nouvelle valeur",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
            ),
            onChanged: (v) => newValue = double.tryParse(v),
            validator: (value) =>
                value == null || double.tryParse(value) == null
                    ? "Entrez un nombre valide"
                    : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Annuler", style: TextStyle(color: hintColor)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (dialogFormKey.currentState!.validate()) {
                if (newValue != null && newValue != note.valeurNote) {
                  try {
                    await service.update(Note(
                      nce: note.nce,
                      codMat: note.codMat,
                      valeurNote: newValue!,
                    ));
                    Navigator.pop(ctx);
                    await _loadNotesEtudiant(); // Recharge pour mettre à jour la moyenne
                    _showSnack("Note modifiée avec succès");
                  } catch (e) {
                    _showSnack("Erreur lors de la modification: $e");
                  }
                } else {
                  Navigator.pop(ctx);
                }
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor, foregroundColor: Colors.white),
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final etudiant = widget.etudiant;

    return Scaffold(
      backgroundColor: backgroundColor, // Utilisation du fond clair
      appBar: AppBar(
        title: Text('Notes de ${etudiant['nom']}'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white, // Texte blanc sur Appbar foncée
        centerTitle: true,
        elevation: 0, // Enlève l'ombre pour un look plus moderne
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Voir le Dashboard',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DashboardScreen(
                    etudiant: widget.etudiant,
                    notesEtudiant: notesEtudiant,
                    matieres: matieres,
                    statistiquesParMatiere: statistiquesParMatiere,
                    moyenneGenerale: moyenneGenerale,
                    primaryColor: primaryColor, // Passe la nouvelle couleur
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            _buildNoteForm(etudiant),
            const SizedBox(height: 30),
            Divider(color: primaryColor.withOpacity(0.3), thickness: 1.5),
            const SizedBox(height: 10),
            _buildNotesList(),
          ],
        ),
      ),
    );
  }

  // Ajustement des couleurs pour la note (utilisant l'Ambre pour le seuil moyen)
  Color _getColorForNote(double note) {
    if (note >= 16) return successColor; // Vert
    if (note >= 14) return successColor.withOpacity(0.7); // Vert clair
    if (note >= 12) return accentColor; // Ambre
    if (note >= 10) return accentColor.withOpacity(0.7); // Ambre clair
    return errorColor; // Rouge
  }
  
  // Style de décoration pour les champs de formulaire (centralisé)
  InputDecoration get _inputDecoration => InputDecoration(
    contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: BorderSide(color: hintColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: BorderSide(color: primaryColor, width: 2.0),
    ),
    labelStyle: TextStyle(color: primaryColor),
    hintStyle: TextStyle(color: hintColor),
    fillColor: cardColor,
    filled: true,
  );


  // --- Nouveau design du formulaire ---
  Widget _buildNoteForm(Map etudiant) {
    return Card(
      elevation: 8,
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "📝 Saisie de Note",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: primaryColor),
              ),
              const SizedBox(height: 15),
              // Carte d'information de l'étudiant stylisée
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                      backgroundColor: primaryColor,
                      child: const Icon(Icons.person, color: Colors.white)),
                  title: Text("${etudiant['prenom']} ${etudiant['nom']}",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: textColor)),
                  subtitle: Text(
                      "NCE: ${etudiant['id']} | Classe: ${etudiant['classe']?['nomClass'] ?? 'N/A'}", style: TextStyle(color: hintColor)),
                ),
              ),
              const SizedBox(height: 20),
              // Champ de sélection de matière
              DropdownButtonFormField<Map<String, dynamic>>(
                decoration: _inputDecoration.copyWith(
                  labelText: "Sélectionner matière *",
                  prefixIcon: Icon(Icons.menu_book, color: primaryColor),
                ),
                value: selectedMatiere,
                items:
                    matieres.map<DropdownMenuItem<Map<String, dynamic>>>((m) {
                  return DropdownMenuItem(
                    value: m,
                    child: Text(m['intMat'] ?? 'Matière inconnue', style: TextStyle(color: textColor)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedMatiere = value;
                  });
                },
                validator: (value) =>
                    value == null ? "Sélection obligatoire" : null,
              ),
              const SizedBox(height: 15),
              // Champ de saisie de note
              TextFormField(
                key: ValueKey(valeurNote),
                initialValue: valeurNote?.toString(),
                decoration: _inputDecoration.copyWith(
                  labelText: 'Valeur de la note * (0.0 - 20.0)',
                  prefixIcon: Icon(Icons.score, color: primaryColor),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (v) => valeurNote = double.tryParse(v),
                validator: (value) =>
                    value == null || double.tryParse(value) == null || double.tryParse(value)! < 0 || double.tryParse(value)! > 20
                        ? "Entrez un nombre valide entre 0 et 20."
                        : null,
              ),
              const SizedBox(height: 30),
              // Bouton d'ajout
              ElevatedButton.icon(
                onPressed: _insertNote,
                icon: const Icon(Icons.save_rounded, size: 24),
                label: const Text('Enregistrer la note',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Nouveau design de la liste et des filtres ---
  Widget _buildNotesList() {
    double totalGlobal = notesEtudiant.fold(0, (sum, n) => sum + n.valeurNote);
    double totalMatiere = 0;
    
    // Correction de la logique de totalMatiere pour gérer le cas où le filtre est null
    if (selectedFilterMatiere != null && selectedFilterMatiere!['codMat'] != -1) {
      totalMatiere = notesEtudiant
          .where((n) => n.codMat == selectedFilterMatiere!['codMat'])
          .fold(0, (sum, n) => sum + n.valeurNote);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Historique des notes (${filteredNotes.length})',
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
        ),
        const SizedBox(height: 15),
        _buildMatiereFilter(),
        const SizedBox(height: 15),
        // Carte de résumé des totaux/moyennes
        Card(
          elevation: 2,
          color: accentColor.withOpacity(0.1), // Utilisation de l'accentColor
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Icon(Icons.star, color: accentColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    selectedFilterMatiere == null || selectedFilterMatiere!['codMat'] == -1
                        ? 'Moyenne générale : ${moyenneGenerale.toStringAsFixed(2)} / 20'
                        : 'Total pour ${selectedFilterMatiere!['intMat']} : ${totalMatiere.toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600, color: textColor),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        isNotesLoading
            ? Center(child: CircularProgressIndicator(color: primaryColor))
            : filteredNotes.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(selectedFilterMatiere == null
                          ? 'Aucune note enregistrée pour cet étudiant.'
                          : 'Aucune note trouvée pour cette matière.',
                          style: TextStyle(color: hintColor)),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredNotes.length,
                    itemBuilder: (context, index) {
                      final n = filteredNotes[index];

                      final matiereNom = matieres.firstWhere(
                          (m) => m['codMat'] == n.codMat,
                          orElse: () =>
                              {'intMat': 'Code: ${n.codMat}'})['intMat'];

                      // Design de la ListTile
                      final noteColor = _getColorForNote(n.valeurNote);
                      
                      return Card(
                        elevation: 3,
                        color: cardColor,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Container(
                            width: 55,
                            height: 55,
                            decoration: BoxDecoration(
                              color: noteColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: noteColor, width: 2)
                            ),
                            child: Center(
                              child: Text(n.valeurNote.toStringAsFixed(1),
                                  style: TextStyle(
                                      color: noteColor,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18)),
                            ),
                          ),
                          title: Text(
                            '$matiereNom',
                            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
                          ),
                          subtitle: Text("Code Matière: ${n.codMat}", style: TextStyle(color: hintColor)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit_note_rounded, color: accentColor),
                                onPressed: () => _editNoteDialog(n),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete_forever_rounded, color: errorColor),
                                onPressed: () => _deleteNote(n),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ],
    );
  }

  // Nouveau design pour le filtre de matière
  Widget _buildMatiereFilter() {
    final List<Map<String, dynamic>?> filterOptions = [
      {'codMat': -1, 'intMat': 'Toutes les matières'}
    ];
    filterOptions.addAll(matieres.cast<Map<String, dynamic>>());

    final currentValue = selectedFilterMatiere ??
        filterOptions.firstWhere((m) => m!['codMat'] == -1,
            orElse: () => filterOptions.first);

    return DropdownButtonFormField<Map<String, dynamic>?>(
      decoration: _inputDecoration.copyWith(
        labelText: "Filtrer par matière",
        prefixIcon: Icon(Icons.filter_list, color: primaryColor),
      ),
      value: currentValue,
      items: filterOptions.map<DropdownMenuItem<Map<String, dynamic>?>>((m) {
        return DropdownMenuItem(
          value: m,
          child: Text(m!['intMat'] ?? 'Matière inconnue', style: TextStyle(color: textColor)),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedFilterMatiere =
              (value != null && value['codMat'] == -1) ? null : value;
        });
      },
    );
  }
}