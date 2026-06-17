import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../screens/settings/settings_screen.dart';
import '../theme/app_theme.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ink2, AppColors.ink, Color(0xFF081827)],
        ),
      ),
      child: child,
    );
  }
}

class AppHeader extends StatelessWidget {
  const AppHeader({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Material(
      color: AppColors.ink2.withValues(alpha: .96),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, compact ? 12 : 18, 18, compact ? 12 : 18),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: AppColors.ink2),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: Text(
                  state.profile.name.isEmpty ? 'NOVA FIT' : state.profile.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4, color: AppColors.muted),
                ),
              ),
              Flexible(
                flex: 4,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text('NOVA FIT', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2.2))),
                        SizedBox(width: 5),
                        Icon(Icons.workspace_premium, size: 18),
                      ],
                    ),
                    if (!compact)
                      Text('♕ ${state.profile.plan.toUpperCase()}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                  ],
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: IconButton.filledTonal(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _SettingsRoute())),
                    icon: const Icon(Icons.settings),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsRoute extends StatelessWidget {
  const _SettingsRoute();
  @override
  Widget build(BuildContext context) => const SettingsScreen();
}

class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.padding, this.gradient, this.onTap});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Gradient? gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient ?? LinearGradient(colors: [AppColors.panel.withValues(alpha: .92), AppColors.panel2.withValues(alpha: .88)]),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.line),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 24, offset: const Offset(0, 14))],
        ),
        child: child,
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 24, 2, 12),
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.headlineMedium)),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!, style: const TextStyle(color: AppColors.green, fontSize: 16))),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.light = false});
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.add),
      label: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
      style: FilledButton.styleFrom(
        backgroundColor: light ? Colors.white : AppColors.cyan,
        foregroundColor: AppColors.ink,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .4),
      ),
    );
  }
}

class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, required this.color, this.size = 118, this.stroke = 12, this.child});
  final double value;
  final Color color;
  final double size;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(value: 1, strokeWidth: stroke, color: AppColors.line),
          CircularProgressIndicator(value: value.clamp(0, 1), strokeWidth: stroke, strokeCap: StrokeCap.round, color: color),
          Center(child: child),
        ],
      ),
    );
  }
}

class HalfGauge extends StatelessWidget {
  const HalfGauge({super.key, required this.value, required this.center});
  final double value;
  final Widget center;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GaugePainter(value.clamp(0, 1)),
      child: SizedBox(height: 140, width: 240, child: Center(child: Padding(padding: const EdgeInsets.only(top: 36), child: center))),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value);
  final double value;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(20, 20, size.width - 40, size.height * 1.5);
    final base = Paint()..style = PaintingStyle.stroke..strokeWidth = 18..strokeCap = StrokeCap.butt..color = AppColors.line;
    final fill = Paint()..style = PaintingStyle.stroke..strokeWidth = 18..strokeCap = StrokeCap.butt..shader = const LinearGradient(colors: [AppColors.orange, Color(0xFFFFB24A)]).createShader(rect);
    canvas.drawArc(rect, math.pi, math.pi, false, base);
    canvas.drawArc(rect, math.pi, math.pi * value, false, fill);
  }
  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) => oldDelegate.value != value;
}

class SegmentedControl extends StatelessWidget {
  const SegmentedControl({super.key, required this.values, required this.selected, required this.onChanged});
  final List<String> values;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
      child: Row(
        children: values.map((value) {
          final active = value == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(color: active ? AppColors.orange : Colors.transparent, borderRadius: BorderRadius.circular(18)),
                child: Text(value, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, color: active ? Colors.white : AppColors.muted)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CounterInput extends StatelessWidget {
  const CounterInput({super.key, required this.value, required this.onMinus, required this.onPlus, this.suffix = ''});
  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      decoration: BoxDecoration(color: AppColors.ink2, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line, width: 2)),
      child: Row(
        children: [
          IconButton(onPressed: onMinus, icon: const Icon(Icons.remove)),
          Expanded(child: Center(child: Text('$value$suffix', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)))),
          IconButton(onPressed: onPlus, icon: const Icon(Icons.add)),
        ],
      ),
    );
  }
}

class LineChartCard extends StatelessWidget {
  const LineChartCard({super.key, required this.title, required this.icon, required this.color, required this.values});
  final String title;
  final IconData icon;
  final Color color;
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final maxY = values.fold<double>(1, math.max);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, color: color), const SizedBox(width: 12), Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge))]),
          const SizedBox(height: 22),
          SizedBox(
            height: 190,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxY == 0 ? 1 : maxY * 1.12,
                gridData: FlGridData(drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: AppColors.line, strokeWidth: 1, dashArray: [5, 6])),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 1, getTitlesWidget: (value, _) {
                    const days = ['Cum', 'Cmt', 'Paz', 'Pzt', 'Sal', 'Çar'];
                    final index = value.toInt();
                    return Text(index >= 0 && index < days.length ? days[index] : '', style: const TextStyle(color: AppColors.muted, fontSize: 11));
                  })),
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(touchTooltipData: LineTouchTooltipData(getTooltipColor: (_) => AppColors.panel)),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: color,
                    barWidth: 4,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(show: true, color: color.withValues(alpha: .12)),
                    spots: [for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i])],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel(this.text, {super.key, this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Icon(icon ?? Icons.info_outline, color: AppColors.muted),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
