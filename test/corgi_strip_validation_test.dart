import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petagain/models/corgi_animation_config.dart';
import 'package:petagain/models/dog_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('corgi2 strip layout', () {
    late Map<String, dynamic> layout;

    setUpAll(() async {
      final raw = await rootBundle.loadString('assets/corgi/corgi2/cell_layout.json');
      layout = jsonDecode(raw) as Map<String, dynamic>;
    });

    test('dart config frame widths match cell_layout.json per variant', () {
      final animations = layout['animations'] as Map<String, dynamic>;

      for (final config in CorgiAnimationConfig.all) {
        final baseName =
            config.fileName.replaceFirst('corgi_', '').replaceAll('.png', '');
        final wtKey = 'with_tail/$baseName';
        final ntKey = 'no_tail/$baseName';

        final wtMeta = animations[wtKey] as Map<String, dynamic>?;
        final ntMeta = animations[ntKey] as Map<String, dynamic>?;
        expect(wtMeta, isNotNull, reason: 'missing $wtKey in layout');
        expect(ntMeta, isNotNull, reason: 'missing $ntKey in layout');

        final wtWidths = (wtMeta!['frameWidths'] as List).cast<int>();
        final ntWidths = (ntMeta!['frameWidths'] as List).cast<int>();

        expect(config.frames, wtWidths.length, reason: config.state.name);
        expect(config.frames, ntWidths.length, reason: config.state.name);

        if (config.frameStripWidths != null) {
          expect(config.frameStripWidths, wtWidths, reason: config.state.name);
          expect(config.frameStripWidths, ntWidths, reason: config.state.name);
        } else {
          expect(wtWidths.every((w) => w == config.sliceFrameWidth), isTrue);
          expect(ntWidths.every((w) => w == config.sliceFrameWidth), isTrue);
        }

        expect(config.layoutFrameWidth, wtMeta['frameWidth']);
      }
    });

    test('frame width sums match stripWidth in layout', () {
      final animations = layout['animations'] as Map<String, dynamic>;
      for (final entry in animations.entries) {
        final meta = entry.value as Map<String, dynamic>;
        final widths = (meta['frameWidths'] as List).cast<int>();
        expect(widths.reduce((a, b) => a + b), meta['stripWidth']);
        expect(widths.length, meta['frames']);
      }
    });
  });
}
