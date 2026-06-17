import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/app_models.dart';
import '../../providers/app_state.dart';
import '../products/products_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.nextStepVisible) const _NextStepCard(),
          const _BalanceCard(),
          _DateSelector(onCards: () => _showHomeCards(context)),
          const _SummaryCard(),
          const _QuickActions(),
          const _MealsSection(),
          if (state.cardEnabled('water')) const _WaterTracker(),
          if (state.cardEnabled('activity')) const _ActivityTracker(),
          if (state.cardEnabled('body')) const _BodyTracker(),
        ],
      ),
    );
  }
}

class _NextStepCard extends StatelessWidget {
  const _NextStepCard();
  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: GlassCard(
        gradient: const LinearGradient(colors: [Color(0xFF101B34), Color(0xFF072A35)]),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Icon(Icons.directions_run, color: AppColors.ink2)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('SONRAKI ADIM', style: TextStyle(color: AppColors.cyan, fontWeight: FontWeight.w900, letterSpacing: 3)),
                const SizedBox(height: 8),
                Text('Bir aktivite kaydı ekle', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                Text('Kısa bir yürüyüş bile günlük hedef ekranında daha fazla esneklik gösterir.', style: Theme.of(context).textTheme.bodyLarge),
              ]),
            ),
            Column(children: [
              IconButton(onPressed: state.hideNextStep, icon: const Icon(Icons.close)),
              const SizedBox(height: 48),
              IconButton.filled(onPressed: state.addActivity, icon: const Icon(Icons.add), style: IconButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.ink)),
            ]),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(radius: 26, backgroundColor: Color(0xFF17283C), child: Icon(Icons.lightbulb_outline, color: AppColors.cyan)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('BUGÜNÜN DENGESİ', style: TextStyle(color: AppColors.cyan, fontWeight: FontWeight.w900, letterSpacing: 3)),
              const SizedBox(height: 8),
              Text('Bugünün dengesi', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              Text(state.balanceAdvice, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.chevron_right), label: const Text('Daha hafif öğün fikirleri')),
            ]),
          ),
        ],
      ),
    );
  }
}

class _DateSelector extends StatelessWidget {
  const _DateSelector({required this.onCards});
  final VoidCallback onCards;
  @override
  Widget build(BuildContext context) {
    const days = [('PZT', '15'), ('SAL', '16'), ('BUGÜN', '17'), ('PER', '18'), ('CUM', '19')];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 14),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.calendar_month), label: const Text('Haziran 2026', overflow: TextOverflow.ellipsis))),
            const SizedBox(width: 8),
            SizedBox(width: 48, height: 48, child: IconButton.filledTonal(onPressed: onCards, icon: const Icon(Icons.checklist))),
            const SizedBox(width: 6),
            SizedBox(width: 48, height: 48, child: IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.room_service))),
          ]),
        ),
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final selected = i == 2;
              return Container(
                width: 86,
                decoration: BoxDecoration(color: selected ? Colors.white : AppColors.panel, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.line)),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(days[i].$1, style: TextStyle(color: selected ? AppColors.ink : AppColors.muted, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(days[i].$2, style: TextStyle(color: selected ? AppColors.ink : AppColors.text, fontSize: 28, fontWeight: FontWeight.w900)),
                ]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final macros = state.macros;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionTitle('Özet'),
      GlassCard(
        child: Column(children: [
          OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.speed), label: Text('Hedefim: ${state.profile.calorieTarget} kcal')),
          const SizedBox(height: 20),
          HalfGauge(value: state.totalCalories / state.profile.calorieTarget, center: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${state.displayedRemainingCalories} kcal', style: Theme.of(context).textTheme.headlineLarge),
            Text(state.remainingCalories < 0 ? 'Aşıldı' : 'Kalan', style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w900)),
          ])),
          const Divider(color: AppColors.line),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _MacroRing('PROTEİN', '${macros.protein}/${state.profile.proteinTarget}g', macros.protein / state.profile.proteinTarget, AppColors.green, alert: macros.protein > state.profile.proteinTarget),
            _MacroRing('KARBONHİDRAT', '${macros.carbs}/${state.profile.carbsTarget}g', macros.carbs / state.profile.carbsTarget, AppColors.blue, alert: macros.carbs > state.profile.carbsTarget),
            _MacroRing('YAĞ', '${macros.fat}/${state.profile.fatTarget}g', macros.fat / state.profile.fatTarget, AppColors.purple, alert: macros.fat > state.profile.fatTarget),
          ]),
        ]),
      ),
    ]);
  }
}

