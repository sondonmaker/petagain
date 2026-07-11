import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../dev/dev_config.dart';
import '../dev/sample_pet_data.dart';
import '../models/comfort_reply.dart';
import '../models/check_in.dart';
import '../models/corgi_animation_config.dart';
import '../models/dog_state.dart';
import '../models/healing_milestone.dart';
import '../models/home_background.dart';
import '../models/letter.dart';
import '../models/letter_category.dart';
import '../models/memory.dart';
import '../models/messenger_corgi.dart';
import '../models/messenger_reply.dart';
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
  Timer? _oneShotHoldTimer;
  Timer? _saveDebounce;
  Timer? _messengerReplyTimer;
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
  String get homeBackgroundId => _data.homeBackgroundId;
  HomeBackground get homeBackground => _data.homeBackground;
  bool get showMessengerGauges => _data.showMessengerGauges;
  bool get largeTextMode => _data.largeTextMode;
  bool get highContrastMode => _data.highContrastMode;
  List<MessengerReply> get messengerReplies =>
      List.unmodifiable(_data.messengerReplies);
  List<MessengerReply> get unreadMessengerReplies =>
      _data.unreadMessengerReplies;
  List<MessengerReply> get pendingMessengerReplies =>
      _data.pendingMessengerReplies;
  DogState get currentDogState => _currentDogState;

  DogState _currentDogState = DogState.idle;

  bool get _isPlayingOneShot =>
      CorgiAnimationConfig.forState(_currentDogState).oneShot;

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
      processDueMessengerReplies();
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
    _say(MessengerCorgi.greetOnboarding(name));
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
    processDueMessengerReplies();
    _messengerReplyTimer?.cancel();
    _messengerReplyTimer = Timer.periodic(
      DevConfig.fastMessengerReplies
          ? const Duration(seconds: 5)
          : const Duration(minutes: 2),
      (_) {
        if (_disposed) return;
        processDueMessengerReplies();
      },
    );
    _hungerTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (_disposed) return;
      if (_data.hungerScore > 0) {
        _data = _data.copyWith(hungerScore: _data.hungerScore - 1);
        if (_data.hungerScore == 30) {
          _say('전할 마음이 많이 쌓였어요. 편지나 간식을 보내주실래요?');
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
          _say('조용해요… 잠시 곁에 있어 주세요.');
        }
        _persistDebounced();
        notifyListeners();
      }
    });
  }

  void _startIdleVariantTimer() {
    _idleVariantTimer?.cancel();
    _idleVariantTimer = Timer.periodic(idleVariantInterval, (_) {
      if (_disposed || !currentDogState.isResting || _isPlayingOneShot) return;
      final roll = _random.nextDouble();
      if (roll < 0.2) {
        _playOneShot(
          _random.nextBool() ? DogState.sniff : DogState.sit,
        );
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
    if (_disposed || !currentDogState.isResting || _isPlayingOneShot) return;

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
    _oneShotHoldTimer?.cancel();
    facingRight = _random.nextBool();
    _currentDogState = state;
    notifyListeners();
    _resetIdleTimer();

    final config = CorgiAnimationConfig.forState(state);
    final wanderDuration = duration ??
        Duration(
          milliseconds: config.duration.inMilliseconds * (_random.nextInt(4) + 4),
        );

    _wanderTimer = Timer(wanderDuration, () {
      if (_disposed) return;
      if (currentDogState == state) {
        _currentDogState = DogState.idle;
        notifyListeners();
      }
    });
  }

  void _playOneShot(DogState state, {bool force = false}) {
    if (!force && _isPlayingOneShot && state != _currentDogState) return;
    _wanderTimer?.cancel();
    _oneShotHoldTimer?.cancel();
    _currentDogState = state;
    notifyListeners();

    final config = CorgiAnimationConfig.forState(state);
    // 루프 원샷(앉아/킁킁/점프): 재생을 반복하다가 holdAfter 후 idle
    if (config.oneShot && config.loop) {
      final playFor = config.holdAfter > Duration.zero
          ? config.holdAfter
          : Duration(milliseconds: config.duration.inMilliseconds * 3);
      _oneShotHoldTimer = Timer(playFor, _finishOneShotHold);
    }
  }

  void onAnimationComplete() {
    if (_disposed) return;
    final config = CorgiAnimationConfig.forState(currentDogState);
    // 루프 액션은 타이머로 종료 — 완료 콜백은 비루프 원샷만
    if (!config.oneShot || config.loop) return;

    final hold = config.holdAfter;
    if (hold > Duration.zero) {
      _oneShotHoldTimer?.cancel();
      _oneShotHoldTimer = Timer(hold, _finishOneShotHold);
      return;
    }
    _returnToIdleFromOneShot();
  }

  void _finishOneShotHold() {
    if (_disposed) return;
    if (!CorgiAnimationConfig.forState(currentDogState).oneShot) return;
    _returnToIdleFromOneShot();
  }

  void _returnToIdleFromOneShot() {
    _oneShotHoldTimer?.cancel();
    _currentDogState = DogState.idle;
    _resetIdleTimer();
    notifyListeners();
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

  /// 마음 전하기 — 꼬별이 기뻐하며 전달 준비
  void pet() {
    _data = _data.copyWith(
      affectionScore: (_data.affectionScore + 8).clamp(0, 100),
      lastPettedAt: DateTime.now(),
    );
    _say('따뜻한 마음 잘 받았어요. $petName에게 전해 줄게요 💛');
    _react();
    _setActionMessage('사랑을 전달할 준비가 됐어요');
    _playOneShot(DogState.jump, force: true);
    _resetIdleTimer();
    _persistDebounced();
  }

  /// 간식 전달 — 꼬별이 아이에게 가져감
  bool feed() {
    if (!canFeed) {
      _say('지금은 충분히 전했어요. 나중에 또 보내 주세요~');
      _setActionMessage('오늘은 충분히 전달했어요');
      return false;
    }
    _data = _data.copyWith(
      hungerScore: (_data.hungerScore + 18).clamp(0, 100),
      affectionScore: (_data.affectionScore + 4).clamp(0, 100),
      lastFedAt: DateTime.now(),
    );
    _say(
      favoriteSnack != null
          ? '좋아요! $petName에게 $favoriteSnack 전해 드릴게요 🍖'
          : '$petName에게 간식 전해 드릴게요 🍖',
    );
    _setActionMessage('간식을 전달했어요');
    _startWandering(DogState.walk, duration: const Duration(seconds: 4));
    Future.delayed(const Duration(seconds: 4), () {
      if (_disposed) return;
      if (currentDogState == DogState.walk && !_isPlayingOneShot) {
        _playOneShot(DogState.sniff);
      }
    });
    _persistDebounced();
    return true;
  }

  /// 기쁨 전달 — 달려서 마음을 나름
  bool play() {
    if (!canPlay) {
      _say('조금 더 마음을 나누면 같이 달려갈게요!');
      _setActionMessage('마음을 조금 더 나눠 주세요');
      return false;
    }
    _data = _data.copyWith(
      affectionScore: (_data.affectionScore + 5).clamp(0, 100),
    );
    _say('신나게 달려서 $petName에게 전해 줄게요! 🎾');
    _setActionMessage('기쁜 마음을 전달했어요');
    _startWandering(DogState.run, duration: const Duration(seconds: 5));
    _persistDebounced();
    return true;
  }

  /// 산책 전달 — 무지개다리 길을 따라감
  void takeWalk() {
    _data = _data.copyWith(
      affectionScore: (_data.affectionScore + 3).clamp(0, 100),
    );
    _say(
      favoriteWalkSpot != null
          ? '$favoriteWalkSpot 길을 따라 $petName에게 갈게요 🦮'
          : '산책길을 따라 $petName에게 갈게요!',
    );
    _setActionMessage('산책길을 따라 전달 중이에요');
    _startWandering(DogState.walk, duration: const Duration(seconds: 5));
    _persistDebounced();
  }

  /// 킁킁 — 아이 향기를 찾음
  void sniffAround() {
    _say('킁킁… $petName 향기가 이쪽에서 나요 👃');
    _setActionMessage('아이를 찾고 있어요');
    _playOneShot(DogState.sniff, force: true);
    _resetIdleTimer();
  }

  /// 앉아 — 소식을 기다림
  void sitDown() {
    _data = _data.copyWith(
      affectionScore: (_data.affectionScore + 2).clamp(0, 100),
    );
    _say('여기서 $petName 소식 기다릴게요 🪑');
    _setActionMessage('조용히 기다리고 있어요');
    _playOneShot(DogState.sit, force: true);
    _resetIdleTimer();
    _persistDebounced();
  }

  /// 탐색 — 무지개다리 쪽을 둘러봄
  void explore() {
    _data = _data.copyWith(
      affectionScore: (_data.affectionScore + 2).clamp(0, 100),
    );
    _say('무지개다리 쪽을 둘러볼게요 🌿');
    _setActionMessage('전달 길을 찾고 있어요');
    _startWandering(DogState.sniffWalk, duration: const Duration(seconds: 5));
    _persistDebounced();
  }

  Future<void> setCorgiVariant(CorgiVariant variant) async {
    if (_data.corgiVariant == variant) return;
    _data = _data.copyWith(corgiVariant: variant);
    await _persist();
    notifyListeners();
  }

  Future<void> setHomeBackground(String backgroundId) async {
    final resolved = HomeBackground.byId(backgroundId).id;
    if (_data.homeBackgroundId == resolved) return;
    _data = _data.copyWith(homeBackgroundId: resolved);
    await _persist();
    notifyListeners();
  }

  Future<void> setShowMessengerGauges(bool show) async {
    if (_data.showMessengerGauges == show) return;
    _data = _data.copyWith(showMessengerGauges: show);
    await _persist();
    notifyListeners();
  }

  Future<void> setLargeTextMode(bool enabled) async {
    if (_data.largeTextMode == enabled) return;
    _data = _data.copyWith(largeTextMode: enabled);
    await _persist();
    notifyListeners();
  }

  Future<void> setHighContrastMode(bool enabled) async {
    if (_data.highContrastMode == enabled) return;
    _data = _data.copyWith(highContrastMode: enabled);
    await _persist();
    notifyListeners();
  }

  /// 무지개다리 너머에게 편지 전달 — 답장은 지연 스케줄로 도착
  Future<void> deliverLetter(String content, {LetterCategory? category}) async {
    final now = DateTime.now();
    final cat = category ?? LetterCategory.daily;
    final letter = Letter(
      id: now.millisecondsSinceEpoch.toString(),
      content: content.trim(),
      createdAt: now,
      category: cat,
    );
    final reply = MessengerReply(
      id: 'reply_${letter.id}',
      letterId: letter.id,
      message: ComfortReply.forCategory(cat, petName),
      category: cat,
      scheduledAt: now,
      deliverAt: _scheduleReplyAt(now, cat),
    );
    _data = _data
        .withLetter(letter)
        .withMessengerReply(reply)
        .copyWith(
          affectionScore: (_data.affectionScore + 6).clamp(0, 100),
        );
    if (_data.letters.length == 1) {
      _data = _data.withMilestone('first_letter');
    }
    _updateHealingMilestones();
    // 즉시 답장 팝업 대신 지연 전달 — 확인은 작성 시트에서 처리
    lastComfortReply = null;
    _say('편지 잘 받았어요. 꼭 $petName에게 전해 드릴게요 ✉️');
    _react();
    _setActionMessage('$petName에게 마음이 전달됐어요');
    _playOneShot(DogState.sit, force: true);
    _resetIdleTimer();
    await _persist();
    notifyListeners();
  }

  DateTime _scheduleReplyAt(DateTime now, LetterCategory category) {
    if (DevConfig.fastMessengerReplies) {
      return now.add(const Duration(seconds: 15));
    }
    final days = switch (category) {
      LetterCategory.longing => 2 + _random.nextInt(2), // 2~3
      LetterCategory.sorry => 2,
      LetterCategory.gratitude => 1 + _random.nextInt(2), // 1~2
      LetterCategory.daily => 1,
    };
    return now.add(Duration(days: days, hours: _random.nextInt(8)));
  }

  /// 도착 시각이 된 답장을 전달 완료로 표시
  bool processDueMessengerReplies([DateTime? now]) {
    final n = now ?? DateTime.now();
    var changed = false;
    final updated = _data.messengerReplies.map((r) {
      if (r.isDue(n)) {
        changed = true;
        return r.copyWith(deliveredAt: n);
      }
      return r;
    }).toList();
    if (!changed) return false;

    _data = _data.copyWith(messengerReplies: updated);
    final newestUnread = updated.where((r) => r.isUnread).toList();
    if (newestUnread.isNotEmpty) {
      lastComfortReply = newestUnread.first.message;
      _say('${MessengerCorgi.name}이 $petName의 마음을 가져왔어요 ✉️');
    }
    _persistDebounced();
    notifyListeners();
    return true;
  }

  Future<void> markMessengerReplyRead(String replyId) async {
    final updated = _data.messengerReplies.map((r) {
      if (r.id == replyId && r.readAt == null) {
        return r.copyWith(readAt: DateTime.now());
      }
      return r;
    }).toList();
    _data = _data.copyWith(messengerReplies: updated);
    if (lastComfortReply != null) {
      final stillUnread = updated.any((r) => r.isUnread);
      if (!stillUnread) lastComfortReply = null;
    }
    await _persist();
    notifyListeners();
  }

  MessengerReply? pendingReplyForLetter(String letterId) {
    for (final r in _data.messengerReplies) {
      if (r.letterId == letterId && !r.isDelivered) return r;
    }
    return null;
  }

  Future<void> addMemory({
    required String title,
    required String content,
    DateTime? memoryDate,
    String? photoPath,
    List<MemorySense> senses = const [],
    MemoryTheme theme = MemoryTheme.general,
  }) async {
    final memory = Memory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      content: content.trim(),
      createdAt: DateTime.now(),
      memoryDate: memoryDate,
      photoPath: photoPath,
      senses: senses,
      theme: theme,
    );
    _data = _data.withMemory(memory);
    _say('소중한 추억, $petName도 좋아할 거예요 📷');
    _setActionMessage('추억이 저장됐어요');
    await _persist();
    notifyListeners();
  }

  Future<void> addCheckIn({
    required CheckInMood mood,
    String note = '',
    bool isReggrief = false,
  }) async {
    final checkIn = CheckIn(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mood: mood,
      note: note.trim(),
      createdAt: DateTime.now(),
      isReggrief: isReggrief,
    );
    _data = _data.withCheckIn(checkIn);
    final comfort = isReggrief
        ? '다시 무거워진 날이에요. 그래도 괜찮아요. 사랑이 아직 있어요.'
        : switch (mood) {
            CheckInMood.veryHard => '오늘 많이 힘드셨죠. 천천히 쉬어요.',
            CheckInMood.hard => '힘든 날이에요. 제가 곁에 있을게요.',
            CheckInMood.okay => '오늘도 잘 버티셨어요.',
            CheckInMood.calm => '마음이 조금 편해진 것 같아요.',
            CheckInMood.grateful => '감사한 마음, 정말 아름다워요.',
          };
    _say(comfort);
    await _persist();
    notifyListeners();
  }

  void _checkSpecialDays() {
    if (_data.isMemorialDay) {
      showMemorialDayDialog = true;
      _say('오늘은 $petName의 기일이에요. 편지를 전해 드릴까요? 🕯️');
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
    _oneShotHoldTimer?.cancel();
    _messengerReplyTimer?.cancel();
    _saveDebounce?.cancel();
    _persist();
    super.dispose();
  }
}
