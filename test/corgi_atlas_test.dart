import 'package:flutter_test/flutter_test.dart';
import 'package:petagain/models/corgi_animation_config.dart';
import 'package:petagain/models/dog_state.dart';

void main() {
  group('Corgi sprite configuration', () {
    test('corgi2 sliced assets are default', () {
      expect(CorgiAnimationConfig.useAtlas, isFalse);
    });

    test('corgi2 paths resolve for both variants', () {
      final idle = CorgiAnimationConfig.forState(DogState.idle);
      expect(
        idle.imagePath(CorgiVariant.withTail),
        'assets/corgi/corgi2/with_tail/corgi_idle1.png',
      );
      expect(
        idle.imagePath(CorgiVariant.noTail),
        'assets/corgi/corgi2/no_tail/corgi_idle1.png',
      );
    });

    test('all 8 dog states map to unique sheet rows', () {
      final rows = CorgiAnimationConfig.all.map((c) => c.sheetRow).toList();
      expect(rows, [0, 1, 2, 3, 4, 5, 6, 7]);
      expect(rows.toSet().length, 8);
    });

    test('frame counts match Pixelcave spec', () {
      final expected = {
        DogState.jump: 4,
        DogState.idle: 5,
        DogState.idle2: 5,
        DogState.sit: 9,
        DogState.walk: 5,
        DogState.run: 8,
        DogState.sniff: 8,
        DogState.sniffWalk: 8,
      };
      for (final entry in expected.entries) {
        expect(CorgiAnimationConfig.forState(entry.key).frames, entry.value);
      }
    });

    test('content-trimmed slice frame widths per animation', () {
      final jump = CorgiAnimationConfig.forState(DogState.jump);
      expect(jump.sliceFrameWidth, 32);
      expect(jump.layoutFrameWidthFor(CorgiVariant.withTail), 32);
      expect(jump.frameHeight, 48);
      expect(jump.frameStripWidths, [32, 32, 32, 25]);

      final idle = CorgiAnimationConfig.forState(DogState.idle);
      expect(idle.sliceFrameWidth, 32);

      final sniff = CorgiAnimationConfig.forState(DogState.sniff);
      expect(sniff.sliceFrameWidth, 38);
      expect(sniff.frameStripWidths, [38, 37, 37, 38, 37, 37, 38, 38]);
    });

    test('atlas frame positions stay within 800x512 sheet', () {
      for (final config in CorgiAnimationConfig.all) {
        for (var i = 0; i < config.frames; i++) {
          final left = CorgiSpriteAtlas.frameLeft(config.sheetRow, i);
          final top = CorgiSpriteAtlas.frameTop(config.sheetRow);
          final fw = CorgiSpriteAtlas.frameWidthAt(config.sheetRow, i);
          expect(
            left + fw,
            lessThanOrEqualTo(CorgiSpriteAtlas.sheetWidth),
          );
          expect(
            top + CorgiSpriteAtlas.frameHeight,
            lessThanOrEqualTo(CorgiSpriteAtlas.sheetHeight),
          );
        }
      }
    });
  });
}