class _MacroRing extends StatelessWidget {
  const _MacroRing(this.label, this.value, this.progress, this.color, {this.alert = false});
  final String label;
  final String value;
  final double progress;
  final Color color;
  final bool alert;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        ProgressRing(value: progress, color: color, size: 78, stroke: 9, child: Text(value, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, color: alert ? AppColors.orange : AppColors.text, fontSize: 12))),
        const SizedBox(height: 8),
        Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w900, fontSize: 11)),
      ]),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();
  @override
  Widget build(BuildContext context) {
    final actions = [(Icons.mic, 'Ses'), (Icons.qr_code_scanner, 'Barkod'), (Icons.camera_alt, 'Foto'), (Icons.favorite, 'Favori')];
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Wrap(alignment: WrapAlignment.spaceAround, runSpacing: 12, spacing: 10, children: [
          for (final item in actions)
            SizedBox(width: 68, child: Column(children: [
              Container(width: 62, height: 62, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Icon(item.$1, color: AppColors.ink2)),
              const SizedBox(height: 6),
              Text(item.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w800)),
            ])),
        ]),
      ),
    );
  }
}

class _MealsSection extends StatelessWidget {
  const _MealsSection();
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle('Öğünlerim', action: 'Ne Yesem?', onAction: () {}),
      for (var i = 0; i < state.meals.length; i++) _MealCard(meal: state.meals[i], index: i),
    ]);
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal, required this.index});
  final Meal meal;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        onTap: () => _showMealDetail(context, meal),
        child: Column(children: [
          Row(children: [
            CircleAvatar(radius: 32, backgroundColor: Colors.white, child: Text(meal.icon, style: const TextStyle(fontSize: 26))),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(meal.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge),
              Text('${meal.calories} / ${meal.targetCalories} kcal', style: const TextStyle(color: AppColors.muted, fontSize: 18, fontWeight: FontWeight.w900)),
            ])),
            IconButton.filled(onPressed: () => _showMealOptions(context, index), icon: const Icon(Icons.add), style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.cyan)),
          ]),
          const SizedBox(height: 14),
          for (final item in meal.items.take(2))
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.ink2, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
              child: Row(children: [
                const CircleAvatar(backgroundColor: Colors.white, child: Text('🥣')),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                  Text('🔥 ${item.calories} kcal', style: Theme.of(context).textTheme.bodyMedium),
                ])),
              ]),
            ),
        ]),
      ),
    );
  }
}

class _WaterTracker extends StatelessWidget {
  const _WaterTracker();
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionTitle('Su takipçisi'),
      GlassCard(
        child: Column(children: [
          Row(children: [
            const Icon(Icons.water_drop, color: AppColors.cyan, size: 36),
            const SizedBox(width: 12),
            Expanded(child: _MetricRows(rows: [('Günlük Su Hedefim', '${state.profile.waterTargetMl} ml'), ('Aktivite Bonusu', '+0 ml'), ('Toplam', '${state.profile.waterTargetMl} ml')])),
          ]),
          const SizedBox(height: 20),
          ProgressRing(value: state.waterProgress, color: AppColors.blue, size: 140, stroke: 16, child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${state.waterLeft}', style: Theme.of(context).textTheme.headlineMedium),
            const Text('KALAN', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w900)),
          ])),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: PrimaryButton(label: 'BARDAK\n250 ML', icon: Icons.local_drink, onPressed: () => state.addWater(250))),
            const SizedBox(width: 12),
            Expanded(child: PrimaryButton(label: 'ŞİŞE\n500 ML', icon: Icons.water, onPressed: () => state.addWater(500))),
          ]),
          TextButton(onPressed: state.resetWater, child: const Text('Sıfırla')),
          Text('Tahmindir; iklim/sağlık koşullarına göre değişir.', style: Theme.of(context).textTheme.bodyMedium),
        ]),
      ),
    ]);
  }
}

