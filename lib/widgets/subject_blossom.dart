import 'package:flutter/material.dart';
import '../models/app_data.dart';
import '../theme/app_theme.dart';

class SubjectBlossom extends StatelessWidget {
  final String subject;

  const SubjectBlossom({
    super.key,
    required this.subject,
  });

  @override
  Widget build(BuildContext context) {
    final xp = AppData.instance.getSubjectXP(subject);

    String flower;

    if (xp < 25) {
      flower = '🌱';
    } else if (xp < 75) {
      flower = '🌿';
    } else if (xp < 150) {
      flower = '🌷';
    } else {
      flower = '🌸';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: Text(
            flower,
            key: ValueKey(flower),
            style: const TextStyle(fontSize: 34),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subject,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: FlourishColors.plum,
          ),
        ),
      ],
    );
  }
}