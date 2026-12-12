import 'package:flutter/material.dart';
import '../models/app_data.dart';
import '../theme/app_theme.dart';

class GardenInventoryScreen extends StatelessWidget {
  const GardenInventoryScreen({super.key});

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
    return AnimatedBuilder(
      animation: AppData.instance,
      builder: (context, _) {
        final inventory = AppData.instance.inventory;

        return Scaffold(
          backgroundColor: FlourishColors.ivory,
          appBar: AppBar(
            title: const Text('My Decorations 🌸'),
            backgroundColor: FlourishColors.ivory,
          ),
          body: inventory.isEmpty
              ? const Center(
                  child: Text(
                    'Your inventory is empty!\nVisit the Flower Shop 🌷',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: inventory.entries.map((entry) {
                    final name = entry.key;
                    final owned = entry.value;
                    final placed =
                        AppData.instance.placedQuantity(name);
                    final available = owned - placed;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text(
                                  itemEmojis[name] ?? '🌸',
                                  style: const TextStyle(fontSize: 36),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Owned: $owned  •  Placed: $placed',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: placed > 0
                                        ? () {
                                            AppData.instance
                                                .removeDecoration(name);
                                          }
                                        : null,
                                    child: const Text('REMOVE'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: available > 0
                                        ? () {
                                            AppData.instance
                                                .placeDecoration(name);
                                          }
                                        : null,
                                    child: const Text('PLACE'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        );
      },
    );
  }
}