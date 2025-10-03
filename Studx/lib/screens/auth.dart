import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studx/screens/profile_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class Auth extends StatefulWidget {
  const Auth({super.key});

  @override
  AuthState createState() => AuthState();
}

class AuthState extends State<Auth> {
  bool isLogin = true;
  bool isLoading = false;
  bool obscurePassword = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiService apiService = ApiService();
  String errorMessage = '';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> authenticate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    try {
      var response = isLogin
          ? await apiService.login(email, password)
          : await apiService.register(email, password);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (isLogin) {
          if (data.containsKey('token')) {
            String token = data['token'];
            SharedPreferences prefs = await SharedPreferences.getInstance();
            await prefs.setString('token', token);

            Map<String, dynamic> decodedToken = jsonDecode(
                utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))));
            String userId = decodedToken['user_id'].toString();
            await prefs.setString('user_id', userId);

            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            }
          } else {
            setState(() => errorMessage = "Réponse invalide du serveur.");
          }
        } else {
          setState(() {
            isLogin = true;
            errorMessage = "Inscription réussie ! Connectez-vous.";
          });
        }
      } else {
        setState(() => errorMessage = "Erreur : ${response.body}");
      }
    } catch (e) {
      setState(() => errorMessage = "Une erreur s'est produite.");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _redirectToRegistration() async {
    const url = 'https://studx.fr/registration-2/';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));

  } else {
      throw 'Impossible d\'ouvrir l\'URL $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.grey),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(children: [
          Image.asset(
            'assets/logo1.webp',
            height: 50,
          ),
        ]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: emailController,
                decoration: _inputDecoration("Email"),
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.white),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "L'email est requis";
                  }
                  if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}")
                      .hasMatch(value)) {
                    return "Veuillez entrer un email valide";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: passwordController,
                decoration: _inputDecoration("Mot de passe").copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white70,
                    ),
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                obscureText: obscurePassword,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Le mot de passe est requis";
                  }
                  if (value.length < 6) {
                    return "Le mot de passe doit contenir au moins 6 caractères";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              if (errorMessage.isNotEmpty)
                Text(
                  errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : authenticate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[100], // Couleur du fond du bouton
                    foregroundColor: Colors.black, // Couleur du texte du bouton
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2), // Ajout d'un léger arrondi pour un meilleur design
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(isLogin ? "Se connecter" : "S'inscrire"),
                ),
              ),
              TextButton(
                onPressed: _redirectToRegistration,
                child: const Padding(
                  padding: EdgeInsets.all(10.0),
                  child: Text("Pas encore de compte ? Inscrivez-vous"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: Colors.white, // Couleur du label en blanc
        fontFamily: 'Montserrat',
        letterSpacing: 0.0,
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.deepPurple.shade200, width: 2),
        borderRadius: BorderRadius.circular(2),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.deepPurple.shade200, width: 2),
        borderRadius: BorderRadius.circular(2),
      ),
      filled: true,
      fillColor: Colors.grey[900], // Couleur du champ de texte en gris foncé
      contentPadding: const EdgeInsets.all(24),
      hintStyle: const TextStyle(color: Colors.white70), // Couleur du hint text en blanc légèrement atténué
    );
  }
}
