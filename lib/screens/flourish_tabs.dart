
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/flourish_store.dart';
import 'diagnostic_quiz_screen.dart';
import 'knowledge_map_screen.dart';
import 'mastery_report_screen.dart';
import 'study_planner_screen.dart';
import 'review_queue_screen.dart';
import 'material_diagnostic_screen.dart';
import 'package:open_filex/open_filex.dart';
import '../widgets/flourish_garden_scene.dart';

const Color cream = Color(0xFFFFF1DE);
const Color ink = Color(0xFF543829);
const Color sage = Color(0xFF8DAF91);
const Color lavender = Color(0xFFF0DDE9);
const Color peach = Color(0xFFF7D7C2);
const Color paleGreen = Color(0xFFDCEAD5);

const List<String> subjects = [
  'Physics',
  'Mathematics',
  'Computer Science',
  'Chemistry',
  'Biology',
  'English',
  'History',
  'Languages',
  'Other',
];

// =====================================================
// MAIN FIVE-TAB NAVIGATION
// =====================================================

class FlourishTabs extends StatefulWidget {
  const FlourishTabs({super.key});

  @override
  State<FlourishTabs> createState() => _FlourishTabsState();
}

class _FlourishTabsState extends State<FlourishTabs> {
  int selected = 0;

  @override
  void initState() {
    super.initState();
    FlourishStore.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(
        onNavigate: (index) {
          setState(() => selected = index);
        },
      ),
      const LearnTab(),
      const FocusTab(),
      const GardenTab(),
      const ProgressTab(),
    ];

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(child: IndexedStack(index: selected, children: pages)),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: Color(0xFFFFF4E5), border: Border(top: BorderSide(color: Color(0xFFAB8169), width: 1.3))),
        child: NavigationBar(
          height: 73, selectedIndex: selected,
          backgroundColor: const Color(0xFFFFF4E5), indicatorColor: const Color(0xFFE4C7AF),
          labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ink)),
          onDestinationSelected: (index) => setState(() => selected = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Learn'),
            NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer), label: 'Focus'),
            NavigationDestination(icon: Icon(Icons.local_florist_outlined), selectedIcon: Icon(Icons.local_florist), label: 'Garden'),
            NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Progress'),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// SHARED UI COMPONENTS
// =====================================================

Widget panel({required Widget child, Color color = Colors.white}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFCDAA8D), width: 1.15),
    ),
    child: child,
  );
}

Widget heading(String title) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
    ),
  );
}

Widget pageFrame(String title, List<Widget> children) {
  return ListView(
    padding: const EdgeInsets.fromLTRB(17, 18, 17, 32),
    children: [
      Text(title.replaceAll(' 🌷','').replaceAll(' ✨','').replaceAll(' 🌸','').replaceAll(' 📈','').replaceAll(' 🌱',''),
        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, fontFamily: 'Georgia', color: ink)),
      const SizedBox(height: 22),
      ...children,
    ],
  );
}

Widget action(String title, String subtitle, IconData icon, VoidCallback onTap, {Color color = lavender}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD5B69A)),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: ink, size: 21)),
            const SizedBox(width: 13),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: ink))),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF91A499), size: 22),
          ]),
        ),
      ),
    ),
  );
}

Widget metric(String value, String label) {
  return Column(
    children: [
      Text(
        value,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: ink,
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: ink),
      ),
    ],
  );
}

void openScreen(BuildContext context, Widget screen) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => screen),
  );
}

// =====================================================
// TAB 1 — HOME
// =====================================================

