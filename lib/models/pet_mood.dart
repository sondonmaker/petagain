import 'package:flutter/material.dart';

import 'messenger_corgi.dart';

/// 전달 코기 [MessengerCorgi]의 현재 상태 (전달·연결 스탯 기반)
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
        return '✉️';
      case PetMood.lonely:
        return '🥺';
    }
  }

  String get label {
    switch (this) {
      case PetMood.happy:
        return '전달 중이에요';
      case PetMood.content:
        return '대기 중이에요';
      case PetMood.hungry:
        return '전달할 마음이 쌓였어요';
      case PetMood.lonely:
        return '곁에 있어 주세요';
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
