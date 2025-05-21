import 'package:flutter/material.dart';

class CampaignProgressBar extends StatelessWidget {
  final int total;
  final int completed;

  const CampaignProgressBar({
    Key? key,
    required this.total,
    required this.completed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      children: [
        LinearProgressIndicator(
          value: percentage,
          minHeight: 10,
        ),
        const SizedBox(height: 8),
        Text('${(percentage * 100).toStringAsFixed(0)}% Completed'),
      ],
    );
  }
}