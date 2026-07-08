import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../dev/sample_pet_data.dart';
import '../models/comfort_reply.dart';
import '../models/check_in.dart';
import '../models/corgi_animation_config.dart';
import '../models/dog_state.dart';
import '../models/healing_milestone.dart';
import '../models/letter.dart';
import '../models/letter_category.dart';
import '../models/memory.dart';
import '../models/pet_data.dart';
import '../models/pet_mood.dart';
import 'pet_storage.dart';

/// 다마고치 펫 상태 관리 (상태 머신 + 저장 + 기분 시스템)
class PetController extends ChangeNotifier {
  PetController({
    PetData? initialData,
    PetStorage? storage,
    Random? random,
  })  : _data = initialData ?? PetData.initial(),
        _storage = storage ?? PetStorage(),
        _random = random ?? Random();

  final PetStorage _storage;
  final Random _random;

  PetData _data;
  bool facingRight = true;

  String? speechMessage;
  int reactionToken = 0;
  String? lastActionMessage;
  String? lastComfortReply;
  HealingMilestone? newlyUnlockedMilestone;
  bool showMemorialDayDialog = false;

  Timer? _idleTimer;
  Timer? _idleVariantTimer;
  Timer? _hungerTimer;
  Timer? _affectionTimer;
  Timer? _speechTimer;
  Timer? _wanderTimer;
  Timer? _saveDebounce;
  bool _disposed = false;

  static const Duration idleThreshold = Duration(seconds: 4);
  static const Duration idleVariantInterval = Duration(seconds: 5);
  static const double randomActionChance = 0.55;

  String get petName => _data.petName;
  DateTime get adoptedAt => _data.adoptedAt;
  int get hungerScore => _data.hungerScore;
  int get affectionScore => _data.affectionScore;
  List<Letter> get letters => List.unmodifiable(_data.letters);
  List<Memory> get memories => List.unmodifiable(_data.memories);
  List<CheckIn> get checkIns => List.unmodifiable(_data.checkIns);
  List<String> get completedMilestones => List.unmodifiable(_data.completedMilestones);
  DateTime? get birthDate => _data.birthDate;
  DateTime? get passedDate => _data.passedDate;
  String? get memorialStory => _data.memorialStory;
  String? get photoPath => _data.photoPath;
  String? get favoriteSnack => _data.favoriteSnack;
  String? get favoriteWalkSpot => _data.favoriteWalkSpot;
  int get daysSincePassing => _data.daysSincePassing;
  int get daysLivedTogether => _data.daysTogether;
  bool get isMemorialDay => _data.isMemorialDay;
  bool get isBirthday => _data.isBirthday;
  bool get hasCheckedInToday {
    final today = DateTime.now();
    return _data.checkIns.any((c) =>
        c.createdAt.year == today.year &&
        c.createdAt.month == today.month &&
        c.createdAt.day == today.day);
  }
  bool get isOnboarded => _data.isOnboarded;
  bool get canFeed => _data.hungerScore < 95;
  bool get canPlay => _data.affectionScore >= 40;
  CorgiVariant get corgiVariant => _data.corgiVariant;
  DogState get currentDogState => _currentDogState;

  DogState _currentDogState = DogState.idle;

  int get daysTogether => daysSincePassing;

  PetMood get mood {
    if (_data.hungerScore < 30) return PetMood.hungry;
    if (_data.affectionScore < 30) return PetMood.lonely;
    if (_data.hungerScore > 70 && _data.affectionScore > 70) {
      return PetMood.happy;
    }
    return PetMood.content;
  }

  Future<PetData?> load() => _storage.load();

  Future<void> initializeFromStorage() async {
    final saved = await _storage.load();
    if (saved != null) {
      _data = saved;
      _applyOfflineDecay();
      notifyListeners();
    }
  }

  /// 개발용 샘플 데이터 주입 (온보딩 생략)
  Future<void> seedSampleData() async {
    _data = SamplePetData.create();
    await _persist();
    notifyListeners();
  }

  void _applyOfflineDecay() {
    final lastActive = _data.lastActiveAt;
    if (lastActive == null) return;

    final hoursAway = DateTime.now().difference(lastActive).inHours;
    if (hoursAway <= 0) return;

    final hungerDrop = (hoursAway ~/ 2).clamp(0, 30);
    final affectionDrop = (hoursAway ~/ 3).clamp(0, 20);
    _data = _data.copyWith(
      hungerScore: (_data.hungerScore - hungerDrop).clamp(0, 100),
      affectionScore: (_data.affectionScore - affectionDrop).clamp(0, 100),
    );
  }

