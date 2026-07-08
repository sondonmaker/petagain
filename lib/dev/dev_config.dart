import 'package:flutter/foundation.dart';

/// 개발·테스트용 설정 (릴리스 빌드에서는 [autoSeedSampleData]가 항상 false)
class DevConfig {
  DevConfig._();

  /// true면 저장 데이터가 없거나 온보딩 전일 때 [SamplePetData]를 자동 주입합니다.
  static bool autoSeedSampleData = kDebugMode;

  static bool get shouldAutoSeed => kDebugMode && autoSeedSampleData;
}
