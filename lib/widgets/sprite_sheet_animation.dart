import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/corgi_animation_config.dart';

/// 스프라이트 시트를 프레임 단위로 잘라 애니메이션 재생
///
/// 가로 스트립 PNG(`corgi_idle1.png` 등)에서 [sourceRect] X를 밀어 한 프레임씩 보여줍니다.
/// [atlasRow]가 지정되면 800×512 원본 시트에서 행 단위로 재생합니다.
class SpriteSheetAnimation extends StatefulWidget {
  const SpriteSheetAnimation({
    super.key,
    required this.imagePath,
    required this.frames,
    required this.frameWidth,
    required this.frameHeight,
    required this.duration,
    this.loop = true,
    this.scale = 4.0,
    this.flipX = false,
    this.onComplete,
    this.atlasRow,
    this.screenBlend = true,
  });

  final String imagePath;
  final int frames;
  final int frameWidth;
  final int frameHeight;
  final Duration duration;
  final bool loop;
  final double scale;
  final bool flipX;
  final VoidCallback? onComplete;

  /// 원본 시트의 행 번호 (0=jump … 7=sniff_walk). null = 가로 스트립 모드.
  final int? atlasRow;

  /// 검은 배경 시트를 잔디 위에 합성할 때 screen 블렌드
  final bool screenBlend;

  @override
  State<SpriteSheetAnimation> createState() => SpriteSheetAnimationState();
}

@visibleForTesting
class SpriteSheetAnimationState extends State<SpriteSheetAnimation>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  ui.Image? _image;
  bool _loadFailed = false;

  bool get _isAtlas => widget.atlasRow != null;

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
        oldWidget.atlasRow != widget.atlasRow) {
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

  Future<void> _loadImage() async {
    final path = widget.imagePath;
    setState(() {
      _loadFailed = false;
      _image?.dispose();
      _image = null;
    });

    try {
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      if (!mounted || widget.imagePath != path) {
        frame.image.dispose();
        return;
      }
      setState(() {
        _image?.dispose();
        _image = frame.image;
      });
    } catch (error, stackTrace) {
      debugPrint('Corgi asset failed: $path — $error\n$stackTrace');
      if (!mounted || widget.imagePath != path) return;
      setState(() => _loadFailed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _image?.dispose();
    super.dispose();
  }

  Rect _sourceRect(int frameIndex) {
    if (_isAtlas) {
      return Rect.fromLTWH(
        CorgiSpriteAtlas.frameLeft(widget.atlasRow!, frameIndex),
        CorgiSpriteAtlas.frameTop(widget.atlasRow!),
        widget.frameWidth.toDouble(),
        widget.frameHeight.toDouble(),
      );
    }
    return Rect.fromLTWH(
      frameIndex * widget.frameWidth.toDouble(),
      0,
      widget.frameWidth.toDouble(),
      widget.frameHeight.toDouble(),
    );
  }

  Widget _placeholder() {
    return Container(
      width: widget.frameWidth.toDouble(),
      height: widget.frameHeight.toDouble(),
      color: const Color(0xFFFFCC80),
      child: const Icon(Icons.pets, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewportW = widget.frameWidth.toDouble();
    final viewportH = widget.frameHeight.toDouble();
    final frameIndex = _currentFrame;

    Widget sprite;
    if (_loadFailed) {
      sprite = _placeholder();
    } else if (_image == null) {
      sprite = SizedBox(width: viewportW, height: viewportH);
    } else {
      sprite = CustomPaint(
        size: Size(viewportW, viewportH),
        painter: _SpriteFramePainter(
          image: _image!,
          sourceRect: _sourceRect(frameIndex),
          flipX: widget.flipX,
          screenBlend: _isAtlas && widget.screenBlend,
        ),
      );
    }

    return RepaintBoundary(
      child: Transform.scale(
        scale: widget.scale,
        alignment: Alignment.center,
        filterQuality: FilterQuality.none,
        child: SizedBox(
          width: viewportW,
          height: viewportH,
          child: sprite,
        ),
      ),
    );
  }
}

class _SpriteFramePainter extends CustomPainter {
  const _SpriteFramePainter({
    required this.image,
    required this.sourceRect,
    required this.flipX,
    required this.screenBlend,
  });

  final ui.Image image;
  final Rect sourceRect;
  final bool flipX;
  final bool screenBlend;

  @override
  void paint(Canvas canvas, Size size) {
    final dst = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;

    if (screenBlend) {
      paint.blendMode = BlendMode.screen;
    }

    canvas.save();
    if (flipX) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawImageRect(image, sourceRect, dst, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpriteFramePainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.sourceRect != sourceRect ||
      oldDelegate.flipX != flipX ||
      oldDelegate.screenBlend != screenBlend;
}

/// [CorgiAnimationConfig]에 맞춘 스프라이트 위젯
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

    return SpriteSheetAnimation(
      imagePath: useAtlas
          ? config.sheetPath(variant)
          : config.imagePath(variant),
      frames: config.frames,
      frameWidth: CorgiAnimationConfig.frameWidth,
      frameHeight: CorgiAnimationConfig.frameHeight,
      duration: config.duration,
      loop: config.loop,
      scale: scale,
      flipX: flipX,
      onComplete: onComplete,
      atlasRow: useAtlas ? config.sheetRow : null,
      screenBlend: useAtlas,
    );
  }
}
