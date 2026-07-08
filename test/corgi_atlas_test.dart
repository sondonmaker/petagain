import 'package:flutter_test/flutter_test.dart';
import 'package:petagain/models/corgi_animation_config.dart';
import 'package:petagain/models/dog_state.dart';

void main() {
  group('Corgi atlas configuration', () {
    test('useAtlas is disabled for reliable transparent sprites', () {
      expect(CorgiAnimationConfig.useAtlas, isFalse);
    });

    test('strip image paths resolve for both variants', () {
      final idle = CorgiAnimationConfig.forState(DogState.idle);
      expect(idle.imagePath(CorgiVariant.withTail), contains('with_tail/corgi_idle1.png'));
      expect(idle.imagePath(CorgiVariant.noTail), contains('no_tail/corgi_idle1.png'));
    });

    test('all 8 dog states map to unique sheet rows', () {
      final rows = CorgiAnimationConfig.all.map((c) => c.sheetRow).toList();
      expect(rows, [0, 1, 2, 3, 4, 5, 6, 7]);
      expect(rows.toSet().length, 8);
    });

    test('frame counts match Pixelcave spec', () {
      final expected = {
        DogState.jump: 11,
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

    test('frame positions stay within 800x512 sheet', () {
      for (final config in CorgiAnimationConfig.all) {
        for (var i = 0; i < config.frames; i++) {
          final left = CorgiSpriteAtlas.frameLeft(config.sheetRow, i);
          final top = CorgiSpriteAtlas.frameTop(config.sheetRow);
          expect(left + CorgiSpriteAtlas.frameWidth, lessThanOrEqualTo(CorgiSpriteAtlas.sheetWidth));
          expect(top + CorgiSpriteAtlas.frameHeight, lessThanOrEqualTo(CorgiSpriteAtlas.sheetHeight));
        }
      }
    });
  });
}
