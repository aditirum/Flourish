import 'package:flutter/material.dart';

import '../models/app_data.dart';
import '../theme/app_theme.dart';
import '../widgets/subject_blossom.dart';
import '../widgets/growing_tree.dart';
import 'flower_shop_screen.dart';
import 'garden_inventory_screen.dart';
import '../widgets/garden_decorations.dart';

class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppData.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: FlourishColors.ivory,
          appBar: AppBar(
            title: const Text(
              'My Little Garden 🌷',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: FlourishColors.ivory,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: FlourishColors.sageGreen,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Your knowledge is blooming! 🌳',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: FlourishColors.plum,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 390,
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Central growing tree
                              Positioned(
                                top: 95,
                                left: 0,
                                right: 0,
                                child: GrowingTree(
                                  xp: AppData.instance.plantXP,
                                ),
                              ),

                              // Subject blossoms around the tree
                              ...AppData.instance.subjects
                                  .take(6)
                                  .toList()
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                    final index = entry.key;
                                    final subject = entry.value;

                                    final positions = [
                                      const Alignment(-0.95, -0.85),
                                      const Alignment(0.95, -0.85),
                                      const Alignment(-0.95, -0.10),
                                      const Alignment(0.95, -0.10),
                                      const Alignment(-0.85, 0.75),
                                      const Alignment(0.85, 0.75),
                                    ];

                                    return Align(
                                      alignment: positions[index],
                                      child: SizedBox(
                                        width: 85,
                                        child: SubjectBlossom(subject: subject),
                                      ),
                                    );
                                  }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        const GardenDecorations(),

                        const SizedBox(height: 16),
                        Text(
                          'Level ${AppData.instance.plantLevel}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: FlourishColors.plum,
                          ),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: (AppData.instance.plantXP % 100) / 100,
                          backgroundColor: Colors.white,
                          color: const Color(0xFF8FB99B),
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${AppData.instance.plantXP % 100} / 100 XP',
                          style: const TextStyle(color: FlourishColors.plum),
                        ),
                        const SizedBox(height: 16),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: FlourishColors.butterYellow,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🪙', style: TextStyle(fontSize: 26)),
                              const SizedBox(width: 10),
                              Text(
                                '${AppData.instance.flowerCoins} Flower Coins',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: FlourishColors.plum,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Your Subject Branches',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: FlourishColors.plum,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...AppData.instance.subjects.map(
                    (subject) => _subjectCard(subject),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FlowerShopScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.local_florist_outlined),
                      label: const Text('VISIT FLOWER SHOP'),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const GardenInventoryScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: const Text('MY DECORATIONS'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _subjectCard(String subject) {
    final xp = AppData.instance.getSubjectXP(subject);
    final growth = AppData.instance.getSubjectGrowth(subject);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🌸', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  subject,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: FlourishColors.plum,
                  ),
                ),
              ),
              Text(
                '$xp XP',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: FlourishColors.plum,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: growth,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: FlourishColors.ivory,
            color: FlourishColors.lavender,
          ),
          const SizedBox(height: 8),
          Text(
            '${(growth * 100).round()}% toward next growth milestone',
            style: const TextStyle(fontSize: 12, color: FlourishColors.plum),
          ),
        ],
      ),
    );
  }
}