class HomeTab extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomeTab({super.key, required this.onNavigate});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: FlourishStore.instance, builder: (context, _) {
    final store = FlourishStore.instance;
    return ListView(padding: const EdgeInsets.fromLTRB(14, 12, 14, 28), children: [
      Row(children: [const Expanded(child: Text('Flourish', style: TextStyle(fontFamily: 'Georgia', fontSize: 33, fontWeight: FontWeight.bold, color: ink))), _coinPill(store.coins),
        IconButton(onPressed: () => openScreen(context, const StudyPlannerScreen()), icon: const Icon(Icons.settings_outlined, color: ink))]),
      const SizedBox(height: 9),
      ClipRRect(borderRadius: BorderRadius.circular(20), child: SizedBox(height: 315, child: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/images/storybook/home_garden.jpg', fit: BoxFit.cover),
        Positioned(bottom: 12, left: 12, child: _paperTag('My garden')),
      ]))),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.symmetric(vertical: 17), decoration: BoxDecoration(color: const Color(0xFFFFF8EA), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFCCAB91))),
        child: Row(children: [Expanded(child: _homeMetric('${store.sessions}', 'Focus\nsessions', Icons.spa_outlined)),
          const SizedBox(height: 43, child: VerticalDivider(color: Color(0xFFD9BEA4))),
          Expanded(child: _homeMetric('${store.materials.length}', 'Materials\nsaved', Icons.menu_book_outlined)),
          const SizedBox(height: 43, child: VerticalDivider(color: Color(0xFFD9BEA4))),
          Expanded(child: _homeMetric('${store.growth.values.where((v) => v > 0).length}', 'Plants\ngrowing', Icons.local_florist_outlined))])),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: _homeAction(context, 'Diagnostic', Icons.assignment_outlined, const Color(0xFFF4CDD0), () => openScreen(context, const MaterialDiagnosticScreen()))),
        const SizedBox(width: 7),
        Expanded(child: _homeAction(context, 'Learn', Icons.auto_stories_outlined, const Color(0xFFCCE7E8), () => onNavigate(1))),
        const SizedBox(width: 7),
        Expanded(child: _homeAction(context, 'Focus', Icons.timer_outlined, const Color(0xFFF3C4B0), () => onNavigate(2))),
        const SizedBox(width: 7),
        Expanded(child: _homeAction(context, 'Garden', Icons.local_florist_outlined, const Color(0xFFF4DDA1), () => onNavigate(3))),
      ]),
      const SizedBox(height: 13),
      Row(children: [Expanded(child: action('Study plan', '', Icons.event_note_outlined, () => openScreen(context, const StudyPlannerScreen()), color: paleGreen)),
        const SizedBox(width: 8), Expanded(child: action('Review', '', Icons.refresh_outlined, () => openScreen(context, const ReviewQueueScreen()), color: lavender))]),
    ]);
  });
}
Widget _coinPill(int coins) => Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: const Color(0xFFFFE7AD), border: Border.all(color: const Color(0xFFC8954B)), borderRadius: BorderRadius.circular(25)), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.monetization_on, color: Color(0xFFC58A2C), size: 19), const SizedBox(width: 5), Text('$coins', style: const TextStyle(fontWeight: FontWeight.bold, color: ink))]));
Widget _paperTag(String label) => Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), decoration: BoxDecoration(color: const Color(0xFFFFF3D9), border: Border.all(color: const Color(0xFFB88D6B)), borderRadius: BorderRadius.circular(12)), child: Text(label, style: const TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: ink)));
Widget _homeMetric(String value, String label, IconData icon) => Column(children: [Icon(icon, size: 22, color: const Color(0xFF668E6C)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontFamily: 'Georgia', fontSize: 24, fontWeight: FontWeight.bold, color: ink)), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: ink))]);
Widget _homeAction(BuildContext context, String label, IconData icon, Color color, VoidCallback tap) => Material(color: color, borderRadius: BorderRadius.circular(13), child: InkWell(onTap: tap, borderRadius: BorderRadius.circular(13), child: Container(height: 90, decoration: BoxDecoration(border: Border.all(color: const Color(0xFFB7896C), width: 1.2), borderRadius: BorderRadius.circular(13)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: ink, size: 32), const SizedBox(height: 7), Text(label, style: const TextStyle(fontFamily: 'Georgia', fontSize: 12, fontWeight: FontWeight.bold, color: ink))]))));

// =====================================================
// TAB 2 — LEARN
// =====================================================

