import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import 'plant.dart';

final plantServiceProvider = Provider((ref) => PlantService());

/// The plants of the signed-in person, with the newest first.
final plantsProvider = StreamProvider<List<Plant>>((ref) {
  final uid = ref.watch(authProvider.select((user) => user.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(plantServiceProvider).watch(uid);
});

/// Thrown when there is no plant in the photo.
class NoPlantFound implements Exception {
  const NoPlantFound();
}

/// Recognizes plants with Gemini, and stores them in Firebase.
class PlantService {
  CollectionReference<Map<String, dynamic>> _plants(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('plants');

  Future<PlantInfo> identify(Uint8List photo) async {
    final model = FirebaseAI.googleAI().generativeModel(
      model: AppConfig.geminiModel,
      // The schema makes sure that the answer always has the same shape.
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: Schema.object(
          properties: {
            'isPlant': Schema.boolean(),
            'name': Schema.string(description: 'The common name'),
            'scientificName': Schema.string(),
            'family': Schema.string(),
            'description': Schema.string(description: 'Two sentences'),
            'watering': Schema.string(description: 'At most five words'),
            'light': Schema.string(description: 'At most five words'),
            'temperature': Schema.string(description: 'A range in °C'),
            'confidence': Schema.integer(description: 'From 0 to 100'),
          },
        ),
      ),
    );
    final response = await model.generateContent([
      Content.multi([
        const TextPart('Which plant is this, and how do I take care of it?'),
        InlineDataPart('image/jpeg', photo),
      ]),
    ]);
    final data = jsonDecode(response.text!) as Map<String, dynamic>;
    if (data['isPlant'] != true) throw const NoPlantFound();
    return PlantInfo.fromMap(data);
  }

  Stream<List<Plant>> watch(String uid) {
    return _plants(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (plants) => [
            for (final doc in plants.docs) Plant.fromMap(doc.id, doc.data()),
          ],
        );
  }

  Future<void> save(String uid, PlantInfo info, Uint8List photo) async {
    final doc = _plants(uid).doc();
    final file = FirebaseStorage.instance.ref('users/$uid/plant_${doc.id}.jpg');
    await file.putData(photo, SettableMetadata(contentType: 'image/jpeg'));
    await doc.set({
      ...info.toMap(),
      'imageUrl': await file.getDownloadURL(),
      'storagePath': file.fullPath,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String uid, Plant plant) async {
    try {
      await FirebaseStorage.instance.ref(plant.storagePath).delete();
    } on FirebaseException catch (error) {
      // The photo is already gone, which is what we want.
      if (error.code != 'object-not-found') rethrow;
    }
    await _plants(uid).doc(plant.id).delete();
  }
}
