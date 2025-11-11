import 'package:flutter/material.dart';
import 'package:tp7_front/screens/dashboard.dart';
import 'package:tp7_front/screens/register.dart';
import '../services/auth_service.dart';
import '../models/user.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Définition d'une couleur d'accentuation pour l'UI
  final Color primaryColor = Color.fromARGB(255, 58, 183, 106);

  handleLogin() async {
    if (_formKey.currentState!.validate()) {
      // Afficher un indicateur de chargement pourrait être une bonne amélioration ici.

      User? user = await AuthService.login(
        _emailController.text,
        _passwordController.text,
      );

      if (user != null) {
        await AuthService.saveUser(user); // Sauvegarde token + info
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Dashboard(user: user)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email ou mot de passe incorrect !'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Obtenir la taille de l'écran pour un design responsive
    final size = MediaQuery.of(context).size;

    return Scaffold(
      // Utilisation d'un appBar pour le style, même s'il est vide
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
              horizontal: size.width * 0.08), // Marge relative
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment
                  .stretch, // Étire les éléments comme le bouton
              children: [
                // --- Titre et Icône (Visuel) ---
                Icon(
                  Icons.lock_open_rounded,
                  size: 80,
                  color: primaryColor,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Bienvenue !",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  "Connectez-vous à votre compte pour continuer.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 40),

                // --- Champ Email ---
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: "Email",
                    hintText: "Entrez votre email",
                    prefixIcon: Icon(Icons.email_outlined, color: primaryColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: primaryColor, width: 2.0),
                    ),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Email obligatoire" : null,
                ),
                const SizedBox(height: 20),

                // --- Champ Mot de Passe ---
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Mot de passe",
                    hintText: "Entrez votre mot de passe",
                    prefixIcon: Icon(Icons.lock_outline, color: primaryColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: primaryColor, width: 2.0),
                    ),
                    // Vous pouvez ajouter un suffixIcon pour toggle la visibilité du mot de passe ici
                  ),
                  validator: (val) => val == null || val.isEmpty
                      ? "Mot de passe obligatoire"
                      : null,
                ),
                const SizedBox(height: 40),

                // --- Bouton de Connexion ---
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                    ),
                    child: const Text(
                      "Se connecter",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // --- Lien d'Inscription ---
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Register()),
                    );
                  },
                  child: Text(
                    "Pas encore de compte ? Créer un compte",
                    style: TextStyle(color: primaryColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
