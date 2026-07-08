import 'package:petagain/models/corgi_animation_config.dart';
import 'package:petagain/models/pet_data.dart';
import 'package:petagain/services/pet_controller.dart';
import 'package:petagain/services/pet_storage.dart';

/// 온보딩 완료된 테스트용 컨트롤러 (타이머 없이 데이터만 세팅)
Future<PetController> createOnboardedController({
  String petName = '몽이',
  DateTime? birthDate,
  DateTime? passedDate,
  String? memorialStory,
  String? favoriteSnack,
  String? favoriteWalkSpot,
  CorgiVariant variant = CorgiVariant.withTail,
  PetStorage? storage,
}) async {
  final store = storage ?? PetStorage();
  final data = PetData.initial().copyWith(
    petName: petName,
    birthDate: birthDate ?? DateTime(2018, 3, 15),
    passedDate: passedDate ?? DateTime.now().subtract(const Duration(days: 45)),
    memorialStory: memorialStory ?? '산책을 좋아했던 아이',
    favoriteSnack: favoriteSnack,
    favoriteWalkSpot: favoriteWalkSpot,
    corgiVariant: variant,
    isOnboarded: true,
  );
  await store.save(data);
  return PetController(storage: store, initialData: data);
}

/// completeMemorialOnboarding() 실제 플로우 테스트용
Future<PetController> createOnboardedControllerViaWizard({
  String petName = '몽이',
  PetStorage? storage,
}) async {
  final controller = PetController(storage: storage ?? PetStorage());
  await controller.completeMemorialOnboarding(
    petName: petName,
    birthDate: DateTime(2018, 3, 15),
    passedDate: DateTime.now().subtract(const Duration(days: 45)),
  );
  return controller;
}

/// 기일/생일 테스트용 — 오늘 날짜에 맞춘 passedDate/birthDate
Future<PetController> createMemorialDayController() async {
  final now = DateTime.now();
  return createOnboardedController(
    passedDate: DateTime(now.year - 1, now.month, now.day),
    birthDate: DateTime(now.year - 5, now.month, now.day + 1),
  );
}
