import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/app_models.dart';
import '../../providers/app_state.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final macros = state.macros;
    final loggedMeals = state.meals.where((meal) => meal.items.isNotEmpty).length;
    final walkedMinutes = state.activities.where((item) => item.name == 'Yürüyüş').fold<int>(0, (sum, item) => sum + item.minutes);
    final hasWeightToday = state.weights.any((item) {
      final now = DateTime.now();
      return item.date.year == now.year && item.date.month == now.month && item.date.day == now.day;
    });

    final challenges = [
      Challenge('Bugün 2 litre su iç', '💧', (state.waterMl / 2000).clamp(0, 1), done: state.waterMl >= 2000),
      Challenge('20 dakika yürüyüş yap', '🏃', (walkedMinutes / 20).clamp(0, 1), done: walkedMinutes >= 20),
      Challenge("Protein hedefinin %80'ine ulaş", '🍗', (macros.protein / (state.profile.proteinTarget * .8)).clamp(0, 1), done: macros.protein >= state.profile.proteinTarget * .8),
      Challenge('3 öğün kaydet', '🥗', (loggedMeals / 3).clamp(0, 1), done: loggedMeals >= 3),
      Challenge('Kilo kaydı ekle', '⚖', hasWeightToday ? 1 : 0, done: hasWeightToday),
    ];
    final badges = [
      ('Su Ustası', Icons.water_drop, state.waterMl < state.profile.waterTargetMl),
      ('Yürüyüş Başlangıcı', Icons.directions_walk, walkedMinutes < 20),
      ('Protein Takipçisi', Icons.egg_alt, macros.protein < state.profile.proteinTarget * .8),
      ('Dengeli Tabak', Icons.dinner_dining, loggedMeals < 3),
      ('7 Günlük Seri', Icons.local_fire_department, true),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GlassCard(
          gradient: const LinearGradient(colors: [Color(0xFF101B34), Color(0xFF06291E)]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Meydan Okumalar', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 14),
            Text('Haftalık seri', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(children: List.generate(7, (i) => Expanded(child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 46,
              decoration: BoxDecoration(color: i < 1 ? AppColors.green : AppColors.panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: AppColors.line)),
              child: Center(child: Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w900, color: i < 1 ? AppColors.ink : AppColors.muted))),
            )))),
          ]),
        ),
        const SectionTitle('Günlük görevler'),
        for (final item in challenges)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Text(item.icon, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: item.progress, color: item.done ? AppColors.green : AppColors.cyan, backgroundColor: AppColors.line, minHeight: 8, borderRadius: BorderRadius.circular(8)),
                ])),
                Icon(item.done ? Icons.check_circle : Icons.radio_button_unchecked, color: item.done ? AppColors.green : AppColors.muted),
              ]),
            ),
          ),
        const SectionTitle('Rozetler'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: badges.map((badge) => GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(badge.$3 ? Icons.lock : badge.$2, color: badge.$3 ? AppColors.muted : AppColors.orange, size: 34),
              const SizedBox(height: 10),
              Text(badge.$1, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            ]),
          )).toList(),
        ),
      ]),
    );
  }
}