class _MetricRows extends StatelessWidget {
  const _MetricRows({required this.rows});
  final List<(String, String)> rows;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF162449), borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Expanded(child: Text(row.$1, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFC7D4F4)))),
              Text(row.$2, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
            ]),
          ),
      ]),
    );
  }
}

class _ActivityTracker extends StatelessWidget {
  const _ActivityTracker();
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle('Aktiviteler', action: 'Favoriler', onAction: () {}),
      GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        DropdownButtonFormField<String>(
          initialValue: state.activityName,
          dropdownColor: AppColors.panel,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.directions_run), labelText: 'Aktivite seç'),
          items: ['Yürüyüş', 'Koşu', 'Bisiklet', 'Ev egzersizi', 'Futbol', 'Fitness', 'Merdiven çıkma'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (value) => value == null ? null : state.setActivityName(value),
        ),
        const SizedBox(height: 18),
        const Text('SÜRE (DK)', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w900, letterSpacing: 2)),
        const SizedBox(height: 8),
        CounterInput(value: '${state.activityMinutes}', onMinus: () => state.changeActivityMinutes(-5), onPlus: () => state.changeActivityMinutes(5)),
        const SizedBox(height: 18),
        const Text('YOĞUNLUK', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w900, letterSpacing: 2)),
        const SizedBox(height: 8),
        SegmentedControl(values: const ['DÜŞÜK', 'ORTA', 'YÜKSEK'], selected: state.intensity, onChanged: state.setIntensity),
        const SizedBox(height: 16),
        PrimaryButton(label: 'AKTİVİTE EKLE', icon: Icons.add, onPressed: state.addActivity),
      ])),
    ]);
  }
}

class _BodyTracker extends StatelessWidget {
  const _BodyTracker();
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle('Vücut Değerleri', action: 'Fazlası', onAction: () {}),
      GlassCard(child: Column(children: [
        const Icon(Icons.monitor_weight, size: 44),
        Text('Kilo', style: Theme.of(context).textTheme.headlineMedium),
        Text('Hedef: ${state.profile.targetWeightKg.toStringAsFixed(1)} kg', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 14),
        CounterInput(value: state.profile.weightKg.toStringAsFixed(1), suffix: ' kg', onMinus: () => state.changeWeight(-.1), onPlus: () => state.changeWeight(.1)),
      ])),
    ]);
  }
}

void _showMealDetail(BuildContext context, Meal meal) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(meal.name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        for (final item in meal.items) ListTile(title: Text(item.name), subtitle: Text('${item.calories} kcal • P ${item.protein}g • K ${item.carbs}g • Y ${item.fat}g')),
      ]),
    ),
  );
}

void _showMealOptions(BuildContext context, int mealIndex) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Yemek ekle', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.edit),
          title: const Text('Elle ekle'),
          onTap: () {
            Navigator.pop(sheetContext);
            _showFoodSheet(context, mealIndex);
          },
        ),
        ListTile(
          leading: const Icon(Icons.qr_code_scanner),
          title: const Text('Barkod tara veya fotoğrafla tahmin et'),
          subtitle: const Text('Ürünler ekranındaki gerçek backend akışı açılır.'),
          onTap: () {
            Navigator.pop(sheetContext);
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const Scaffold(body: AppBackground(child: Column(children: [AppHeader(compact: true), Expanded(child: ProductsScreen())])))));
          },
        ),
        ListTile(
          leading: const Icon(Icons.favorite),
          title: const Text('Favorilerden ekle'),
          onTap: () {
            Navigator.pop(sheetContext);
            _showFavoritePicker(context, mealIndex);
          },
        ),
        ListTile(
          leading: const Icon(Icons.auto_awesome),
          title: const Text("AI'dan öner"),
          subtitle: const Text('Kalan kalori ve makrolara göre kısa öneri.'),
          onTap: () {
            Navigator.pop(sheetContext);
            _showAiMealIdea(context);
          },
        ),
      ]),
    ),
  );
}

