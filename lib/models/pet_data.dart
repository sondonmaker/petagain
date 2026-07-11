import 'corgi_animation_config.dart';
import 'check_in.dart';
import 'home_background.dart';
import 'letter.dart';
import 'memory.dart';
import 'messenger_reply.dart';

class PetData {
  const PetData({
    required this.petName,
    required this.adoptedAt,
    required this.hungerScore,
    required this.affectionScore,
    required this.letters,
    required this.memories,
    required this.checkIns,
    required this.completedMilestones,
    required this.isOnboarded,
    this.birthDate,
    this.passedDate,
    this.memorialStory,
    this.photoPath,
    this.favoriteSnack,
    this.favoriteWalkSpot,
    this.corgiVariant = CorgiVariant.withTail,
    this.homeBackgroundId = 'painted',
    this.showMessengerGauges = false,
    this.largeTextMode = false,
    this.highContrastMode = false,
    this.messengerReplies = const [],
    this.lastFedAt,
    this.lastPettedAt,
    this.lastActiveAt,
  });

  /// 떠난 반려견 이름
  final String petName;
  final DateTime adoptedAt;
  final int hungerScore;
  final int affectionScore;
  final List<Letter> letters;
  final List<Memory> memories;
  final List<CheckIn> checkIns;
  final List<String> completedMilestones;
  final bool isOnboarded;
  final DateTime? birthDate;
  final DateTime? passedDate;
  final String? memorialStory;
  final String? photoPath;
  final String? favoriteSnack;
  final String? favoriteWalkSpot;
  final CorgiVariant corgiVariant;
  final String homeBackgroundId;

  /// v2: 전달/연결 게이지는 기본 OFF (죄책감 최소화)
  final bool showMessengerGauges;
  final bool largeTextMode;
  final bool highContrastMode;
  final List<MessengerReply> messengerReplies;
  final DateTime? lastFedAt;
  final DateTime? lastPettedAt;
  final DateTime? lastActiveAt;

  HomeBackground get homeBackground => HomeBackground.byId(homeBackgroundId);

  List<MessengerReply> get unreadMessengerReplies =>
      messengerReplies.where((r) => r.isUnread).toList();

  List<MessengerReply> get pendingMessengerReplies =>
      messengerReplies.where((r) => !r.isDelivered).toList();

  static PetData initial() => PetData(
        petName: '',
        adoptedAt: DateTime.now(),
        hungerScore: 80,
        affectionScore: 70,
        letters: const [],
        memories: const [],
        checkIns: const [],
        completedMilestones: const [],
        isOnboarded: false,
      );

  int get daysSincePassing {
    if (passedDate == null) return 0;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .difference(DateTime(passedDate!.year, passedDate!.month, passedDate!.day))
        .inDays;
  }

  int get daysTogether {
    if (birthDate == null || passedDate == null) return 0;
    return DateTime(passedDate!.year, passedDate!.month, passedDate!.day)
        .difference(DateTime(birthDate!.year, birthDate!.month, birthDate!.day))
        .inDays;
  }

  bool get isMemorialDay {
    if (passedDate == null) return false;
    final now = DateTime.now();
    return now.month == passedDate!.month && now.day == passedDate!.day;
  }

  bool get isBirthday {
    if (birthDate == null) return false;
    final now = DateTime.now();
    return now.month == birthDate!.month && now.day == birthDate!.day;
  }