class LearnTab extends StatelessWidget {
  const LearnTab({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(15, 13, 15, 30), children: [
    Row(children: [const Expanded(child: Text('Learn', style: TextStyle(fontFamily: 'Georgia', fontSize: 31, fontWeight: FontWeight.bold, color: ink))), _coinPill(FlourishStore.instance.coins)]),
    const SizedBox(height: 10),
    ClipRRect(borderRadius: BorderRadius.circular(19), child: Image.asset('assets/images/storybook/learn_room.jpg', height: 145, width: double.infinity, fit: BoxFit.cover)),
    const SizedBox(height: 13),
    const Text('Subjects', style: TextStyle(fontFamily: 'Georgia', fontSize: 23, fontWeight: FontWeight.bold, color: ink)),
    const SizedBox(height: 8),
    for (final entry in <(String, IconData, Color)>[
      ('Biology', Icons.eco_outlined, Color(0xFFD6E8CE)), ('Chemistry', Icons.science_outlined, Color(0xFFEED9E9)),
      ('Mathematics', Icons.calculate_outlined, Color(0xFFD7E9F1)), ('English', Icons.menu_book_outlined, Color(0xFFFFDFAD)),
      ('History', Icons.account_balance_outlined, Color(0xFFF2D5BE)), ('Physics', Icons.bolt_outlined, Color(0xFFE0D8F1)),
      ('Computer Science', Icons.computer_outlined, Color(0xFFD2E6DE)), ('Languages', Icons.language_outlined, Color(0xFFF3D9D5)),
    ]) Padding(padding: const EdgeInsets.only(bottom: 8), child: Material(color: const Color(0xFFFFF8EC), borderRadius: BorderRadius.circular(14), child: InkWell(onTap: () => openScreen(context, const MaterialDiagnosticScreen()), borderRadius: BorderRadius.circular(14), child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFD5B79A))), child: Row(children: [Container(width: 47, height: 47, decoration: BoxDecoration(color: entry.$3, borderRadius: BorderRadius.circular(11)), child: Icon(entry.$2, color: ink, size: 26)), const SizedBox(width: 12), Expanded(child: Text(entry.$1, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: ink))), const Icon(Icons.chevron_right, color: ink)]))))),
    const SizedBox(height: 13),
    const Text('Pathwise', style: TextStyle(fontFamily: 'Georgia', fontSize: 23, fontWeight: FontWeight.bold, color: ink)),
    action('My Materials', '', Icons.folder_outlined, () => openScreen(context, const SmartResourceLibraryScreen()), color: paleGreen),
    action('Diagnostic from My Materials', '', Icons.fact_check_outlined, () => openScreen(context, const MaterialDiagnosticScreen()), color: peach),
    action('Knowledge Gap Detective', '', Icons.psychology_outlined, () => openScreen(context, const DiagnosticQuizScreen()), color: lavender),
    action('Learning Path', '', Icons.route_outlined, () => openScreen(context, const KnowledgeMapScreen()), color: paleGreen),
    action('Mastery Report', '', Icons.insights_outlined, () => openScreen(context, const MasteryReportScreen()), color: peach),
    action('Review Queue', '', Icons.replay_outlined, () => openScreen(context, const ReviewQueueScreen()), color: lavender),
    action('Study Planner', '', Icons.calendar_month_outlined, () => openScreen(context, const StudyPlannerScreen()), color: paleGreen),
  ]);
}

class FocusTab extends StatefulWidget {
  const FocusTab({super.key});

  @override
  State<FocusTab> createState() => _FocusTabState();
}

class _FocusTabState extends State<FocusTab> {
  Timer? timer;

  int selectedMinutes = 25;
  int remaining = 25 * 60;