void _showFavoritePicker(BuildContext context, int mealIndex) {
  final favorites = context.read<AppState>().favorites;
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Favoriler', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        if (favorites.isEmpty)
          const EmptyPanel('Henüz favori ürün yok.', icon: Icons.favorite_border)
        else
          for (final item in favorites)
            ListTile(
              title: Text(item.name),
              subtitle: Text('${item.calories} kcal • P ${item.protein}g • K ${item.carbs}g • Y ${item.fat}g'),
              onTap: () {
                context.read<AppState>().addFood(mealIndex, FoodItem(item.name, item.calories, item.protein, item.carbs, item.fat, source: 'favorite'));
                Navigator.pop(sheetContext);
              },
            ),
      ]),
    ),
  );
}

void _showAiMealIdea(BuildContext context) {
  final state = context.read<AppState>();
  final macro = state.macros;
  final text = state.remainingCalories < 300
      ? 'Kalan kalorin az. Yoğurt, salatalık veya küçük bir proteinli ara öğün daha uygun olabilir.'
      : macro.protein < state.profile.proteinTarget
          ? 'Protein açığın var. Tavuklu salata, yumurtalı tost veya yoğurtlu bakliyat tabağı iyi bir seçenek.'
          : 'Dengeli bir tabak kur: yarısı sebze, çeyreği protein, çeyreği ölçülü karbonhidrat.';
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Öğün önerisi', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(text, style: Theme.of(context).textTheme.bodyLarge),
      ]),
    ),
  );
}

void _showFoodSheet(BuildContext context, int mealIndex) {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final cal = TextEditingController();
  final protein = TextEditingController();
  final carbs = TextEditingController();
  final fat = TextEditingController();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20),
      child: Form(
        key: form,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Yemek ekle', style: Theme.of(context).textTheme.headlineMedium),
          for (final item in [('Yemek adı', name), ('Kalori', cal), ('Protein', protein), ('Karbonhidrat', carbs), ('Yağ', fat)])
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: TextFormField(controller: item.$2, keyboardType: item.$1 == 'Yemek adı' ? TextInputType.text : TextInputType.number, decoration: InputDecoration(labelText: item.$1), validator: (v) => v == null || v.trim().isEmpty ? 'Bu alan gerekli' : null),
            ),
          const SizedBox(height: 16),
          PrimaryButton(label: 'KAYDET', icon: Icons.save, onPressed: () {
            if (!form.currentState!.validate()) return;
            context.read<AppState>().addFood(mealIndex, FoodItem(name.text, int.parse(cal.text), int.parse(protein.text), int.parse(carbs.text), int.parse(fat.text)));
            Navigator.pop(sheetContext);
          }),
        ]),
      ),
    ),
  );
}

void _showHomeCards(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.panel2,
    showDragHandle: true,
    builder: (sheetContext) => Consumer<AppState>(builder: (_, state, _) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Anasayfa Kartları', style: Theme.of(context).textTheme.headlineMedium)),
            IconButton(onPressed: () => Navigator.pop(sheetContext), icon: const Icon(Icons.close)),
          ]),
          Text('Anasayfada görmek istediklerini seç.', style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 14),
          for (final card in state.homeCards)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: card.enabled ? AppColors.green : AppColors.line)),
                tileColor: card.enabled ? AppColors.green.withValues(alpha: .1) : AppColors.panel,
                leading: Icon(card.enabled ? Icons.check_circle : Icons.circle_outlined, color: card.enabled ? AppColors.green : AppColors.muted),
                title: Text(card.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                onTap: () => state.toggleHomeCard(card),
              ),
            ),
          PrimaryButton(label: 'TAMAM', light: true, icon: Icons.check, onPressed: () async {
            await state.saveHomeCards();
            if (sheetContext.mounted) Navigator.pop(sheetContext);
          }),
        ]),
      );
    }),
  );
}
