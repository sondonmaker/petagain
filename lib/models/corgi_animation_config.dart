import 'dog_state.dart';

/// Pixelcave 에셋 변형 — 꼬리 있음 / 없음
enum CorgiVariant {
  withTail,
  noTail,
}

extension CorgiVariantX on CorgiVariant {
  String get label => this == CorgiVariant.withTail ? '꼬리 O' : '꼬리 X';

  String get assetFolder => this == CorgiVariant.withTail
      ? 'corgi2/with_tail'
      : 'corgi2/no_tail';

  String get sheetAssetPath => switch (this) {
        CorgiVariant.withTail => 'assets/corgi/corgi-asset.png',
        CorgiVariant.noTail => 'assets/corgi/corgi-asset(notail).png',
      };
}

/// Pixelcave 800×512 시트 그리드 (레거시 atlas 참조용)
class CorgiSpriteAtlas {
  CorgiSpriteAtlas._();

  static const int sheetWidth = 800;
  static const int sheetHeight = 512;
  static const int rowHeight = 64;

  static const List<List<int>> rowFrameStarts = [
    [112, 176, 241, 307, 374, 439, 504, 569, 634, 698, 761],
    [112, 176, 240, 304, 368],
    [112, 176, 240, 304, 368],
    [112, 176, 240, 304, 368, 432, 496, 560, 624],
    [112, 176, 240, 304, 368],
    [112, 176, 240, 304, 368, 432, 496, 560],
    [112, 176, 240, 304, 368, 432, 496, 560],
    [112, 176, 240, 304, 368, 432, 496, 560],
  ];

  static const List<int> rowFrameWidth = [64, 32, 32, 32, 64, 64, 64, 64];
  static const int frameHeight = 48;

  static int frameWidthForRow(int row) => rowFrameWidth[row];

  /// 시트 상 인접 오렌지 박스 간격 (마지막 프레임은 시트 끝까지)
  static int frameWidthAt(int row, int frameIndex) {
    final starts = rowFrameStarts[row];
    if (frameIndex < starts.length - 1) {
      return starts[frameIndex + 1] - starts[frameIndex];
    }
    return sheetWidth - starts[frameIndex];
  }

  static double frameLeft(int row, int frameIndex) =>
      rowFrameStarts[row][frameIndex].toDouble();

  static double frameTop(int row) => (row * rowHeight).toDouble();
}

/// 웰시코기 스프라이트 설정 — corgi2 고정 셀 슬라이스
class CorgiAnimationConfig {
  const CorgiAnimationConfig({
    required this.state,
    required this.sheetRow,
    required this.frames,
    required this.duration,
    required this.sliceFrameWidth,
    required this.sliceFrameHeight,
    this.loop = true,
    this.oneShot = false,
    this.wandering = false,
    this.holdAfter = Duration.zero,
    this.description = '',
    this.fileName = '',
    this.frameStripWidths,
  });

  final DogState state;
  final int sheetRow;
  final int frames;
  final Duration duration;
  final bool loop;
  final bool oneShot;
  final bool wandering;
  /// 원샷(버튼) 액션에서 루프 재생을 유지하는 시간. [loop]가 true일 때 사용.
  final Duration holdAfter;
  final String description;
  final String fileName;

  final int sliceFrameWidth;
  final int sliceFrameHeight;

  /// 스트립 내 프레임별 실제 너비 (오렌지 박스 간격). null이면 균일 [sliceFrameWidth].
  final List<int>? frameStripWidths;

  int get frameWidth => sliceFrameWidth;
  int get frameHeight => sliceFrameHeight;
  int get layoutFrameWidth {
    if (frameStripWidths == null || frameStripWidths!.isEmpty) {
      return sliceFrameWidth;
    }
    return frameStripWidths!.reduce((a, b) => a > b ? a : b);
  }

  int layoutFrameWidthFor(CorgiVariant variant) => layoutFrameWidth;

  int frameStripWidthAt(int index) {
    if (frameStripWidths != null && index < frameStripWidths!.length) {
      return frameStripWidths![index];
    }
    return sliceFrameWidth;
  }