  bool running = false;
  String subject = 'Physics';

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void start() {
    if (running || remaining == 0) return;

    setState(() => running = true);

    timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (remaining > 0) {
          setState(() => remaining--);
        }

        if (remaining == 0) {
          timer.cancel();
          setState(() => running = false);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Session complete. Save time.',
              ),
            ),
          );
        }
      },
    );
  }

  void pause() {
    timer?.cancel();
    setState(() => running = false);
  }

  void reset() {
    timer?.cancel();

    setState(() {
      running = false;
      remaining = selectedMinutes * 60;
    });
  }

  Future<void> complete() async {
    if (running) pause();

    final elapsed = selectedMinutes * 60 - remaining;
    final credited = elapsed ~/ 60;

    if (credited < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Study for at least one full minute '
            'before saving.',
          ),
        ),
      );
      return;
    }

    await FlourishStore.instance.finishSession(
      subject,
      credited,
    );

    if (!mounted) return;

    reset();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved $credited minutes.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (remaining ~/ 60)
        .toString()
        .padLeft(2, '0');

    final seconds = (remaining % 60)
        .toString()
        .padLeft(2, '0');

    return pageFrame('Focus', [
      ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/images/storybook/focus_room.jpg', height: 185, width: double.infinity, fit: BoxFit.cover)),
      const SizedBox(height: 14),

      panel(
        color: const Color(0xFFFFF7E8),
        child: Column(
          children: [
            const Text(
              'Focus timer',
              style: TextStyle(
                fontSize: 20,
                color: ink,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              '$minutes:$seconds',
              style: const TextStyle(
                fontSize: 62, fontFamily: 'Georgia',
                fontWeight: FontWeight.bold,
                color: ink,
              ),
            ),

            const SizedBox(height: 20),

            Wrap(
              spacing: 8,
              children: [
                for (final duration in [15, 25, 45])
                  ChoiceChip(
                    label: Text('$duration min'),
                    selected: selectedMinutes == duration,
                    onSelected: running
                        ? null
                        : (_) {
                            setState(() {
                              selectedMinutes = duration;
                              remaining = duration * 60;
                            });
                          },
                  ),
              ],
            ),

            const SizedBox(height: 16),

            DropdownButton<String>(
              value: subject,
              items: subjects.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: running
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => subject = value);
                      }
                    },
            ),

            const SizedBox(height: 20),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: running ? pause : start,
                  icon: Icon(
                    running
                        ? Icons.pause
                        : Icons.play_arrow,
                  ),
                  label: Text(
                    running ? 'Pause' : 'Start',
                  ),
                ),

                OutlinedButton(
                  onPressed: reset,
                  child: const Text('Reset'),
                ),

                OutlinedButton(
                  onPressed: complete,
                  child: const Text('Save study time'),
                ),
              ],
            ),
          ],
        ),
      ),

      const SizedBox(height: 24),

      panel(color: peach, child: const Text('Each completed study minute earns one Flower Coin and one growth point.', style: TextStyle(color: ink))),
    ]);
  }
}

// =====================================================
// TAB 4 — GARDEN
// =====================================================

