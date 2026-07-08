import 'package:flutter/material.dart';

/// 펫의 현재 기분 (스탯 기반)
enum PetMood {
  happy,
  content,
  hungry,
  lonely,
}

extension PetMoodX on PetMood {
  String get emoji {
    switch (this) {
      case PetMood.happy:
        return '😊';
      case PetMood.content:
        return '🙂';
      case PetMood.hungry:
        return '😋';
      case PetMood.lonely:
        return '🥺';
    }
  }

  String get label {
    switch (this) {
      case PetMood.happy:
        return '행복해요';
      case PetMood.content:
        return '편안해요';
      case PetMood.hungry:
        return '배고파요';
      case PetMood.lonely:
        return '심심해요';
    }
  }

  Color get color {
    switch (this) {
      case PetMood.happy:
        return const Color(0xFFFFB74D);
      case PetMood.content:
        return const Color(0xFF81C784);
      case PetMood.hungry:
        return const Color(0xFFFF8A65);
      case PetMood.lonely:
        return const Color(0xFF90CAF9);
    }
  }
}
