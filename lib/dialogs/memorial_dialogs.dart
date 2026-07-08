import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/messenger_corgi.dart';
import '../models/healing_milestone.dart';
import '../services/pet_controller.dart';

Future<void> showMemorialDayDialog(BuildContext context, PetController controller) {
  final isMemorial = controller.isMemorialDay;
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(isMemorial ? '🕯️ 기일' : '🎂 생일'),
      content: Text(
        isMemorial
            ? '오늘은 ${controller.petName}의 기일이에요.\n조용히 마음을 전하는 시간을 가져보세요.'
            : '오늘은 ${controller.petName}의 생일이에요.\n함께했던 따뜻한 날을 떠올려보세요.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('닫기'),
        ),
      ],
    ),
  );
}

Future<void> showMilestoneCelebrationDialog(
  BuildContext context,
  PetController controller,
  HealingMilestone milestone,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('${milestone.icon} ${milestone.title}'),
      content: Text(milestone.description),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('감사해요'),
        ),
      ],
    ),
  );
}

Future<void> showComfortReplyDialog(
  BuildContext context, {
  required String petName,
  required String reply,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('${MessengerCorgi.name}이 전해요 — $petName'),
      content: Text(reply, style: const TextStyle(height: 1.5)),
      actions: [
        TextButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: reply));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('답장이 복사됐어요')),
            );
          },
          child: const Text('복사'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('고마워'),
        ),
      ],
    ),
  );
}