class GardenTab extends StatelessWidget {
  const GardenTab({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: FlourishStore.instance,
    builder: (context, _) {
      final store = FlourishStore.instance;
      return ListView(padding: const EdgeInsets.fromLTRB(14, 16, 14, 32), children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 7), child: Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Garden', style: TextStyle(fontSize: 29, color: ink, fontWeight: FontWeight.w700)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9), decoration: BoxDecoration(color: const Color(0xFFFFF8E9), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFE9D6B1))),
            child: Row(children: [const Icon(Icons.monetization_on_rounded, color: Color(0xFFE6A83D), size: 22), const SizedBox(width: 5), Text('${store.coins}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))])),
        ])),
        const SizedBox(height: 13),
        ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset('assets/images/storybook/garden_banner.jpg', height: 130, width: double.infinity, fit: BoxFit.cover)),
        const SizedBox(height: 10),
        FlourishGardenScene(
          growth: store.growth,
          decorations: store.decorations.toList(),
          onPlantTap: (subject) => _showPlant(context, subject, store),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StorybookShopScreen())), icon: const Icon(Icons.storefront_outlined), label: const Text('Shop'), style: FilledButton.styleFrom(backgroundColor: const Color(0xFF739460), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15)))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton.icon(onPressed: () => _showInventory(context, store), icon: const Icon(Icons.auto_awesome_outlined), label: const Text('Items'), style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF526E4E), side: const BorderSide(color: Color(0xFF9DAE8A)), padding: const EdgeInsets.symmetric(vertical: 15)))),
        ]),
        const SizedBox(height: 22),
        heading('Plants'),
        for (final subject in subjects) _subjectCard(context, subject, store),
      ]);
    },
  );

  Widget _gardenHotspot(BuildContext context, String subject, FlourishStore store, double width, double height) =>
    SizedBox(width: width, height: height, child: Material(color: Colors.transparent, child: InkWell(onTap: () => _showPlant(context, subject, store), splashColor: Colors.white24, borderRadius: BorderRadius.circular(65))));

  void _showPlant(BuildContext context, String subject, FlourishStore store) {
    final points = store.growth[subject] ?? 0;
    final stage = (points ~/ 60).clamp(0, 3);
    final slug = subject == 'Computer Science' ? 'computer_science' : subject.toLowerCase();
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: const Color(0xFFFFFAF0), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))), builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(25), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text('$subject Garden', style: const TextStyle(fontFamily: 'Georgia', fontSize: 27, color: Color(0xFF2B4C3D))),
      const SizedBox(height: 10),
      _plantArt(subject, slug, stage, 145),
      const SizedBox(height: 14),
      Text('Growth stage ${stage + 1} of 4 • $points points', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF50674C))),
      const SizedBox(height: 12),
      ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: stage == 3 ? 1 : (points % 60) / 60, minHeight: 10, backgroundColor: const Color(0xFFE9E7D9), color: const Color(0xFF9EBF76))),
      const SizedBox(height: 14),
      const Text('Earn growth through Focus sessions.', textAlign: TextAlign.center),
      const SizedBox(height: 15),
    ]))));
  }

  Widget _subjectCard(BuildContext context, String subject, FlourishStore store) {
    final points = store.growth[subject] ?? 0;
    final stage = (points ~/ 60).clamp(0, 3);
    final slug = subject == 'Computer Science' ? 'computer_science' : subject.toLowerCase();
    return Padding(padding: const EdgeInsets.only(bottom: 11), child: Material(color: const Color(0xFFFFFAF2), borderRadius: BorderRadius.circular(22), child: InkWell(borderRadius: BorderRadius.circular(22), onTap: () => _showPlant(context, subject, store), child: Padding(padding: const EdgeInsets.all(13), child: Row(children: [
      _plantArt(subject, slug, stage, 68),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(subject, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF385341))),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: stage == 3 ? 1 : (points % 60) / 60, color: const Color(0xFF9BBE79), backgroundColor: const Color(0xFFE7E9D9), minHeight: 7),
        const SizedBox(height: 5),
        Text('$points growth points · Stage ${stage + 1}', style: const TextStyle(fontSize: 11, color: Color(0xFF7D8570))),
      ])),
      const Icon(Icons.chevron_right, color: Color(0xFF809D7A)),
    ])))));
  }

  Widget _plantArt(String subject, String slug, int stage, double size) {
    if (const ['Physics','Mathematics','Computer Science'].contains(subject)) {
      return Image.asset('assets/images/garden/${slug}_stage_$stage.png', width:size,height:size,fit:BoxFit.contain);
    }
    final icons = <String,IconData>{'Chemistry':Icons.science_outlined,'Biology':Icons.eco_outlined,'English':Icons.menu_book_outlined,'History':Icons.account_balance_outlined,'Languages':Icons.language_outlined,'Other':Icons.auto_awesome_outlined};
    return Image.asset('assets/images/garden/physics_stage_$stage.png', width:size,height:size,fit:BoxFit.contain);
  }

  void _showInventory(BuildContext context, FlourishStore store) => showModalBottomSheet(context: context, backgroundColor: const Color(0xFFFFFAF0), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))), builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('My Decorations', style: TextStyle(fontFamily: 'Georgia', fontSize: 27, color: Color(0xFF2B4C3D))),
    const SizedBox(height: 15),
    if (store.decorations.isEmpty) const Text('Your collection is empty. Visit the Garden Shop to unlock your first decoration.'),
    for (final item in store.decorations) Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [const Icon(Icons.check_circle_outline, color: Color(0xFF799A69)), const SizedBox(width: 9), Text(item)])),
    const SizedBox(height: 20),
  ]))));
}

