import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile.dart';
import '../screens/home_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Profile> profiles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token != null) {
      try {
        var response = await http.get(
          Uri.parse('http://localhost:3000/profiles'),
          headers: {'Authorization': 'Bearer $token'},
        );

        if (response.statusCode == 200) {
          List<dynamic> data = jsonDecode(response.body);
          setState(() {
            profiles = data.map((profile) => Profile.fromJson(profile)).toList();
            isLoading = false;
          });
        } else {
          _showErrorSnackbar('Erreur lors de la récupération des profils');
        }
      } catch (e) {
        _showErrorSnackbar('Une erreur s\'est produite.');
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    } else {
      _showErrorSnackbar("Aucun token trouvé. Veuillez vous reconnecter.");
    }
  }

  void _showErrorSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  Future<void> _selectProfile(Profile profile) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      _showErrorSnackbar("Aucun token trouvé. Veuillez vous reconnecter.");
      return;
    }

    try {
      var response = await http.post(
        Uri.parse('http://localhost:3000/select-profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'profile_id': profile.profileId}),
      );

      if (response.statusCode == 200) {
        await prefs.setInt('selected_profile_id', profile.profileId);

        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
                (route) => false,
          );
        }
      } else {
        _showErrorSnackbar('Erreur lors de la connexion au profil.');
      }
    } catch (e) {
      _showErrorSnackbar('Une erreur s\'est produite.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Center(
          child: Text(
            "Choisir un profil",
            style: TextStyle(color: Colors.white, fontSize: 24),
          ),
        ),
      ),
      body: Center(
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : profiles.isEmpty
            ? const Text(
          "Aucun profil disponible.",
          style: TextStyle(color: Colors.white, fontSize: 18),
        )
            : Wrap(
          alignment: WrapAlignment.center,
          spacing: 30,
          runSpacing: 30,
          children: profiles.map((profile) {
            bool isKidProfile = profile.kids;

            return GestureDetector(
              onTap: () => _selectProfile(profile),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isKidProfile ? Colors.blueAccent : Colors.white,
                      image: profile.profileImage != null && profile.profileImage!.isNotEmpty
                          ? DecorationImage(
                        image: AssetImage(profile.profileImage!),
                        fit: BoxFit.cover,
                      )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    profile.profileName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.connected ? "Connecté" : "Déconnecté",
                    style: TextStyle(
                      color: profile.connected ? Colors.white30 : Colors.white12,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
