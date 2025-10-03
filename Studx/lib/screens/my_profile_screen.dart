import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart'; // Importer pour ouvrir des URL externes
import 'auth_screen.dart';
import 'media_detail_page.dart';
import 'modifie_profile_screen.dart'; // Importer la page de modification de profil
import 'profile_loading_screen.dart';

class MyProfileScreen extends StatefulWidget {
  final String token;
  final String userId;
  final int? profileId;

  const MyProfileScreen({
    super.key,
    required this.token,
    required this.userId,
    required this.profileId,
  });

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  bool isLoading = true;
  String profileName = "Chargement...";
  String? profileImage;
  List<dynamic> favorites = [];

  void _showBottomMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Wrap(
          children: [
            _buildMenuItem(Icons.edit, "Modifier mon profil", () {
              Navigator.pop(context); // Ferme le menu
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ModifieProfileScreen(
                        token: widget.token,
                        userId: widget.userId,
                        profileId: widget.profileId,
                      ),
                ),
              );
            }),
            _buildMenuItem(Icons.person, "Informations personnelles", () {
              Navigator.pop(context);
              _launchURL('https://studx.fr/my-account/');
            }),
            _buildMenuItem(Icons.info, "À propos de StudX", () {
              Navigator.pop(context);
              _launchURL('https://studx.fr/privacy-policy/');
            }),
            _buildMenuItem(Icons.logout, "Se déconnecter", () {
              Navigator.pop(context);
              _showLogoutConfirmationDialog();
            }),
          ],
        );
      },
    );
  }

  Widget _buildMenuItem(IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(text, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }


  @override
  void initState() {
    super.initState();
    _fetchProfileInfo();
    _fetchFavorites();
  }

  Future<void> _fetchProfileInfo() async {
    if (widget.profileId == null) {
      setState(() {
        isLoading = false;
        profileName = "Aucun profil sélectionné";
      });
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/profiles'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );

      if (response.statusCode == 200) {
        List<dynamic> profiles = jsonDecode(response.body);
        var profile = profiles.firstWhere(
              (p) => p['profile_id'] == widget.profileId,
          orElse: () => null,
        );

        if (profile != null) {
          setState(() {
            profileName = profile['profile_name'];
            profileImage = profile['profile_image'];
            isLoading = false;
          });
        } else {
          _showError("Profil introuvable");
        }
      } else {
        _showError("Erreur de chargement des profils.");
      }
    } catch (e) {
      _showError("Erreur de connexion : $e");
    }
  }

  Future<void> _fetchFavorites() async {
    if (widget.profileId == null) return;

    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/favorites/${widget.profileId}'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );

      if (response.statusCode == 200) {
        setState(() {
          favorites = json.decode(response.body);
        });
      } else {
        _showError("Erreur de récupération des favoris.");
      }
    } catch (e) {
      _showError("Erreur réseau : $e");
    }
  }

  Future<void> _deleteFavorite(int mediaId) async {
    if (widget.profileId == null) return;

    final messenger = ScaffoldMessenger.of(context); // Store locally

    try {
      final response = await http.delete(
        Uri.parse('http://localhost:3000/favorites/${widget.profileId}/$mediaId'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );

      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            favorites.removeWhere((item) => item['media_id'] == mediaId);
          });
        }

        messenger.showSnackBar(
          const SnackBar(content: Text('Favori supprimé avec succès')),
        );
      } else {
        _showError("Erreur lors de la suppression du favori.");
      }
    } catch (e) {
      _showError("Erreur réseau : $e");
    }
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return; // Vérifie que le widget est toujours dans l'arbre des widgets

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  void _showLogoutConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Déconnexion"),
          content: const Text(
            "Êtes-vous sûr de vouloir vous déconnecter ?",
            style: TextStyle(color: Colors.black),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Ferme la boîte de dialogue
              },
              child: const Text("Annuler"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Ferme la boîte de dialogue
                _logout(); // Exécute la déconnexion
              },
              child: const Text("Oui"),
            ),
          ],
        );
      },
    );
  }

  void _navigateToMediaDetailPage(int mediaId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MediaDetailPage(
              userId: widget.userId,
              profileId: widget.profileId!,
              token: widget.token,
              mediaId: mediaId,
            ),
      ),
    );
  }

  void _showError(String message) {
    setState(() {
      isLoading = false;
      profileName = message;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(message, style: const TextStyle(color: Colors.red))),
    );
  }

  // Fonction pour ouvrir une URL
  Future<void> _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
  } else {
      throw 'Impossible d\'ouvrir l\'URL : $url';
    }
  }

  void _showProfileSelectionDialog() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      _showError("Token introuvable. Veuillez vous reconnecter.");
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/profiles'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        List<dynamic> profiles = jsonDecode(response.body);

        if (profiles.isEmpty) {
          _showError("Aucun profil disponible.");
          return;
        }

        showDialog(
          context: context,
          builder: (BuildContext dialogContext) { // Utilisation d'un context propre au dialogue
            return AlertDialog(
              title: const Text("Changer de profil"),
              content: SingleChildScrollView(
                child: Column(
                  children: profiles.map((profile) {
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: profile['profile_image'] != null &&
                            profile['profile_image'].isNotEmpty
                            ? AssetImage(profile['profile_image'])
                            : const AssetImage('assets/images/profiles/profil_default.webp') as ImageProvider,
                      ),
                      title: Text(profile['profile_name']),
                      onTap: () async {
                        final navigator = Navigator.of(dialogContext); // Stocker `NavigatorState`

                        await prefs.setInt('selected_profile_id', profile['profile_id']);

                        if (navigator.mounted) {
                          navigator.pop(); // Ferme la boîte de dialogue
                          navigator.pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => ProfileLoadingScreen(profileImage: profile['profile_image'] ?? ''),
                            ),
                          );
                        }
                      },
                    );
                  }).toList(),
                ),
              ),
            );
          },
        );

      } else {
        _showError("Erreur lors de la récupération des profils.");
      }
    } catch (e) {
      _showError("Erreur réseau : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueGrey.shade900,
        actions: [
          TextButton(
            onPressed: () {
              _showProfileSelectionDialog();
            },
            child: const Text(
              "Changer de profil",
              style: TextStyle(color: Colors.white),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              _showBottomMenu(context);
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blueGrey.shade900, Colors.black],
          ),
        ),
        child: Center( // Centre le contenu
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              // Centre verticalement
              crossAxisAlignment: CrossAxisAlignment.center,
              // Centre horizontalement
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: profileImage != null &&
                        profileImage!.isNotEmpty
                        ? AssetImage(profileImage!)
                        : const AssetImage(
                        'assets/images/profiles/profil_default.jpg') as ImageProvider,
                  ),
                ),
                const SizedBox(height: 20),
                isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Center( // Assure le centrage du texte
                  child: Text(
                    profileName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 30),
                favorites.isEmpty
                    ? const Center( // Centre le texte des favoris
                  child: Text(
                    'Aucun favori trouvé',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  // Centre horizontalement
                  children: [
                    const Center(
                      child: Text(
                        'Mes favoris',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.6,
                      ),
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        var mediaItem = favorites[index];
                        return GestureDetector(
                          onTap: () {
                            _navigateToMediaDetailPage(mediaItem['media_id']);
                          },
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  mediaItem['primary_image_url'] ?? '',
                                  height: 300,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 5,
                                right: 5,
                                child: IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () {
                                    _deleteFavorite(mediaItem['media_id']);
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}