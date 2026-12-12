import 'package:flutter/material.dart';

class GrowingTree extends StatelessWidget {
  final int xp;

  const GrowingTree({
    super.key,
    required this.xp,
  });

  @override
  Widget build(BuildContext context) {
    String treeEmoji;
    String growthStage;

    if (xp < 25) {
      treeEmoji = '🌱';
      growthStage = 'Seedling';
    } else if (xp < 75) {
      treeEmoji = '🌿';
      growthStage = 'Growing Sprout';
    } else if (xp < 150) {
      treeEmoji = '🌳';
      growthStage = 'Young Tree';
    } else {
      treeEmoji = '🌸';
      growthStage = 'Blooming Tree';
    }

    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          transitionBuilder: (child, animation) {
            return ScaleTransition(
              scale: animation,
              child: child,
            );
          },
          child: Text(
            treeEmoji,
            key: ValueKey(treeEmoji),
            style: const TextStyle(fontSize: 100),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          growthStage,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF51465F),
          ),
        ),
      ],
    );
  }
}