/// 강아지의 현재 행동 상태
enum DogState {
  idle,
  idle2,
  walk,
  run,
  sit,
  sniff,
  sniffWalk,
  jump,
}

extension DogStateX on DogState {
  bool get isLooping =>
      this == DogState.idle ||
      this == DogState.idle2 ||
      this == DogState.walk ||
      this == DogState.run ||
      this == DogState.sniffWalk;

  bool get isOneShot =>
      this == DogState.jump || this == DogState.sit || this == DogState.sniff;

  bool get isWandering =>
      this == DogState.walk ||
      this == DogState.run ||
      this == DogState.sniffWalk;

  bool get isResting => this == DogState.idle || this == DogState.idle2;
}