class StorybookShopScreen extends StatelessWidget {
  const StorybookShopScreen({super.key});
  static const items = <(String, String, int)>[
    ('Butterfly', 'shop_arch.jpg', 25),
    ('Garden bench', 'shop_bench.jpg', 45),
    ('Little pond', 'shop_pond.jpg', 70),
    ('Lanterns', 'shop_lanterns.jpg', 90),
  ];
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: FlourishStore.instance, builder: (context, _) {
    final store = FlourishStore.instance;
    return Scaffold(backgroundColor: cream, appBar: AppBar(backgroundColor: cream, title: const Text('Garden Shop', style: TextStyle(fontFamily: 'Georgia', color: Color(0xFF294B3B))), actions: [Padding(padding: const EdgeInsets.only(right: 20), child: Center(child: Text('✦ ${store.coins}', style: const TextStyle(fontSize: 17, color: Color(0xFF87652D), fontWeight: FontWeight.bold))))]),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const SizedBox(height: 4),
        const SizedBox(height: 18),
        GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: items.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .77, crossAxisSpacing: 12, mainAxisSpacing: 12), itemBuilder: (context, i) {
          final item = items[i];final owned = store.decorations.contains(item.$1);
          return Material(color: const Color(0xFFFFFDF8), borderRadius: BorderRadius.circular(23), child: InkWell(borderRadius: BorderRadius.circular(23), onTap: owned ? null : () async {
            final success = await store.buyDecoration(item.$1, item.$3);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? '${item.$1} added' : 'Not enough coins')));
          }, child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(borderRadius: BorderRadius.circular(23), border: Border.all(color: const Color(0xFFEADDC9))), child: Column(children: [
            Expanded(child: Container(
              width: double.infinity,
              decoration: BoxDecoration(color: i.isEven ? paleGreen : lavender, borderRadius: BorderRadius.circular(15)),
              child: Icon(
                item.$1.contains('pond') || item.$1.contains('Pond') ? Icons.water_outlined :
                item.$1.contains('bench') || item.$1.contains('Bench') ? Icons.chair_outlined :
                item.$1.contains('Lantern') ? Icons.light_outlined :
                item.$1.contains('Butterfly') ? Icons.flutter_dash_outlined : Icons.local_florist_outlined,
                color: const Color(0xFF7E9F89), size: 48,
              ),
            )),
            const SizedBox(height: 8),
            Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF3E5441))),
            const SizedBox(height: 5),
            Text(owned ? 'Owned ✓' : '✦ ${item.$3} coins', style: TextStyle(fontSize: 12, color: owned ? const Color(0xFF6E9A60) : const Color(0xFF9A752E))),
          ]))));
        }),
      ]));
  });
}

// =====================================================
// TAB 5 — PROGRESS
// =====================================================

class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: FlourishStore.instance,
      builder: (context, _) {
        final store = FlourishStore.instance;

        return pageFrame('Progress', [
          ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset('assets/images/storybook/progress_banner.jpg', height: 118, width: double.infinity, fit: BoxFit.cover)),
          const SizedBox(height: 14),
          panel(
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceAround,
              children: [
                metric('${store.minutes}', 'Minutes'),
                metric('${store.sessions}', 'Sessions'),
                metric('${store.coins}', 'Coins'),
              ],
            ),
          ),

          const SizedBox(height: 26),
          heading('Subjects'),

          for (final entry in store.growth.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: panel(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),

                    const SizedBox(height: 10),

                    LinearProgressIndicator(
                      value: (entry.value % 60) / 60,
                      color: sage,
                      backgroundColor: lavender,
                      minHeight: 10,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${entry.value} minutes invested',
                      style: const TextStyle(color: ink),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),
          heading('Materials'),

          panel(
            child: Text(
              '${store.materials.length} resources '
              'in your personal library',
              style: const TextStyle(color: ink),
            ),
          ),

          const SizedBox(height: 20),

          action(
            'Pathwise Mastery Report',
            'View your diagnostic performance',
            Icons.insights_outlined,
            () => openScreen(
              context,
              const MasteryReportScreen(),
            ),
          ),
        ]);
      },
    );
  }
}

