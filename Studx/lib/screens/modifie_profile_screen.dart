import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'home_screen.dart';


class ModifieProfileScreen extends StatefulWidget {
  final int? profileId;
  final String token;
  final String userId;

  const ModifieProfileScreen({
    super.key,
    required this.profileId,
    required this.token,
    required this.userId,
  });

  @override
  ModifieProfileScreenState createState() => ModifieProfileScreenState();
}

class ModifieProfileScreenState extends State<ModifieProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  String profileImage = 'assets/images/profiles/profil_default.jpg';
  bool isLoading = false;
  String initialProfileName = "";

  List<String> profileImages = [
    'assets/images/profiles/profil_default.jpg',
    'assets/images/profiles/profil_default_kids.jpg',
    'assets/images/profiles/profil1.jpg',
    'assets/images/profiles/profil2.jpg',
    'assets/images/profiles/profil3.jpg',
    'assets/images/profiles/profil4.jpg',
    'assets/images/profiles/profil5.jpg',
    'assets/images/profiles/profil6.jpg',
    'assets/images/profiles/profil7.jpg',
    'assets/images/profiles/profil8.jpg',
    'assets/images/profiles/profil9.jpg',
    'assets/images/profiles/profil10.jpg',
    'assets/images/profiles/profil11.jpg',
    'assets/images/profiles/profil12.jpg',
    'assets/images/profiles/profil13.jpg',
    'assets/images/profiles/profil14.jpg',
    'assets/images/profiles/profil15.jpg',
    'assets/images/profiles/profil16.jpg',
    'assets/images/profiles/profil17.jpg',
    'assets/images/profiles/profil18.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  /// **Charge les données du profil depuis l'API**
  Future<void> _loadProfileData() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/profiles/${widget.profileId}'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          initialProfileName = data['profile_name'] ?? "";
          _nameController.text = initialProfileName;
          profileImage = data['profile_image'] ?? 'assets/images/profiles/profil_default.jpg';
        });
      } else {
        _showSnackbar("Erreur lors du chargement du profil.");
      }
    } catch (e) {
      _showSnackbar("Une erreur s'est produite.");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  /// **Met à jour les informations du profil**
  Future<void> _saveProfile() async {
    setState(() => isLoading = true);

    try {
      Map<String, dynamic> updatedData = {};
      if (_nameController.text != initialProfileName) {
        updatedData['profile_name'] = _nameController.text.isNotEmpty ? _nameController.text : initialProfileName;
      }
      if (profileImage.isNotEmpty) {
        updatedData['profile_image'] = profileImage;
      }

      if (updatedData.isEmpty) {
        _showSnackbar("Aucune modification détectée.");
        setState(() => isLoading = false);
        return;
      }

      final response = await http.put(
        Uri.parse('http://localhost:3000/profiles/${widget.profileId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode(updatedData),
      );

      if (response.statusCode == 200) {
        _showSnackbar("Profil mis à jour avec succès !");
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (Route<dynamic> route) => false, // Supprime toutes les routes précédentes
            );
          }
        });
    } else {
        _showSnackbar("Erreur lors de la mise à jour du profil.");
      }
    } catch (e) {
      _showSnackbar("Une erreur s'est produite.");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  /// **Affiche un message avec SnackBar**
  void _showSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  void _selectProfileImage(String newImage) {
    setState(() {
      profileImage = newImage;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Modifier mon profil",
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context, false); // Retourne "false" pour éviter le rafraîchissement
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage(profileImage),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Nom",
                labelStyle: TextStyle(color: Colors.white),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text("Choisissez une image de profil", style: TextStyle(color: Colors.white)),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: profileImages.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _selectProfileImage(profileImages[index]),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundImage: AssetImage(profileImages[index]),
                    ),
                  );
                },
              ),
            ),

            isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text("Enregistrer", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
