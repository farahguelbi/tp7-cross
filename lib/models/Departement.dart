import 'package:tp7_front/models/Classe.dart';

class Departement {
  int? id;
  String? nomDept;
  List<Classe>? classes;

  Departement({
    this.id,
    this.nomDept,
    this.classes,
  });

  factory Departement.fromJson(Map<String, dynamic> json) {
    return Departement(
      id: json['id'],
      nomDept: json['nomDept'],
      classes: json['classes'] != null
          ? (json['classes'] as List).map((e) => Classe.fromJson(e)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomDept': nomDept,
      'classes': classes?.map((e) => e.toJson()).toList(),
    };
  }
}
