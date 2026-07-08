import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pet_data.dart';

class PetStorage {
  static const _keyPetData = 'pet_data';

  Future<PetData?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyPetData);
    if (raw == null) return null;
    return PetData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(PetData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPetData, jsonEncode(data.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPetData);
  }
}
