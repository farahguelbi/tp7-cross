import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tp7_front/models/absence.dart';

class AbsenceService {
  final baseUrl = "http://10.0.2.2:8088/api/absences";

  Future<List<Absence>> getAll() async {
    final res = await http.get(Uri.parse(baseUrl));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List;
      return data
          .map(
            (e) => Absence(
              codMat: e['codMat'],
              nce: e['nce'],
              dateA: e['dateA'],
              nha: e['nha'],
            ),
          )
          .toList();
    } else {
      throw Exception('Erreur de chargement');
    }
  }

  Future<void> insert(Absence abs) async {
    await http.post(
      Uri.parse('$baseUrl/add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(abs.toJson()),
    );
  }

  Future<void> delete(Absence abs) async {
    await http.delete(
      Uri.parse('$baseUrl/delete'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(abs.toJson()),
    );
  }

  // NOUVEAU: Récupérer la liste des absences par NCE
  Future<List<Absence>> getAbsencesByNce(int nce) async {
    final response = await http.get(Uri.parse('$baseUrl/etudiant/$nce'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Absence.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load absences for student $nce');
    }
  }
}
