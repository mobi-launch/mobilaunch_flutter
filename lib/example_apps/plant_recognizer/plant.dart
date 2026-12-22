/// What the AI says about a photo. It is stored the same way in Firestore.
class PlantInfo {
  const PlantInfo({
    required this.name,
    required this.scientificName,
    required this.family,
    required this.description,
    required this.watering,
    required this.light,
    required this.temperature,
    required this.confidence,
  });

  PlantInfo.fromMap(Map<String, dynamic> data)
    : name = data['name'] as String,
      scientificName = data['scientificName'] as String,
      family = data['family'] as String,
      description = data['description'] as String,
      watering = data['watering'] as String,
      light = data['light'] as String,
      temperature = data['temperature'] as String,
      confidence = (data['confidence'] as num).toInt();

  final String name;
  final String scientificName;
  final String family;
  final String description;
  final String watering;
  final String light;
  final String temperature;

  /// How sure the AI is, from 0 to 100.
  final int confidence;

  Map<String, dynamic> toMap() => {
    'name': name,
    'scientificName': scientificName,
    'family': family,
    'description': description,
    'watering': watering,
    'light': light,
    'temperature': temperature,
    'confidence': confidence,
  };
}

/// A plant in somebody's garden, stored in `users/{uid}/plants/{id}`.
class Plant {
  Plant.fromMap(this.id, Map<String, dynamic> data)
    : info = PlantInfo.fromMap(data),
      imageUrl = data['imageUrl'] as String,
      storagePath = data['storagePath'] as String;

  final String id;
  final PlantInfo info;
  final String imageUrl;

  /// Where the photo is in Firebase Storage.
  final String storagePath;
}
