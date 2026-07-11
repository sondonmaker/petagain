import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/corgi_animation_config.dart';
import '../services/corgi_image_cache.dart';

/// 스프라이트 시트를 프레임 단위로 잘라 애니메이션 재생 (1:1 픽셀, 정수 스케일)
class SpriteSheetAnimation extends StatefulWidget {
  const SpriteSheetAnimation({
    super.key,
    required this.imagePath,
    required this.frames,
    required this.frameWidth,
    required this.frameHeight,
    required this.duration,
    this.layoutFrameWidth,
    this.frameStripWidths,
    this.loop = true,
    this.flipX = false,
    this.displayScale = 1,
    this.onComplete,
    this.atlasRow,
  });

  final String imagePath;
  final int frames;
  final int frameWidth;
  final int frameHeight;
  final int? layoutFrameWidth;
  final List<int>? frameStripWidths;
  final Duration duration;
  final bool loop;
  final bool flipX;
  /// Integer pixel scale applied in paint (layout size = logical × scale).
  final int displayScale;
  final VoidCallback? onComplete;
  final int? atlasRow;

  @override
  State<SpriteSheetAnimation> createState() => SpriteSheetAnimationState();
}

@visibleForTesting
class SpriteSheetAnimationState extends State<SpriteSheetAnimation>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  ui.Image? _image;
  String? _loadedPath;
  bool _loadFailed = false;

  bool get _isAtlas => widget.atlasRow != null;

  int get _layoutW => widget.layoutFrameWidth ?? widget.frameWidth;

  @override
  void initState() {
    super.initState();
    _loadImage();
    _startAnimation();
  }

  @override
  void didUpdateWidget(SpriteSheetAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) {
      _loadImage();
    }
    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.frames != widget.frames ||
        oldWidget.duration != widget.duration ||
        oldWidget.loop != widget.loop ||
        oldWidget.atlasRow != widget.atlasRow ||
        oldWidget.frameWidth != widget.frameWidth ||
        oldWidget.frameHeight != widget.frameHeight ||
        oldWidget.layoutFrameWidth != widget.layoutFrameWidth ||
        oldWidget.displayScale != widget.displayScale ||
        !listEquals(oldWidget.frameStripWidths, widget.frameStripWidths)) {
      _startAnimation();
    }
  }

  void _startAnimation() {
    _controller?.dispose();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    if (widget.loop) {
      _controller!.repeat();
    } else {
      _controller!.forward().whenComplete(() {
        if (mounted) widget.onComplete?.call();
      });
    }

    _controller!.addListener(_onFrameTick);
  }

  void _onFrameTick() {
    if (mounted) setState(() {});
  }

  @visibleForTesting
  int get currentFrame => _currentFrame;

  int get _currentFrame {
    final controller = _controller;
    if (controller == null || widget.frames <= 0) return 0;

    final raw = (controller.value * widget.frames).floor();
    if (widget.loop) return raw % widget.frames;
    return raw.clamp(0, widget.frames - 1);
  }

  int _stripWidthAt(int index) {
    final widths = widget.frameStripWidths;
    if (widths != null && index < widths.length) return widths[index];
    return widget.frameWidth;
  }

  int _stripXAt(int index) {
    var x = 0;
    for (var i = 0; i < index; i++) {
      x += _stripWidthAt(i);
    }
    return x;
  }

  Future<void> _loadImage() async {
    final path = widget.imagePath;
    if (_loadedPath == path && _image != null) return;

    final cached = CorgiImageCache.get(path);
    if (cached != null) {
      if (!mounted) return;
      setState(() {
        _image = cached;
        _loadedPath = path;
        _loadFailed = false;
      });
      return;
    }

    final image = await CorgiImageCache.load(path);
    if (!mounted || widget.imagePath != path) return;
    setState(() {
      _image = image;
      _loadedPath = image != null ? path : null;
      _loadFailed = image == null;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    _image = null;
    super.dispose();
  }

  Rect? _sourceRect(int frameIndex) {
    final fh = widget.frameHeight;
    if (fh <= 0) return null;

    if (_isAtlas) {
      final row = widget.atlasRow!;
      return Rect.fromLTWH(
        CorgiSpriteAtlas.frameLeft(row, frameIndex),
        CorgiSpriteAtlas.frameTop(row),
        CorgiSpriteAtlas.frameWidthForRow(row).toDouble(),
        fh.toDouble(),
      );
    }

    final fw = _stripWidthAt(frameIndex);
    if (fw <= 0) return null;
    return Rect.fromLTWH(
      _stripXAt(frameIndex).toDouble(),
      0,
      fw.toDouble(),
      fh.toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final frameIndex = _currentFrame.clamp(0, widget.frames - 1);
    final scale = widget.displayScale.clamp(1, 12);
    final layoutW = (_layoutW * scale).toDouble();
    final layoutH = (widget.frameHeight * scale).toDouble();
    final frameW = (_stripWidthAt(frameIndex) * scale).toDouble();

    if (_loadFailed) {
      return SizedBox(
        width: layoutW,
        height: layoutH,
        child: ColoredBox(
          color: const Color(0xFFFFCC80),
          child: Icon(Icons.pets, size: layoutW * 0.5),
        ),
      );
    }

    final image = _image;
    final src = _sourceRect(frameIndex);
    if (image == null || src == null) {
      return SizedBox(width: layoutW, height: layoutH);
    }

    final maxW = image.width.toDouble();
    final maxH = image.height.toDouble();
    if (src.left >= maxW || src.top >= maxH) {
      return SizedBox(width: layoutW, height: layoutH);
    }

    final safeSrc = Rect.fromLTRB(
      src.left.clamp(0.0, maxW),
      src.top.clamp(0.0, maxH),
      src.right.clamp(0.0, maxW),
      src.bottom.clamp(0.0, maxH),
    );
    if (safeSrc.width < 1 || safeSrc.height < 1) {
      return SizedBox(width: layoutW, height: layoutH);
    }

    final offsetX = (layoutW - frameW) / 2;

    return RepaintBoundary(
      child: ClipRect(
        child: SizedBox(
          width: layoutW,
          height: layoutH,
          child: CustomPaint(
            size: Size(layoutW, layoutH),
            painter: _SpriteFramePainter(
              image: image,
              sourceRect: safeSrc,
              destRect: Rect.fromLTWH(offsetX, 0, frameW, layoutH),
              flipX: widget.flipX,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpriteFramePainter extends CustomPainter {
  const _SpriteFramePainter({
    required this.image,
    required this.sourceRect,
    required this.destRect,
    required this.flipX,
  });

  final ui.Image image;
  final Rect sourceRect;
  final Rect destRect;
  final bool flipX;

  @override
  void paint(Canvas canvas, Size size) {
    final src = Rect.fromLTWH(
      sourceRect.left.floorToDouble(),
      sourceRect.top.floorToDouble(),
      sourceRect.width.floorToDouble(),
      sourceRect.height.floorToDouble(),
    );

    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;

    canvas.save();
    if (flipX) {
      canvas.translate(destRect.right, destRect.top);
      canvas.scale(-1, 1);
      canvas.drawImageRect(image, src, Rect.fromLTWH(0, 0, destRect.width, destRect.height), paint);
    } else {
      canvas.drawImageRect(image, src, destRect, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpriteFramePainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.sourceRect != sourceRect ||
      oldDelegate.destRect != destRect ||
      oldDelegate.flipX != flipX;
}

/// [CorgiAnimationConfig]에 맞춘 스프라이트 — 1x 렌더 후 정수 배율 확대
class CorgiSprite extends StatelessWidget {
  const CorgiSprite({
    super.key,
    required this.config,
    required this.variant,
    this.scale = 4.0,
    this.flipX = false,
    this.onComplete,
  });

  final CorgiAnimationConfig config;
  final CorgiVariant variant;
  final double scale;
  final bool flipX;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final useAtlas = CorgiAnimationConfig.useAtlas;
    final imagePath = useAtlas
        ? config.sheetPath(variant)
        : config.imagePath(variant);
    final pixelScale = scale.round().clamp(1, 12);

    return SpriteSheetAnimation(
      key: ValueKey(imagePath),
      imagePath: imagePath,
      frames: config.frames,
      frameWidth: config.frameWidth,
      frameHeight: config.frameHeight,
      layoutFrameWidth: config.layoutFrameWidth,
      frameStripWidths: config.frameStripWidths,
      duration: config.duration,
      loop: config.loop,
      flipX: flipX,
      displayScale: pixelScale,
      onComplete: onComplete,
      atlasRow: useAtlas ? config.sheetRow : null,
    );
  }
}

/// 디바이스 픽셀 경계에 맞춰 좌표를 스냅 (도트 아트 흐림 방지)
double snapToPixel(double value, double devicePixelRatio) {
  if (devicePixelRatio <= 0) return value;
  return (value * devicePixelRatio).round() / devicePixelRatio;
}