  Future<void> completeMemorialOnboarding({
    required String petName,
    required DateTime birthDate,
    required DateTime passedDate,
    String? memorialStory,
    String? photoPath,
    String? favoriteSnack,
    String? favoriteWalkSpot,
    CorgiVariant variant = CorgiVariant.withTail,
  }) async {
    final name = petName.trim().isEmpty ? '우리 아이' : petName.trim();
    _data = _data.copyWith(
      petName: name,
      birthDate: birthDate,
      passedDate: passedDate,
      memorialStory: memorialStory,
      photoPath: photoPath,
      favoriteSnack: favoriteSnack,
      favoriteWalkSpot: favoriteWalkSpot,
      adoptedAt: DateTime.now(),
      isOnboarded: true,
      corgiVariant: variant,
    );
    _say('안녕, $name. 오늘도 네 곁에 있을게 🌈');
    _updateHealingMilestones();
    await _persist();
    notifyListeners();
  }

  @Deprecated('Use completeMemorialOnboarding')
  Future<void> completeOnboarding(String name, {CorgiVariant variant = CorgiVariant.withTail}) =>
      completeMemorialOnboarding(
        petName: name,
        birthDate: DateTime.now().subtract(const Duration(days: 365 * 3)),
        passedDate: DateTime.now().subtract(const Duration(days: 30)),
        variant: variant,
      );

