import 'package:flutter/material.dart';

class StatsSection extends StatelessWidget {
  final int total;
  final int active;
  final int completed;

  const StatsSection({
    super.key,
    required this.total,
    required this.active,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _StatChip(label: 'Всього', value: total),
          _StatChip(label: 'Активні', value: active),
          _StatChip(label: 'Виконані', value: completed),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;

  const _StatChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label: $value'),
    );
  }
}