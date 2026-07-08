import 'package:flutter/material.dart';

import '../models/comfort_reply.dart';

class DailyAffirmationCard extends StatelessWidget {
  const DailyAffirmationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE1BEE7)),
      ),
      child: Row(
        children: [
          const Text('🌿', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              DailyAffirmation.today(),
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Colors.brown.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
