/// 홈 화면 배경 선택지
class HomeBackground {
  const HomeBackground({
    required this.id,
    required this.label,
    this.assetPath,
  });

  final String id;
  final String label;

  /// null이면 기본 페인트(시간대 잔디) 배경
  final String? assetPath;

  bool get isPainted => assetPath == null;

  static const painted = HomeBackground(
    id: 'painted',
    label: '기본 들판',
  );

  static const skySoft = HomeBackground(
    id: 'sky_soft',
    label: '부드러운 하늘',
    assetPath: 'assets/background/sky_soft.jpg',
  );

  static const skyPoly = HomeBackground(
    id: 'sky_poly',
    label: '구름 하늘',
    assetPath: 'assets/background/sky_poly.jpg',
  );

  static const cloudy = HomeBackground(
    id: 'cloudy',
    label: '구름 길',
    assetPath: 'assets/background/cloudy.jpg',
  );

  static const rainbow = HomeBackground(
    id: 'rainbow',
    label: '무지개 들판',
    assetPath: 'assets/background/rainbow.jpg',
  );

  static const List<HomeBackground> all = [
    painted,
    skySoft,
    skyPoly,
    cloudy,
    rainbow,
  ];

  static HomeBackground byId(String? id) {
    if (id == null || id.isEmpty) return painted;
    for (final bg in all) {
      if (bg.id == id) return bg;
    }
    return painted;
  }
}
