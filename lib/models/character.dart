class Character {
  final int id;
  final String name;
  final String status;
  final String species;
  final String type;
  final String gender;
  final String image;
  final String originName;
  final String locationName;
  final int episodeCount;

  const Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.image,
    required this.originName,
    required this.locationName,
    required this.episodeCount,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    final origin = (json['origin'] as Map?)?.cast<String, dynamic>() ?? {};
    final location = (json['location'] as Map?)?.cast<String, dynamic>() ?? {};
    final episodes = json['episode'];

    int epCount = 0;
    if (episodes is List) epCount = episodes.length;

    return Character(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '') as String,
      status: (json['status'] ?? 'unknown') as String,
      species: (json['species'] ?? '') as String,
      type: (json['type'] ?? '') as String,
      gender: (json['gender'] ?? '') as String,
      image: (json['image'] ?? '') as String,
      originName: (origin['name'] ?? '') as String,
      locationName: (location['name'] ?? '') as String,
      episodeCount: epCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'status': status,
        'species': species,
        'type': type,
        'gender': gender,
        'image': image,
        'origin': {'name': originName},
        'location': {'name': locationName},
        'episodeCount': episodeCount,
      };
}
