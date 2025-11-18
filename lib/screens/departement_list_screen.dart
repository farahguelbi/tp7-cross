import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/screens/classe_absence_screen.dart';

class DepartementListScreen extends StatefulWidget {
  const DepartementListScreen({super.key});

  @override
  State<DepartementListScreen> createState() => _DepartementListScreenState();
}

class _DepartementListScreenState extends State<DepartementListScreen> {
  final String baseUrl = "http://10.0.2.2:8088";
  final Color primaryColor = const Color.fromARGB(255, 58, 183, 106);

  List departements = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDepartements();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Future<void> _fetchDepartements() async {
    setState(() => isLoading = true);

    try {
      final res = await http.get(Uri.parse("$baseUrl/api/departements"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          departements = data;
        });
      }
    } catch (e) {
      _showSnack("Erreur de chargement des départements : $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigateToClasses(Map departement) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClasseAbsenceScreen(
          departementId: departement["id"],
          departementNom: departement["nomDept"],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sélectionner un Département"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : departements.isEmpty
              ? const Center(child: Text("Aucun département disponible"))
              : ListView.builder(
                  itemCount: departements.length,
                  itemBuilder: (context, index) {
                    final dep = departements[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        onTap: () => _navigateToClasses(dep),
                        leading: Icon(Icons.apartment, color: primaryColor),
                        title: Text(
                          dep["nomDept"] ?? "Département inconnu",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      ),
                    );
                  },
                ),
    );
  }
}