  int frameStripXAt(int index) {
    var x = 0;
    for (var i = 0; i < index; i++) {
      x += frameStripWidthAt(i);
    }
    return x;
  }

  static const bool useAtlas = false;

  String sheetPath(CorgiVariant variant) => variant.sheetAssetPath;

  String imagePath(CorgiVariant variant) =>
      'assets/corgi/${variant.assetFolder}/$fileName';

  static const List<CorgiAnimationConfig> all = [
    CorgiAnimationConfig(
      state: DogState.jump,
      sheetRow: 0,
      fileName: 'corgi_jump.png',
      frames: 4,
      sliceFrameWidth: 32,
      sliceFrameHeight: 48,
      frameStripWidths: [32, 32, 32, 25],
      duration: Duration(milliseconds: 500),
      loop: true,
      oneShot: true,
      holdAfter: Duration(seconds: 2),
      description: '기뻐서 점프 — 쓰다듬기/터치',
    ),
    CorgiAnimationConfig(
      state: DogState.idle,
      sheetRow: 1,
      fileName: 'corgi_idle1.png',
      frames: 5,
      sliceFrameWidth: 32,
      sliceFrameHeight: 48,
      duration: Duration(milliseconds: 500),
      description: '기본 숨쉬기 대기',
    ),
    CorgiAnimationConfig(
      state: DogState.idle2,
      sheetRow: 2,
      fileName: 'corgi_idle2.png',
      frames: 5,
      sliceFrameWidth: 32,
      sliceFrameHeight: 48,
      duration: Duration(milliseconds: 500),
      description: '대기 변형 — 자동 전환',
    ),
    CorgiAnimationConfig(
      state: DogState.sit,
      sheetRow: 3,
      fileName: 'corgi_sit.png',
      frames: 9,
      sliceFrameWidth: 32,
      sliceFrameHeight: 48,
      frameStripWidths: [32, 32, 31, 30, 30, 30, 30, 30, 30],
      duration: Duration(milliseconds: 1200),
      loop: true,
      oneShot: true,
      holdAfter: Duration(seconds: 4),
      description: '앉기 — 편지 받기, 심심할 때',
    ),
    CorgiAnimationConfig(
      state: DogState.walk,
      sheetRow: 4,
      fileName: 'corgi_walk.png',
      frames: 5,
      sliceFrameWidth: 35,
      sliceFrameHeight: 48,
      frameStripWidths: [35, 32, 32, 32, 32],
      duration: Duration(milliseconds: 700),
      wandering: true,
      description: '걷기 — 간식 먹기, 산책',
    ),
    CorgiAnimationConfig(
      state: DogState.run,
      sheetRow: 5,
      fileName: 'corgi_run.png',
      frames: 8,
      sliceFrameWidth: 34,
      sliceFrameHeight: 48,
      frameStripWidths: [34, 33, 32, 32, 32, 32, 32, 33],
      duration: Duration(milliseconds: 720),
      wandering: true,
      description: '달리기 — 행복할 때, 신나게 놀기',
    ),
    CorgiAnimationConfig(
      state: DogState.sniff,
      sheetRow: 6,
      fileName: 'corgi_sniff.png',
      frames: 8,
      sliceFrameWidth: 38,
      sliceFrameHeight: 48,
      frameStripWidths: [38, 37, 37, 38, 37, 37, 38, 38],
      duration: Duration(milliseconds: 1100),
      loop: true,
      oneShot: true,
      holdAfter: Duration(milliseconds: 3500),
      description: '킁킁 — 냄새 맡기, 배고플 때',
    ),
    CorgiAnimationConfig(
      state: DogState.sniffWalk,
      sheetRow: 7,
      fileName: 'corgi_sniff_walk.png',
      frames: 8,
      sliceFrameWidth: 38,
      sliceFrameHeight: 48,
      frameStripWidths: [38, 37, 37, 38, 37, 37, 38, 38],
      duration: Duration(milliseconds: 1000),
      wandering: true,
      description: '킁킁 걷기 — 탐색, 배고플 때 산책',
    ),
  ];

  static final Map<DogState, CorgiAnimationConfig> _byState = {
    for (final c in all) c.state: c,
  };

  static CorgiAnimationConfig forState(DogState state) => _byState[state]!;
}
