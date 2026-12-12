import 'package:flutter/material.dart';
import '../models/app_data.dart';
import '../theme/app_theme.dart';

class FlowerShopScreen extends StatelessWidget {
  const FlowerShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppData.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: FlourishColors.ivory,
          appBar: AppBar(
            title: const Text('Flower Shop 🌷'),
            backgroundColor: FlourishColors.ivory,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: FlourishColors.butterYellow,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        '🪙',
                        style: TextStyle(fontSize: 32),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${AppData.instance.flowerCoins} Flower Coins',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: FlourishColors.plum,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Flowers & Decorations',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: FlourishColors.plum,
                  ),
                ),

                const SizedBox(height: 16),

_shopItem(context, '🌷', 'Tulip', 20),
_shopItem(context, '🌻', 'Sunflower', 35),
_shopItem(context, '🌹', 'Rose', 50),
_shopItem(context, '🌼', 'Daisy', 15),
_shopItem(context, '🪴', 'Flower Pot', 40),
_shopItem(context, '🦋', 'Butterfly', 60),
              ],
            ),
          ),
        );
      },
    );
  }

Widget _shopItem(
  BuildContext context,
  String emoji,
  String name,
  int price,
) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 38),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: FlourishColors.plum,
                  ),
                ),
                Text(
                  '$price Flower Coins',
                  style: const TextStyle(
                    color: FlourishColors.plum,
                  ),
                ),
                const SizedBox(height: 4),

Text(
  'Owned: ${AppData.instance.ownedQuantity(name)}',
  style: const TextStyle(
    fontSize: 13,
    color: FlourishColors.plum,
  ),
),
              ],
            ),
          ),
ElevatedButton(
  onPressed: () {
    final success = AppData.instance.purchaseItem(name, price);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'You purchased a $name! 🌸'
              : 'Not enough Flower Coins!',
        ),
      ),
    );
  },
  child: const Text('BUY'),
),
        ],
      ),
    );
  }
}