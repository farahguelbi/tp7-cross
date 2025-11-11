class User {
  int? id;
  String email;
  String? password;
  String? token;
  User({this.id, required this.email, this.password, this.token});
  // Pour créer un User depuis la réponse du serveur
  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map["id"],
        email: map["email"],
        // password n’est pas renvoyé par le backend pour la sécurité
        token: map["token"],
      );
  // Pour envoyer l’utilisateur au backend (login/register)
  Map<String, dynamic> toMap() => {
        if (id != null) "id": id,
        "email": email,
        if (password != null) "password": password,
      };
}
