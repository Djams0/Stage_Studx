import 'package:flutter/material.dart';
import 'auth.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  AuthScreenState createState() => AuthScreenState();
}

class AuthScreenState extends State<AuthScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF161334),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset(
              "assets/icone_auth/auth_screen_1_img.png",
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 5), // Espacement entre l'image et le bouton
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Auth()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF4DAFF),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              child: const Text(
                "Je m'inscris >",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 5), // Espacement entre le bouton et la deuxième image
            Image.asset(
              "assets/icone_auth/auth_screen_2_img.png",
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ],
        ),
      ),
      // Logo fixe en haut de l'écran
      floatingActionButtonLocation: FloatingActionButtonLocation.startTop,
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Image.asset(
          "assets/logo1.webp",
          height: 50,
        ),
      ),
    );
  }
}
