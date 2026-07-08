import 'dog_state.dart';

/// Pixelcave 에셋 변형 — 꼬리 있음 / 없음
enum CorgiVariant {
  withTail,
  noTail,
}

extension CorgiVariantX on CorgiVariant {
  String get label => this == CorgiVariant.withTail ? '꼬리 O' : '꼬리 X';

  /// 슬라이스 폴더 (레거시)
  String get assetFolder =>
      this == CorgiVariant.withTail ? 'with_tail' : 'no_tail';

  /// 원본 800×512 스프라이트 시트 — 슬라이스 없이 앱에서 직접 재생
  String get sheetAssetPath => switch (this) {
        CorgiVariant.withTail => 'assets/corgi/corgi-asset.png',
        CorgiVariant.noTail => 'assets/corgi/corgi-asset(notail).png',
      };
}

/// Pixelcave 800×512 시트 그리드 레이아웃
class CorgiSpriteAtlas {
  CorgiSpriteAtlas._();

  static const int sheetWidth = 800;
  static const int sheetHeight = 512;
  static const int rowHeight = 64;
  static const int frameWidth = 32;
  static const int frameHeight = 28;
  static const int spriteOx = 16;
  static const int spriteOy = 18;
  static const int framePitch = 64;

  /// 행별 첫 프레임 x (자동 감지값, walk만 111)
  static const List<int> rowOriginX = [112, 112, 112, 112, 111, 112, 112, 112];

  static double frameLeft(int row, int frameIndex) =>
      (rowOriginX[row] + frameIndex * framePitch + spriteOx).toDouble();

  static double frameTop(int row) => (row * rowHeight + spriteOy).toDouble();
}

/// 웰시코기 스프라이트 시트 설정 (32×28px per frame)
///
/// 공식 스펙: https://pixelcave.itch.io/animated-corgi-sprite
/// Jump 11 | Idle1 5 | Idle2 5 | Sit 9 | Walk 5 | Run 8 | Sniff 8 | Sniff walk 8
class CorgiAnimationConfig {
  const CorgiAnimationConfig({
    required this.state,
    required this.sheetRow,
    required this.frames,
    required this.duration,
    this.loop = true,
    this.oneShot = false,
    this.wandering = false,
    this.description = '',
    this.fileName = '',
  });

  final DogState state;
  final int sheetRow;
  final int frames;
  final Duration duration;
  final bool loop;
  final bool oneShot;
  final bool wandering;
  final String description;

  /// 슬라이스 파일명 (선택, `useSlicedAssets` 시)
  final String fileName;

  static const int frameWidth = CorgiSpriteAtlas.frameWidth;
  static const int frameHeight = CorgiSpriteAtlas.frameHeight;

  /// true = 원본 800×512 시트에서 행 단위 재생 (검은 배경 합성 이슈 있음)
  /// false = 투명 슬라이스 PNG 사용 (권장)
  static const bool useAtlas = false;

  String sheetPath(CorgiVariant variant) => variant.sheetAssetPath;

  String imagePath(CorgiVariant variant) =>
      'assets/corgi/${variant.assetFolder}/$fileName';

  static const List<CorgiAnimationConfig> all = [
    CorgiAnimationConfig(
      state: DogState.jump,
      sheetRow: 0,
      fileName: 'corgi_jump.png',
      frames: 11,
      duration: Duration(milliseconds: 770),
      loop: false,
      oneShot: true,
      description: '기뻐서 점프 — 쓰다듬기/터치',
    ),
    CorgiAnimationConfig(
      state: DogState.idle,
      sheetRow: 1,
      fileName: 'corgi_idle1.png',
      frames: 5,
      duration: Duration(milliseconds: 500),
      description: '기본 숨쉬기 대기',
    ),
    CorgiAnimationConfig(
      state: DogState.idle2,
      sheetRow: 2,
      fileName: 'corgi_idle2.png',
      frames: 5,
      duration: Duration(milliseconds: 500),
      description: '대기 변형 — 자동 전환',
    ),
    CorgiAnimationConfig(
      state: DogState.sit,
      sheetRow: 3,
      fileName: 'corgi_sit.png',
      frames: 9,
      duration: Duration(milliseconds: 810),
      loop: false,
      oneShot: true,
      description: '앉기 — 편지 받기, 심심할 때',
    ),
    CorgiAnimationConfig(
      state: DogState.walk,
      sheetRow: 4,
      fileName: 'corgi_walk.png',
      frames: 5,
      duration: Duration(milliseconds: 500),
      wandering: true,
      description: '걷기 — 간식 먹기, 산책',
    ),
    CorgiAnimationConfig(
      state: DogState.run,
      sheetRow: 5,
      fileName: 'corgi_run.png',
      frames: 8,
      duration: Duration(milliseconds: 560),
      wandering: true,
      description: '달리기 — 행복할 때, 신나게 놀기',
    ),
    CorgiAnimationConfig(
      state: DogState.sniff,
      sheetRow: 6,
      fileName: 'corgi_sniff.png',
      frames: 8,
      duration: Duration(milliseconds: 720),
      loop: false,
      oneShot: true,
      description: '킁킁 — 냄새 맡기, 배고플 때',
    ),
    CorgiAnimationConfig(
      state: DogState.sniffWalk,
      sheetRow: 7,
      fileName: 'corgi_sniff_walk.png',
      frames: 8,
      duration: Duration(milliseconds: 800),
      wandering: true,
      description: '킁킁 걷기 — 탐색, 배고플 때 산책',
    ),
  ];

  static final Map<DogState, CorgiAnimationConfig> _byState = {
    for (final c in all) c.state: c,
  };

  static CorgiAnimationConfig forState(DogState state) => _byState[state]!;
}
