import 'package:tp7_front/models/departement.dart';

class Classe {
  int? id;
  String? nomClass;
  int? nbrEtud;
  Departement? departement;

  Classe({
    this.id,
    this.nomClass,
    this.nbrEtud,
    this.departement,
  });

  factory Classe.fromJson(Map<String, dynamic> json) {
    return Classe(
      id: json['id'],
      nomClass: json['nomClass'],
      nbrEtud: json['nbr_etud'],
      departement: json['departement'] != null
          ? Departement.fromJson(json['departement'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomClass': nomClass,
      'nbr_etud': nbrEtud,
      'departement': departement?.toJson(),
    };
  }
}
