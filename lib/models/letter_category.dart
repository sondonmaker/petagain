/// 편지 카테고리 — 감정 표현 유형
enum LetterCategory {
  longing,
  sorry,
  gratitude,
  daily,
}

extension LetterCategoryX on LetterCategory {
  String get label {
    switch (this) {
      case LetterCategory.longing:
        return '그리움';
      case LetterCategory.sorry:
        return '미안함';
      case LetterCategory.gratitude:
        return '고마움';
      case LetterCategory.daily:
        return '일상';
    }
  }

  String get emoji {
    switch (this) {
      case LetterCategory.longing:
        return '🌙';
      case LetterCategory.sorry:
        return '💧';
      case LetterCategory.gratitude:
        return '🌸';
      case LetterCategory.daily:
        return '☀️';
    }
  }

  String get description {
    switch (this) {
      case LetterCategory.longing:
        return '보고 싶은 마음을 전해요';
      case LetterCategory.sorry:
        return '전하지 못한 말을 남겨요';
      case LetterCategory.gratitude:
        return '고마웠던 순간을 떠올려요';
      case LetterCategory.daily:
        return '오늘 있었던 일을 나눠요';
    }
  }

  List<String> get prompts {
    switch (this) {
      case LetterCategory.longing:
        return [
          '보고 싶어. 오늘도 네 생각이 났어.',
          '네 빈자리가 아직도 크게 느껴져.',
          '꿈에서 만나면 꼭 안아줄게.',
        ];
      case LetterCategory.sorry:
        return [
          '더 잘해줄 걸, 미안해.',
          '못다 한 말이 아직 마음에 남아.',
          '그때 더 꼭 안아줄 걸 그랬어.',
        ];
      case LetterCategory.gratitude:
        return [
          '네가 와줘서 정말 고마웠어.',
          '함께한 모든 날이 선물이었어.',
          '너 덕분에 웃을 수 있었어.',
        ];
      case LetterCategory.daily:
        return [
          '오늘 하늘이 예뻤어. 봤을까?',
          '네가 좋아하던 간식을 봤어.',
          '오늘도 잘 지냈어. 걱정 마.',
        ];
    }
  }
}
