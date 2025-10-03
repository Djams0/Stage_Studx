import 'dart:async';
import 'package:flutter/material.dart';
import 'home_screen.dart';

class ProfileLoadingScreen extends StatefulWidget {
  final String profileImage;

  const ProfileLoadingScreen({super.key, required this.profileImage});

  @override
  ProfileLoadingScreenState createState() => ProfileLoadingScreenState();
}

class ProfileLoadingScreenState extends State<ProfileLoadingScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return; // Ensure the widget is still in the tree

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Fond noir
      body: Center(
        child: CircleAvatar(
          radius: 60,
          backgroundImage: widget.profileImage.isNotEmpty
              ? NetworkImage(widget.profileImage) // Image du profil
              : const AssetImage('assets/images/profiles/profil_default.jpg') as ImageProvider,
        ),
      ),
    );
  }
}