// =====================================================
// SMART RESOURCE LIBRARY
// =====================================================

class SmartResourceLibraryScreen extends StatefulWidget {
  final String? initialSubject;

  const SmartResourceLibraryScreen({
    super.key,
    this.initialSubject,
  });

  @override
  State<SmartResourceLibraryScreen> createState() =>
      _SmartResourceLibraryScreenState();
}

class _SmartResourceLibraryScreenState
    extends State<SmartResourceLibraryScreen> {
  late String subject;
  String search = '';

  static const curated = [
    (
      'Khan Academy Physics',
      'Physics',
      'https://www.khanacademy.org/science/physics',
    ),
    (
      'OpenStax Physics',
      'Physics',
      'https://openstax.org/subjects/science',
    ),
    (
      'Khan Academy Mathematics',
      'Mathematics',
      'https://www.khanacademy.org/math',
    ),
    (
      'Desmos Graphing Calculator',
      'Mathematics',
      'https://www.desmos.com/calculator',
    ),
    (
      'CS50 Introduction to Computer Science',
      'Computer Science',
      'https://cs50.harvard.edu/x/',
    ),
    (
      'freeCodeCamp',
      'Computer Science',
      'https://www.freecodecamp.org/',
    ),
  ];

  @override
  void initState() {
    super.initState();
    subject = widget.initialSubject ?? 'All';
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> openUrl(String value) async {
    final uri = Uri.tryParse(value);

    if (uri == null ||
        !['http', 'https'].contains(uri.scheme)) {
      showMessage('Invalid link.');
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        showMessage('Could not open this link.');
      }
    } catch (_) {
      showMessage('Could not open this link.');
    }
  }

  // ===================================================
  // SAVE A CUSTOM ONLINE RESOURCE
  // ===================================================

  Future<void> addLink() async {
    final titleController = TextEditingController();
    final urlController = TextEditingController();

    String selectedSubject = 'Physics';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Save an online resource'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Resource title',
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: urlController,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'https://...',
                      ),
                    ),

                    const SizedBox(height: 12),

                    DropdownButton<String>(
                      value: selectedSubject,
                      isExpanded: true,
                      items: subjects.map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedSubject = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),

                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    final title = titleController.text.trim();
    final uri = Uri.tryParse(urlController.text.trim());

    if (saved == true) {
      if (title.isEmpty ||
          uri == null ||
          !['http', 'https'].contains(uri.scheme) ||
          uri.host.isEmpty) {
        showMessage('Enter a title and valid URL.');
      } else {
        await FlourishStore.instance.addMaterial(
          SavedMaterial(
            id: DateTime.now()
                .microsecondsSinceEpoch
                .toString(),
            title: title,
            subject: selectedSubject,
            kind: 'link',
            value: uri.toString(),
          ),
        );

        showMessage('Resource saved to My Library!');
      }
    }

    // Dispose after the dialog transition has finished.
    await Future<void>.delayed(
      const Duration(milliseconds: 300),
    );

    titleController.dispose();
    urlController.dispose();
  }

  // ===================================================
  // UPLOAD PDF, TXT, OR MARKDOWN
  // ===================================================


Future<void> uploadFile() async {
  try {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'txt', 'md'],
    );

    if (files.isEmpty) return;

    final pickedFile = files.first;
    final sourcePath = pickedFile.path;

    if (sourcePath == null) {
      showMessage('This file could not be accessed.');
      return;
    }

    final sourceFile = File(sourcePath);

    if (!await sourceFile.exists()) {
      showMessage('Selected file is unavailable.');
      return;
    }

    final appDirectory =
        await getApplicationDocumentsDirectory();

    final folder = Directory(
      '${appDirectory.path}/flourish_materials',
    );

    await folder.create(recursive: true);

    final extension =
        pickedFile.extension?.toLowerCase() ?? 'txt';

    final id =
        DateTime.now().microsecondsSinceEpoch.toString();

    final savedFile = File(
      '${folder.path}/$id.$extension',
    );

    await sourceFile.copy(savedFile.path);

    await FlourishStore.instance.addMaterial(
      SavedMaterial(
        id: id,
        title: pickedFile.name,
        subject: subject == 'All' ? 'Physics' : subject,
        kind: 'file',
        value: savedFile.path,
      ),
    );

    showMessage('File saved to My Library!');
  } catch (error) {
    showMessage('Upload failed: $error');
  }
}


  // ===================================================
  // OPEN SAVED MATERIALS
  // ===================================================


