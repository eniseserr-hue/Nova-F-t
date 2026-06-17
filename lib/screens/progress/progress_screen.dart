import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../providers/app_state.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String filter = 'Hafta';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final remainingKg = (state.profile.weightKg - state.profile.targetWeightKg).abs();
    final startGap = state.weights.isEmpty ? remainingKg : (state.weights.first.kg - state.profile.targetWeightKg).abs().clamp(1, 300);
    final progress = (1 - (remainingKg / startGap)).clamp(0, 1).toDouble();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
      child: Column(
        children: [
          GlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.track_changes, size: 34),
                const SizedBox(width: 12),
                Expanded(child: Text('Hedef İlerlemesi', style: Theme.of(context).textTheme.headlineMedium)),
              ]),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: _StatBox(label: 'KALAN', value: '${remainingKg.toStringAsFixed(1)} kg')),
                const SizedBox(width: 12),
                const Expanded(child: _StatBox(label: 'TAHMİNİ SÜRE', value: '85 gün')),
              ]),
              const SizedBox(height: 18),
              LinearProgressIndicator(value: progress, minHeight: 12, borderRadius: BorderRadius.circular(20), color: AppColors.cyan, backgroundColor: AppColors.line),
            ]),
          ),
          const SizedBox(height: 18),
          GlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Kilo', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: CounterInput(value: state.profile.weightKg.toStringAsFixed(1), suffix: ' kg', onMinus: () => state.changeWeight(-.1), onPlus: () => state.changeWeight(.1))),
                const SizedBox(width: 12),
                SizedBox(width: 118, child: PrimaryButton(label: 'Kaydet', icon: Icons.save, light: true, onPressed: state.saveWeight)),
              ]),
              const SizedBox(height: 16),
              EmptyPanel(state.weights.length < 2 ? 'Birkaç kilo kaydından sonra trendin burada daha net görünür.' : 'Son kayıt: ${state.weights.last.kg.toStringAsFixed(1)} kg'),
              const SizedBox(height: 14),
              if (state.weights.isEmpty)
                Text('Henüz kilo kaydı yok.', style: Theme.of(context).textTheme.bodyLarge)
              else
                ...state.weights.reversed.take(5).map((item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.monitor_weight),
                  title: Text('${item.kg.toStringAsFixed(1)} kg'),
                  subtitle: Text('${item.date.day}.${item.date.month}.${item.date.year}'),
                )),
            ]),
          ),
          const SizedBox(height: 18),
          SegmentedControl(values: const ['Hafta', 'Ay', '3 Aylık', 'Yıl'], selected: filter, onChanged: (v) => setState(() => filter = v)),
          const SizedBox(height: 18),
          if (!state.hasEnoughProgressData)
            const EmptyPanel('Henüz yeterli veri yok. Birkaç kayıt ekledikten sonra grafiğin burada görünecek.', icon: Icons.insights)
          else ...[
            LineChartCard(title: 'Kalori Geçmişi (kcal)', icon: Icons.local_fire_department, color: AppColors.orange, values: state.metricSeries('calories')),
            const SizedBox(height: 18),
            LineChartCard(title: 'Su Tüketim Geçmişi (ml)', icon: Icons.water_drop, color: AppColors.cyan, values: state.metricSeries('water')),
            const SizedBox(height: 18),
            LineChartCard(title: 'Aktivite Geçmişi (kcal)', icon: Icons.directions_run, color: AppColors.green, values: state.metricSeries('activity')),
            const SizedBox(height: 18),
            LineChartCard(title: 'Protein Alımı (g)', icon: Icons.egg_alt, color: AppColors.green, values: state.metricSeries('protein')),
            const SizedBox(height: 18),
            LineChartCard(title: 'Karb Alımı (g)', icon: Icons.rice_bowl, color: AppColors.blue, values: state.metricSeries('carbs')),
            const SizedBox(height: 18),
            LineChartCard(title: 'Yağ Alımı (g)', icon: Icons.opacity, color: AppColors.purple, values: state.metricSeries('fat')),
          ],
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF1A273A), borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(value, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.headlineMedium),
      ]),
    );
  }
}