  void start() {
    _resetIdleTimer();
    _startIdleVariantTimer();
    _checkSpecialDays();
    _updateHealingMilestones();
    _hungerTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (_disposed) return;
      if (_data.hungerScore > 0) {
        _data = _data.copyWith(hungerScore: _data.hungerScore - 1);
        if (_data.hungerScore == 30) {
          _say('배고파… 간식 줘!');
        }
        _persistDebounced();
        notifyListeners();
      }
    });
    _affectionTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (_disposed) return;
      if (_data.affectionScore > 0 && currentDogState.isResting) {
        _data = _data.copyWith(affectionScore: _data.affectionScore - 1);
        if (_data.affectionScore == 30) {
          _say('심심해… 놀아줘!');
        }
        _persistDebounced();
        notifyListeners();
      }
    });
  }

  void _startIdleVariantTimer() {
    _idleVariantTimer?.cancel();
    _idleVariantTimer = Timer.periodic(idleVariantInterval, (_) {
      if (_disposed || !currentDogState.isResting) return;
      final roll = _random.nextDouble();
      if (roll < 0.2) {
        _playOneShot(_random.nextBool() ? DogState.sniff : DogState.sit);
        return;
      }
      _currentDogState =
          currentDogState == DogState.idle ? DogState.idle2 : DogState.idle;
      notifyListeners();
    });
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleThreshold, _onIdleTimeout);
  }

  void _onIdleTimeout() {
    if (_disposed || !currentDogState.isResting) return;

    if (_random.nextDouble() >= randomActionChance) {
      _resetIdleTimer();
      return;
    }

    final action = _pickRandomIdleAction();
    final config = CorgiAnimationConfig.forState(action);
    if (config.wandering) {
      _startWandering(action);
    } else if (config.oneShot) {
      _playOneShot(action);
    } else {
      _currentDogState = action;
      notifyListeners();
      _resetIdleTimer();
    }
  }

  DogState _pickRandomIdleAction() {
    switch (mood) {
      case PetMood.hungry:
        return _random.nextBool() ? DogState.sniff : DogState.sniffWalk;
      case PetMood.lonely:
        return _random.nextDouble() < 0.6 ? DogState.sit : DogState.idle2;
      case PetMood.happy:
        final roll = _random.nextDouble();
        if (roll < 0.25) return DogState.run;
        if (roll < 0.45) return DogState.jump;
        if (roll < 0.65) return DogState.sniffWalk;
        return _random.nextBool() ? DogState.sit : DogState.sniff;
      case PetMood.content:
        final options = [
          DogState.sit,
          DogState.sniff,
          DogState.idle2,
          DogState.sniffWalk,
          DogState.walk,
        ];
        return options[_random.nextInt(options.length)];
    }
  }

  void _startWandering(DogState state, {Duration? duration}) {
    _wanderTimer?.cancel();
    facingRight = _random.nextBool();
    _currentDogState = state;
    notifyListeners();
    _resetIdleTimer();

    final config = CorgiAnimationConfig.forState(state);
    final wanderDuration = duration ??
        Duration(
          milliseconds: config.duration.inMilliseconds * (_random.nextInt(3) + 2),
        );

    _wanderTimer = Timer(wanderDuration, () {
      if (_disposed) return;
      if (currentDogState == state) {
        _currentDogState = DogState.idle;
        notifyListeners();
      }
    });
  }

  void _playOneShot(DogState state) {
    _wanderTimer?.cancel();
    _currentDogState = state;
    notifyListeners();
  }

  void onAnimationComplete() {
    if (_disposed) return;
    if (CorgiAnimationConfig.forState(currentDogState).oneShot) {
      _currentDogState = DogState.idle;
      _resetIdleTimer();
      notifyListeners();
    }
  }

  void _say(String message) {
    speechMessage = message;
    _speechTimer?.cancel();
    _speechTimer = Timer(const Duration(seconds: 3), () {
      if (_disposed) return;
      speechMessage = null;
      notifyListeners();
    });
    notifyListeners();
  }

  void _react() {
    reactionToken++;
    notifyListeners();
  }

  void _setActionMessage(String message) {
    lastActionMessage = message;
    notifyListeners();
  }

  /// 쓰다듬기 — 기뻐서 점프
  void pet() {
    _data = _data.copyWith(
      affectionScore: (_data.affectionScore + 8).clamp(0, 100),
      lastPettedAt: DateTime.now(),
    );
    _say('$petName도 기뻐할 거야 💛');
    _react();
    _setActionMessage('친밀도가 올랐어요');
    _playOneShot(DogState.jump);
    _resetIdleTimer();
    _persistDebounced();
  }

  /// 간식 주기
  bool feed() {
    if (!canFeed) {
      _say('배불러! 나중에 줘~');
      _setActionMessage('지금은 배가 불러요');
      return false;
    }
    _data = _data.copyWith(
      hungerScore: (_data.hungerScore + 18).clamp(0, 100),
      affectionScore: (_data.affectionScore + 4).clamp(0, 100),
      lastFedAt: DateTime.now(),
    );
    _say(
      favoriteSnack != null
          ? '$petName가 좋아하던 $favoriteSnack! 고마워 🍖'
          : '$petName가 좋아하던 간식이야 🍖',
    );
    _setActionMessage('배고픔이 채워졌어요');
    _startWandering(DogState.walk, duration: const Duration(milliseconds: 1500));
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (_disposed) return;
      if (currentDogState == DogState.walk) {
        _playOneShot(DogState.sniff);
      }
    });
    _persistDebounced();
    return true;
  }

  /// 뛰어놀기 — Run 애니메이션 (친밀도 40+)
  bool play() {
    if (!canPlay) {
      _say('조금 더 친해지면 같이 뛸게!');
      _setActionMessage('친밀도가 더 필요해요');
      return false;
    }
    _data = _data.copyWith(
      affectionScore: (_data.affectionScore + 5).clamp(0, 100),
    );
    _say('신난다! 달려달려! 🎾');
    _setActionMessage('신나게 뛰어놀았어요');
    _startWandering(DogState.run, duration: const Duration(seconds: 3));
    _persistDebounced();
    return true;
  }

  Future<void> setCorgiVariant(CorgiVariant variant) async {
    if (_data.corgiVariant == variant) return;
    _data = _data.copyWith(corgiVariant: variant);
    await _persist();
    notifyListeners();
  }

  /// 무지개다리 너머에게 편지 전달
  Future<void> deliverLetter(String content, {LetterCategory? category}) async {
    final letter = Letter(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content.trim(),
      createdAt: DateTime.now(),
      category: category ?? LetterCategory.daily,
    );
    _data = _data.withLetter(letter).copyWith(
          affectionScore: (_data.affectionScore + 6).clamp(0, 100),
        );
    if (_data.letters.length == 1) {
      _data = _data.withMilestone('first_letter');
    }
    _updateHealingMilestones();
    final cat = category ?? LetterCategory.daily;
    lastComfortReply = ComfortReply.forCategory(cat, petName);
    _say('편지 잘 받았어. 고마워 ✉️');
    _react();
    _setActionMessage('$petName에게 마음이 전해졌어요');
    _playOneShot(DogState.sit);
    _resetIdleTimer();
    await _persist();
    notifyListeners();
  }

  Future<void> addMemory({
    required String title,
    required String content,
    DateTime? memoryDate,
    String? photoPath,
  }) async {
    final memory = Memory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      content: content.trim(),
      createdAt: DateTime.now(),
      memoryDate: memoryDate,
      photoPath: photoPath,
    );
    _data = _data.withMemory(memory);
    _say('소중한 추억이 하나 더 남았어 📷');
    _setActionMessage('추억이 저장됐어요');
    await _persist();
    notifyListeners();
  }

  Future<void> addCheckIn({
    required CheckInMood mood,
    String note = '',
  }) async {
    final checkIn = CheckIn(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mood: mood,
      note: note.trim(),
      createdAt: DateTime.now(),
    );
    _data = _data.withCheckIn(checkIn);
    final comfort = switch (mood) {
      CheckInMood.veryHard => '오늘 많이 힘들었구나. 괜찮아, 천천히 가자.',
      CheckInMood.hard => '힘든 날이야. $petName도 응원하고 있어.',
      CheckInMood.okay => '오늘도 잘 버텼어.',
      CheckInMood.calm => '마음이 조금 편해진 것 같아.',
      CheckInMood.grateful => '감사한 마음, 정말 아름다워.',
    };
    _say(comfort);
    await _persist();
    notifyListeners();
  }

  void _checkSpecialDays() {
    if (_data.isMemorialDay) {
      showMemorialDayDialog = true;
      _say('오늘은 $petName의 기일이에요. 편지를 써볼까요? 🕯️');
    } else if (_data.isBirthday) {
      showMemorialDayDialog = true;
      _say('오늘은 $petName의 생일이에요. 축하해 🎂');
    }
  }

  void clearMemorialDayDialog({bool notify = false}) {
    showMemorialDayDialog = false;
    if (notify) notifyListeners();
  }

  void _updateHealingMilestones() {
    final days = daysSincePassing;
    var updated = _data;
    HealingMilestone? unlocked;
    for (final milestone in HealingMilestone.all) {
      if (milestone.isReached(days) &&
          !updated.completedMilestones.contains(milestone.id)) {
        updated = updated.withMilestone(milestone.id);
        unlocked = milestone;
      }
    }
    if (updated.completedMilestones.length != _data.completedMilestones.length) {
      _data = updated;
      if (unlocked != null) newlyUnlockedMilestone = unlocked;
      _persistDebounced();
    }
  }

  Future<void> deleteLetter(String id) async {
    _data = _data.copyWith(
      letters: _data.letters.where((l) => l.id != id).toList(),
    );
    await _persist();
    notifyListeners();
  }

  Future<void> deleteMemory(String id) async {
    _data = _data.copyWith(
      memories: _data.memories.where((m) => m.id != id).toList(),
    );
    await _persist();
    notifyListeners();
  }

  Future<void> updateMemorialProfile({
    String? petName,
    DateTime? birthDate,
    DateTime? passedDate,
    String? memorialStory,
    String? photoPath,
    String? favoriteSnack,
    String? favoriteWalkSpot,
  }) async {
    _data = _data.copyWith(
      petName: petName,
      birthDate: birthDate,
      passedDate: passedDate,
      memorialStory: memorialStory,
      photoPath: photoPath,
      favoriteSnack: favoriteSnack,
      favoriteWalkSpot: favoriteWalkSpot,
    );
    _updateHealingMilestones();
    await _persist();
    notifyListeners();
  }

  void clearComfortReply({bool notify = false}) {
    lastComfortReply = null;
    if (notify) notifyListeners();
  }

  void clearNewlyUnlockedMilestone({bool notify = false}) {
    newlyUnlockedMilestone = null;
    if (notify) notifyListeners();
  }

  /// 최근 7일 체크인 (없는 날은 null)
  List<CheckIn?> get checkInsLast7Days {
    final today = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - i));
      final match = _data.checkIns.where((c) {
        final d = c.createdAt;
        return d.year == day.year && d.month == day.month && d.day == day.day;
      });
      return match.isEmpty ? null : match.first;
    });
  }

  List<Letter> lettersByCategory(LetterCategory? category) {
    if (category == null) return letters;
    return letters.where((l) => l.category == category).toList();
  }

  List<HealingMilestone> get reachedMilestones => HealingMilestone.all
      .where((m) => m.isReached(daysSincePassing))
      .toList();

  List<HealingMilestone> get upcomingMilestones => HealingMilestone.all
      .where((m) => !m.isReached(daysSincePassing))
      .toList();

  void onTapPet() => pet();

  void clearActionMessage() {
    lastActionMessage = null;
    notifyListeners();
  }

  void _persistDebounced() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 500), _persist);
  }

  Future<void> _persist() async {
    if (_disposed) return;
    _data = _data.copyWith(lastActiveAt: DateTime.now());
    await _storage.save(_data);
  }

  @override
  void dispose() {
    _disposed = true;
    _idleTimer?.cancel();
    _idleVariantTimer?.cancel();
    _hungerTimer?.cancel();
    _affectionTimer?.cancel();
    _speechTimer?.cancel();
    _wanderTimer?.cancel();
    _saveDebounce?.cancel();
    _persist();
    super.dispose();
  }
}