Future<void> openMaterial(SavedMaterial material) async {
  if (material.kind == 'link') {
    await openUrl(material.value);
    return;
  }

  final file = File(material.value);

  if (!await file.exists()) {
    showMessage('This file is no longer available.');
    return;
  }

  try {
    final result = await OpenFilex.open(file.path);

    if (result.type != ResultType.done) {
      showMessage(
        'Could not open this file: ${result.message}',
      );
    }
  } catch (error) {
    showMessage('Unable to open file: $error');
  }
}



  // ===================================================
  // LIBRARY INTERFACE
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: FlourishStore.instance,
      builder: (context, _) {
        final store = FlourishStore.instance;

        final filteredMaterials = store.materials.where(
          (material) {
            final subjectMatches = subject == 'All' ||
                material.subject == subject;

            final searchMatches = material.title
                .toLowerCase()
                .contains(search.toLowerCase());

            return subjectMatches && searchMatches;
          },
        ).toList();

        final filteredResources = curated.where(
          (resource) {
            final subjectMatches = subject == 'All' ||
                resource.$2 == subject;

            final searchMatches = resource.$1
                .toLowerCase()
                .contains(search.toLowerCase());

            return subjectMatches && searchMatches;
          },
        ).toList();

        return Scaffold(
          backgroundColor: cream,
          appBar: AppBar(
            backgroundColor: cream,
            foregroundColor: ink,
            title: const Text('Smart Resource Library'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              panel(
                color: lavender,
                child: const Text(
                  'Explore educational websites, '
                  'save useful links, and upload '
                  'your own PDFs and notes.',
                  style: TextStyle(
                    color: ink,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                decoration: InputDecoration(
                  hintText: 'Search learning resources',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  setState(() => search = value);
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: subject,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                ),
                items: ['All', ...subjects].map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => subject = value);
                  }
                },
              ),

              const SizedBox(height: 20),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: addLink,
                    icon: const Icon(Icons.link),
                    label: const Text('Add a link'),
                  ),

                  OutlinedButton.icon(
                    onPressed: uploadFile,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload PDF or notes'),
                  ),
                ],
              ),

              const SizedBox(height: 28),
              heading('Explore online'),

              if (filteredResources.isEmpty)
                panel(
                  child: const Text(
                    'No matching online resources.',
                  ),
                ),

              for (final resource in filteredResources)
                action(
                  resource.$1,
                  resource.$2,
                  Icons.open_in_new,
                  () => openUrl(resource.$3),
                  color: paleGreen,
                ),

              const SizedBox(height: 20),
              heading('My Library'),

              if (filteredMaterials.isEmpty)
                panel(
                  child: const Text(
                    'No saved materials yet. '
                    'Add a link or upload a file!',
                    style: TextStyle(color: ink),
                  ),
                ),

              for (final material in filteredMaterials)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: panel(
                    child: Row(
                      children: [
                        Icon(
                          material.kind == 'link'
                              ? Icons.link
                              : Icons.insert_drive_file_outlined,
                          color: ink,
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: InkWell(
                            onTap: () => openMaterial(material),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  material.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: ink,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  '${material.subject} • '
                                  '${material.kind}',
                                  style: const TextStyle(
                                    color: ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        IconButton(
                          tooltip: 'Remove from library',
                          onPressed: () {
                            store.removeMaterial(material.id);
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              const Text(
                'Uploaded files are stored locally '
                'on this device. PDF preview, document '
                'analysis, and AI-generated study '
                'materials are not yet implemented.',
                style: TextStyle(
                  color: ink,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
