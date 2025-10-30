import 'package:flutter/material.dart';

class ProgressTracker extends StatelessWidget {
  final double percent; // 0.0 - 1.0
  final String message;

  const ProgressTracker({super.key, required this.percent, required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: percent,
          minHeight: 12,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${(percent * 100).toInt()}% complete', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(message, style: const TextStyle(color: Colors.grey)),
          ],
        )
      ],
    );
  }
}
