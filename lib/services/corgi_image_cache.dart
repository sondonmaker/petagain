import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/corgi_animation_config.dart';
import '../models/dog_state.dart';

/// corgi2 스트립 PNG 메모리 캐시 — 애니메이션 전환 시 깜빡임·잘못된 프레임 방지
class CorgiImageCache {
  CorgiImageCache._();

  static final Map<String, ui.Image> _images = {};
  static final Map<String, Future<ui.Image?>> _loading = {};

  static ui.Image? get(String path) => _images[path];

  static Future<void> preloadAll() async {
    final paths = <String>{};
    for (final config in CorgiAnimationConfig.all) {
      for (final variant in CorgiVariant.values) {
        paths.add(config.imagePath(variant));
      }
    }
    await Future.wait(paths.map(load));
  }

  static Future<ui.Image?> load(String path) {
    final cached = _images[path];
    if (cached != null) return Future.value(cached);

    return _loading.putIfAbsent(path, () async {
      try {
        final data = await rootBundle.load(path);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        _images[path] = frame.image;
        return frame.image;
      } catch (_) {
        return null;
      } finally {
        _loading.remove(path);
      }
    });
  }

  @visibleForTesting
  static void clear() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
    _loading.clear();
  }
}
