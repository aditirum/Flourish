
import 'package:flutter/material.dart';

import 'study_screen.dart';
import 'progress_screen.dart';
import 'garden_screen.dart';
import 'pathwise_dashboard_screen.dart';

// =====================================================
// FLOURISH HOME SCREEN
// =====================================================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color background = Color(0xFFF7F8F3);
  static const Color dark = Color(0xFF253128);
  static const Color muted = Color(0xFF68736B);
  static const Color sage = Color(0xFFDCEBD8);
  static const Color deepGreen = Color(0xFF4F7D55);
  static const Color lavender = Color(0xFFEAE1F4);
  static const Color purple = Color(0xFF78618E);

  void _openStudy(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const StudyScreen(),
      ),
    );
  }

  void _openPathwise(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PathwiseDashboardScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        foregroundColor: dark,
        title: const Text(
          'Flourish',
          style: TextStyle(
            color: dark,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =========================================
              // GREETING
              // =========================================

              const Text(
                'Good morning 👋',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Ready to grow today?',
                style: TextStyle(
                  fontSize: 16,
                  color: muted,
                ),
              ),

              const SizedBox(height: 28),

              // =========================================
              // YOUR PLANT
              // =========================================

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: sage,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    const Text(
                      '🌱',
                      style: TextStyle(fontSize: 70),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Your Plant',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Level 1 • 0 XP',
                      style: TextStyle(
                        fontSize: 14,
                        color: muted,
                      ),
                    ),

                    const SizedBox(height: 18),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: const LinearProgressIndicator(
                        value: 0.15,
                        minHeight: 8,
                        backgroundColor: Colors.white,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(
                          deepGreen,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '15% to Level 2',
                        style: TextStyle(
                          fontSize: 12,
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // =========================================
              // PATHWISE FEATURE
              // =========================================

              const Text(
                'Your Learning Companion',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 14),

              Material(
                color: lavender,
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  onTap: () => _openPathwise(context),
                  borderRadius: BorderRadius.circular(24),
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.auto_awesome_rounded,
                                color: purple,
                                size: 30,
                              ),
                            ),

                            const SizedBox(width: 14),

                            const Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pathwise',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight:
                                          FontWeight.bold,
                                      color: Color(0xFF51465F),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Learn smarter, grow stronger',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF827889),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: purple,
                              size: 17,
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'Discover knowledge gaps, explore '
                          'your personalized learning path, '
                          'and track your understanding.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF51465F),
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 18),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Explore Pathwise',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: purple,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: purple,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // =========================================
              // TODAY'S PROGRESS
              // =========================================

              const Text(
                "Today's Progress",
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 14),

              const Row(
                children: [
                  Expanded(
                    child: _ProgressCard(
                      value: '0',
                      label: 'Minutes',
                    ),
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: _ProgressCard(
                      value: '0%',
                      label: 'Accuracy',
                    ),
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: _ProgressCard(
                      value: '0',
                      label: 'Sessions',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // =========================================
              // TODAY'S FOCUS
              // =========================================

              const Text(
                "Today's Focus",
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFE3E7E1),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: sage,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        '⚡',
                        style: TextStyle(fontSize: 28),
                      ),
                    ),

                    const SizedBox(width: 16),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Physics',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: dark,
                            ),
                          ),

                          SizedBox(height: 4),

                          Text(
                            'Forces',
                            style: TextStyle(
                              fontSize: 14,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: muted,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // =========================================
              // START STUDY SESSION
              // =========================================

              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () => _openStudy(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: deepGreen,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'START STUDY SESSION',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // =========================================
      // BOTTOM NAVIGATION
      // =========================================

      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        backgroundColor: const Color(0xFFFFFBF5),
        indicatorColor: const Color(0xFFF8DCE6),

        onDestinationSelected: (index) {
          if (index == 1) {
            _openStudy(context);
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const GardenScreen(),
              ),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProgressScreen(),
              ),
            );
          }
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Study',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_florist_outlined),
            selectedIcon: Icon(Icons.local_florist),
            label: 'Garden',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PROGRESS CARD
// =====================================================

class _ProgressCard extends StatelessWidget {
  final String value;
  final String label;

  const _ProgressCard({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE3E7E1),
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF253128),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF68736B),
            ),
          ),
        ],
      ),
    );
  }
}
