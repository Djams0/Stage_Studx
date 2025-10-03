import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final String baseUrl = 'http://localhost:3000'; // Adresse de l'API

  // Méthode pour s'inscrire (rôle fixé à "client" par défaut)
  Future<http.Response> register(String email, String password) async {
    return await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'role': 'client', // Rôle fixé par défaut
      }),
    );
  }

  // Méthode pour se connecter
  Future<http.Response> login(String email, String password) async {
    return await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
  }

  // Méthode pour traiter la connexion et stocker le token et l'ID de l'utilisateur
  Future<void> handleLoginResponse(http.Response response) async {
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data.containsKey('token')) {
        // Stocker le token dans SharedPreferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);

        // Décoder le token pour récupérer l'user_id
        Map<String, dynamic> decodedToken = JwtDecoder.decode(data['token']);
        String userId = decodedToken['user_id'].toString();

        // Stocker l'ID de l'utilisateur
        await prefs.setString('user_id', userId);

        if (kDebugMode) {
          print("User ID: $userId");
        } // Afficher ou utiliser l'ID

        // Vous pouvez maintenant rediriger l'utilisateur vers l'écran d'accueil, par exemple
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(builder: (context) => HomeScreen()),
        // );
      } else {
        if (kDebugMode) {
          print("Token manquant dans la réponse.");
        }
      }
    } else {
      if (kDebugMode) {
        print("Erreur de connexion : ${response.body}");
      }
    }
  }

  // Méthode pour récupérer les profils
  Future<http.Response> getProfiles(String token) async {
    return await http.get(
      Uri.parse('$baseUrl/profiles'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  // Méthode pour récupérer les médias par catégorie
  Future<http.Response> getMediaByCategory(String token, String category) async {
    final response = await http.get(
      Uri.parse('$baseUrl/media/$category'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response;
  }

  // Méthode pour rechercher un média
  Future<http.Response> searchMedia(String token, String title) async {
    final response = await http.get(
      Uri.parse('$baseUrl/search?title=$title'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response;
  }

  // Méthode pour ajouter un média aux favoris
  Future<http.Response> addToFavorites(String token, int profileId, int mediaId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/favorites'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'profile_id': profileId,
        'media_id': mediaId,
      }),
    );
    return response;
  }

  // Méthode pour récupérer les favoris
  Future<http.Response> getFavorites(String token, int profileId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/favorites/$profileId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response;
  }

  // Méthode pour ajouter à la watchlist
  Future<http.Response> addToWatchlist(String token, int profileId, int mediaId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/watchlist'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'profile_id': profileId,
        'media_id': mediaId,
      }),
    );
    return response;
  }

  // Méthode pour récupérer la watchlist
  Future<http.Response> getWatchlist(String token, int profileId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/watchlist/$profileId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response;
  }

  // Méthode pour obtenir les détails d'un média
  Future<http.Response> getMediaDetails(String token, int mediaId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/media/details/$mediaId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response;
  }
}

