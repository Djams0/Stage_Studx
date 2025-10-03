class Profile {
  final int profileId;
  final String profileName;
  final bool kids;
  final bool connected;
  final String? profileImage;

  Profile({
    required this.profileId,
    required this.profileName,
    required this.kids,
    required this.connected,
    this.profileImage,
  });

  // Méthode pour créer un objet Profile à partir d'un JSON
  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      profileId: json['profile_id'],
      profileName: json['profile_name'],
      kids: json['kids'] == 1,
      connected: json['connected'] == 1,
      profileImage: json['profile_image'],
    );
  }
}
