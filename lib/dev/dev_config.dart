import 'package:flutter/foundation.dart';

/// 개발·테스트용 설정 (릴리스 빌드에서는 [autoSeedSampleData]가 항상 false)
class DevConfig {
  DevConfig._();

  /// true면 저장 데이터가 없거나 온보딩 전일 때 [SamplePetData]를 자동 주입합니다.
  static bool autoSeedSampleData = kDebugMode;

  /// true면 꼬별 답장이 수일 대신 약 15초 뒤 도착 (디버그 체험용)
  static bool fastMessengerReplies = kDebugMode;

  static bool get shouldAutoSeed => kDebugMode && autoSeedSampleData;
}
