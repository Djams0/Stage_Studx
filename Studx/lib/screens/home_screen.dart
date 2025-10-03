import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'search_page.dart';
import 'media_detail_page.dart';
import 'watchlist_screen.dart';
import 'my_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  String token = '';
  List<dynamic> mediaList = [];
  String selectedCategory = 'all';
  int? selectedProfileId;
  String userId = '';
  late TabController _tabController;
  String appBarTitle = "";

  @override
  void initState() {
    super.initState();
    _loadSharedPreferences().then((_) {
      _loadSelectedProfile();
      _fetchMedia();
    });

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        switch (_tabController.index) {
          case 0:
            appBarTitle = "";
            break;
          case 1:
            appBarTitle = "Watchlist";
            break;
          case 2:
            appBarTitle = "Mon Profil";
            break;
        }
      });
    });
  }

  Future<void> _loadSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      token = prefs.getString('token') ?? '';
      userId = prefs.getString('user_id') ?? '';
    });
  }

  Future<void> _loadSelectedProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    selectedProfileId = prefs.getInt('selected_profile_id');
  }

  Future<void> _fetchMedia() async {
    if (token.isEmpty) return;
    try {
      List<String> categories = ['film', 'serie', 'podcast'];
      List<dynamic> allMedia = [];

      if (selectedCategory == 'all') {
        for (String category in categories) {
          final response = await http.get(
            Uri.parse('http://localhost:3000/media/$category'),
            headers: {'Authorization': 'Bearer $token'},
          );

          if (response.statusCode == 200) {
            List<dynamic> categoryMedia = json.decode(response.body);
            allMedia.add({'category': category, 'media': categoryMedia});
          }
        }
        setState(() {
          mediaList = allMedia;
        });
      } else {
        final response = await http.get(
          Uri.parse('http://localhost:3000/media/$selectedCategory'),
          headers: {'Authorization': 'Bearer $token'},
        );

        if (response.statusCode == 200) {
          setState(() {
            mediaList = [{'category': selectedCategory, 'media': json.decode(response.body)}];
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur réseau: $e')),
        );
      }
    }
  }

  dynamic _getMostRecentMedia(List<dynamic> media) {
    if (media.isEmpty) return null;
    media.sort((a, b) {
      DateTime dateA = DateTime.parse(a['release_date']);
      DateTime dateB = DateTime.parse(b['release_date']);
      return dateB.compareTo(dateA);
    });
    return media.first;
  }

  @override
  Widget build(BuildContext context) {
    dynamic mostRecentMedia;
    List<dynamic> allMedia = [];

    if (mediaList.isNotEmpty) {
      for (var categoryData in mediaList) {
        allMedia.addAll(categoryData['media']);
      }
      mostRecentMedia = _getMostRecentMedia(allMedia);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blueGrey[900],
        title: Row(
          children: [
            Image.asset('assets/logo1.webp', height: 40),
            const Spacer(),
            Text(
              appBarTitle,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const Spacer(),
            if (_tabController.index == 0) // Affiche le filtre seulement sur Home
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCategory,
                  dropdownColor: Colors.blueGrey[900],
                  style: TextStyle(color: Colors.purple[50], fontSize: 16),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Catégorie')),
                    DropdownMenuItem(value: 'film', child: Text('Films')),
                    DropdownMenuItem(value: 'serie', child: Text('Séries')),
                    DropdownMenuItem(value: 'podcast', child: Text('Podcasts')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                      _fetchMedia();
                    });
                  },
                ),
              ),
            IconButton(
              icon: const Icon(Icons.search, color: Colors.grey),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SearchPage(
                      token: token,
                      profileId: selectedProfileId,
                      userId: userId,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blueGrey.shade900, Colors.black],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Home tab view
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (mostRecentMedia != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 20.0, left: 25, right: 25),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: Stack(
                                  children: [
                                    // Image principale
                                    Image.network(
                                      mostRecentMedia['primary_image_url'] ?? '',
                                      height: 550,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),

                                    // Boutons Play et My List
                                    Positioned(
                                      bottom: 20,
                                      left: 20,
                                      right: 20,
                                      child: Row(
                                        children: [
                                          // Bouton Play (Rectangulaire)
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => MediaDetailPage(
                                                      userId: userId,
                                                      profileId: selectedProfileId,
                                                      token: token,
                                                      mediaId: mostRecentMedia['media_id'],
                                                    ),
                                                  ),
                                                );
                                              },
                                              icon: const Icon(Icons.play_arrow),
                                              label: const Text("Play"),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.white,
                                                foregroundColor: Colors.black,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(2),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          // Bouton My List (Rectangulaire)
                                          Expanded(
                                            child: OutlinedButton.icon(
                                              onPressed: () async {
                                                if (selectedProfileId == null) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Sélectionnez un profil avant d\'ajouter à la watchlist')),
                                                  );
                                                  return;
                                                }

                                                final response = await http.post(
                                                  Uri.parse('http://localhost:3000/watchlist'),
                                                  headers: {
                                                    'Content-Type': 'application/json',
                                                    'Authorization': 'Bearer $token',
                                                  },
                                                  body: jsonEncode({
                                                    'profile_id': selectedProfileId,
                                                    'media_id': mostRecentMedia['media_id'],
                                                  }),
                                                );

                                                if (response.statusCode == 200) {
                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Média ajouté à la watchlist')),
                                                  );
                                                } else {
                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(content: Text('Erreur: ${response.body}')),
                                                  );
                                                }
                                              },
                                              icon: const Icon(Icons.add, color: Colors.white),
                                              label: const Text(
                                                "My List",
                                                style: TextStyle(color: Colors.white),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                side: const BorderSide(color: Colors.white),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(2),
                                                ),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (mediaList.isNotEmpty)
                            ...mediaList.map((categoryData) {
                              final String category = categoryData['category'];
                              final List<dynamic> categoryMedia = categoryData['media'];
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.purple[50],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  GridView.builder(
                                    padding: EdgeInsets.zero,
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 10,
                                      mainAxisSpacing: 10,
                                      childAspectRatio: 0.6,
                                    ),
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: categoryMedia.length,
                                    itemBuilder: (context, index) {
                                      var mediaItem = categoryMedia[index];
                                      return GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => MediaDetailPage(
                                                userId: userId,
                                                profileId: selectedProfileId,
                                                token: token,
                                                mediaId: mediaItem['media_id'],
                                              ),
                                            ),
                                          );
                                        },
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.network(
                                            mediaItem['primary_image_url'] ?? '',
                                            height: 200,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                  WatchlistScreen(token: token, userId: userId, profileId: selectedProfileId),
                  MyProfileScreen(token: token, userId: userId, profileId: selectedProfileId),
                ],
              ),
            ),
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.home_rounded), text: 'Acceuil'),
                Tab(icon: Icon(Icons.list_rounded), text: 'Watchlist'),
                Tab(icon: Icon(Icons.person_2_sharp), text: 'Moi'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}