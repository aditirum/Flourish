import 'package:flutter/material.dart';
import '../models/app_data.dart';

class GardenDecorations extends StatelessWidget {
  const GardenDecorations({super.key});

  static const Map<String, String> itemEmojis = {
    'Tulip': '🌷',
    'Sunflower': '🌻',
    'Rose': '🌹',
    'Daisy': '🌼',
    'Flower Pot': '🪴',
    'Butterfly': '🦋',
  };

  @override
  Widget build(BuildContext context) {
    final decorations = <String>[];

    AppData.instance.placedDecorations.forEach((name, quantity) {
      for (int i = 0; i < quantity; i++) {
        decorations.add(itemEmojis[name] ?? '🌸');
      }
    });

    if (decorations.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'Your garden is waiting for flowers! 🌷',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: decorations.map((emoji) {
        return Text(
          emoji,
          style: const TextStyle(fontSize: 38),
        );
      }).toList(),
    );
  }
}