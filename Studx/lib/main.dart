import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/auth_screen.dart'; // Page intermédiaire d'authentification
// Page réelle d'authentification
import 'screens/profile_screen.dart'; // Page du profil utilisateur

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // Ajout de cette ligne
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]); // Mode portrait par défaut
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudX App',
      theme: ThemeData(
        fontFamily: 'Montserrat', // Définir Montserrat comme police par défaut
        primaryColor: Colors.purple[400],
        scaffoldBackgroundColor: Colors.black,
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontFamily: 'Montserrat',
            color: Colors.white,
            fontSize: 24,
          ), // Titre principal
          bodyMedium: TextStyle(
            fontFamily: 'Montserrat',
            color: Colors.white,
          ), // Texte standard
        ),
      ),
      home: const InitialScreen(), // Vérifie si l'utilisateur est connecté ou non
    );
  }
}

class InitialScreen extends StatelessWidget {
  const InitialScreen({super.key});

  Future<bool> checkLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('token'); // Vérifie si un token est enregistré
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: checkLoggedIn(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Colors.purple),
            ),
          );
        } else if (snapshot.hasData && snapshot.data == true) {
          return const ProfileScreen(); // Redirection vers la page de profil si connecté
        } else {
          return const AuthScreen(); // Redirection vers la page d'authentification sinon
        }
      },
    );
  }
}