  PetData copyWith({
    String? petName,
    DateTime? adoptedAt,
    int? hungerScore,
    int? affectionScore,
    List<Letter>? letters,
    List<Memory>? memories,
    List<CheckIn>? checkIns,
    List<String>? completedMilestones,
    bool? isOnboarded,
    DateTime? birthDate,
    DateTime? passedDate,
    String? memorialStory,
    String? photoPath,
    String? favoriteSnack,
    String? favoriteWalkSpot,
    CorgiVariant? corgiVariant,
    String? homeBackgroundId,
    bool? showMessengerGauges,
    bool? largeTextMode,
    bool? highContrastMode,
    List<MessengerReply>? messengerReplies,
    DateTime? lastFedAt,
    DateTime? lastPettedAt,
    DateTime? lastActiveAt,
  }) {
    return PetData(
      petName: petName ?? this.petName,
      adoptedAt: adoptedAt ?? this.adoptedAt,
      hungerScore: hungerScore ?? this.hungerScore,
      affectionScore: affectionScore ?? this.affectionScore,
      letters: letters ?? this.letters,
      memories: memories ?? this.memories,
      checkIns: checkIns ?? this.checkIns,
      completedMilestones: completedMilestones ?? this.completedMilestones,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      birthDate: birthDate ?? this.birthDate,
      passedDate: passedDate ?? this.passedDate,
      memorialStory: memorialStory ?? this.memorialStory,
      photoPath: photoPath ?? this.photoPath,
      favoriteSnack: favoriteSnack ?? this.favoriteSnack,
      favoriteWalkSpot: favoriteWalkSpot ?? this.favoriteWalkSpot,
      corgiVariant: corgiVariant ?? this.corgiVariant,
      homeBackgroundId: homeBackgroundId ?? this.homeBackgroundId,
      showMessengerGauges: showMessengerGauges ?? this.showMessengerGauges,
      largeTextMode: largeTextMode ?? this.largeTextMode,
      highContrastMode: highContrastMode ?? this.highContrastMode,
      messengerReplies: messengerReplies ?? this.messengerReplies,
      lastFedAt: lastFedAt ?? this.lastFedAt,
      lastPettedAt: lastPettedAt ?? this.lastPettedAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'petName': petName,
        'adoptedAt': adoptedAt.toIso8601String(),
        'hungerScore': hungerScore,
        'affectionScore': affectionScore,
        'letters': letters.map((l) => l.toJson()).toList(),
        'memories': memories.map((m) => m.toJson()).toList(),
        'checkIns': checkIns.map((c) => c.toJson()).toList(),
        'completedMilestones': completedMilestones,
        'isOnboarded': isOnboarded,
        'birthDate': birthDate?.toIso8601String(),
        'passedDate': passedDate?.toIso8601String(),
        'memorialStory': memorialStory,
        'photoPath': photoPath,
        'favoriteSnack': favoriteSnack,
        'favoriteWalkSpot': favoriteWalkSpot,
        'corgiVariant': corgiVariant.name,
        'homeBackgroundId': homeBackgroundId,
        'showMessengerGauges': showMessengerGauges,
        'largeTextMode': largeTextMode,
        'highContrastMode': highContrastMode,
        'messengerReplies': messengerReplies.map((r) => r.toJson()).toList(),
        'lastFedAt': lastFedAt?.toIso8601String(),
        'lastPettedAt': lastPettedAt?.toIso8601String(),
        'lastActiveAt': lastActiveAt?.toIso8601String(),
      };

  factory PetData.fromJson(Map<String, dynamic> json) => PetData(
        petName: json['petName'] as String? ?? '',
        adoptedAt: DateTime.parse(json['adoptedAt'] as String),
        hungerScore: json['hungerScore'] as int? ?? 80,
        affectionScore: json['affectionScore'] as int? ?? 70,
        letters: (json['letters'] as List<dynamic>? ?? [])
            .map((e) => Letter.fromJson(e as Map<String, dynamic>))
            .toList(),
        memories: (json['memories'] as List<dynamic>? ?? [])
            .map((e) => Memory.fromJson(e as Map<String, dynamic>))
            .toList(),
        checkIns: (json['checkIns'] as List<dynamic>? ?? [])
            .map((e) => CheckIn.fromJson(e as Map<String, dynamic>))
            .toList(),
        completedMilestones: (json['completedMilestones'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        isOnboarded: json['isOnboarded'] as bool? ?? false,
        birthDate: json['birthDate'] != null
            ? DateTime.parse(json['birthDate'] as String)
            : null,
        passedDate: json['passedDate'] != null
            ? DateTime.parse(json['passedDate'] as String)
            : null,
        memorialStory: json['memorialStory'] as String?,
        photoPath: json['photoPath'] as String?,
        favoriteSnack: json['favoriteSnack'] as String?,
        favoriteWalkSpot: json['favoriteWalkSpot'] as String?,
        corgiVariant: CorgiVariant.values.asNameMap()[json['corgiVariant'] as String?] ??
            CorgiVariant.withTail,
        homeBackgroundId: HomeBackground.byId(
          json['homeBackgroundId'] as String?,
        ).id,
        showMessengerGauges: json['showMessengerGauges'] as bool? ?? false,
        largeTextMode: json['largeTextMode'] as bool? ?? false,
        highContrastMode: json['highContrastMode'] as bool? ?? false,
        messengerReplies: (json['messengerReplies'] as List<dynamic>? ?? [])
            .map((e) => MessengerReply.fromJson(e as Map<String, dynamic>))
            .toList(),
        lastFedAt: json['lastFedAt'] != null
            ? DateTime.parse(json['lastFedAt'] as String)
            : null,
        lastPettedAt: json['lastPettedAt'] != null
            ? DateTime.parse(json['lastPettedAt'] as String)
            : null,
        lastActiveAt: json['lastActiveAt'] != null
            ? DateTime.parse(json['lastActiveAt'] as String)
            : null,
      );
}

extension PetDataMutations on PetData {
  PetData withLetter(Letter letter) => copyWith(letters: [letter, ...letters]);

  PetData withMemory(Memory memory) => copyWith(memories: [memory, ...memories]);

  PetData withCheckIn(CheckIn checkIn) => copyWith(checkIns: [checkIn, ...checkIns]);

  PetData withMessengerReply(MessengerReply reply) =>
      copyWith(messengerReplies: [reply, ...messengerReplies]);

  PetData withMilestone(String id) {
    if (completedMilestones.contains(id)) return this;
    return copyWith(completedMilestones: [...completedMilestones, id]);
  }
}
