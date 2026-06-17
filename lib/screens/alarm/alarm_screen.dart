import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/app_models.dart';
import '../../providers/app_state.dart';

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: AppBackground(
        child: Column(children: [
          const AppHeader(compact: true),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  IconButton.filledTonal(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Alarm / Uyandırma', style: Theme.of(context).textTheme.headlineMedium)),
                  IconButton.filled(onPressed: () => _showAlarmEditor(context), icon: const Icon(Icons.add)),
                ]),
                const SizedBox(height: 12),
                const EmptyPanel('Exact alarm ve kilit ekranı davranışı cihaz markası, pil optimizasyonu ve Android izinlerine göre değişebilir.', icon: Icons.info_outline),
                const SizedBox(height: 18),
                if (state.alarms.isEmpty)
                  const EmptyPanel('Henüz alarm yok. Sağ üstten yeni alarm oluşturabilirsin.', icon: Icons.alarm)
                else
                  for (final alarm in state.alarms)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(children: [
                          const Icon(Icons.alarm, size: 34, color: AppColors.cyan),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(alarm.timeLabel, style: Theme.of(context).textTheme.headlineMedium),
                            Text(alarm.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                            Text(_daysLabel(alarm.days), style: Theme.of(context).textTheme.bodyMedium),
                          ])),
                          Switch(value: alarm.enabled, onChanged: (value) {
                            alarm.enabled = value;
                            context.read<AppState>().updateAlarm(alarm);
                          }),
                          IconButton(onPressed: () => _showAlarmEditor(context, alarm: alarm), icon: const Icon(Icons.edit)),
                        ]),
                      ),
                    ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

void _showAlarmEditor(BuildContext context, {AlarmSchedule? alarm}) {
  final label = TextEditingController(text: alarm?.label ?? 'Sabah alarmı');
  var selectedTime = TimeOfDay(hour: alarm?.hour ?? 8, minute: alarm?.minute ?? 0);
  final days = <int>{...(alarm?.days ?? <int>[1, 2, 3, 4, 5])};
  var snooze = alarm?.snoozeMinutes ?? 10;
  var vibration = alarm?.vibration ?? true;
  var enabled = alarm?.enabled ?? true;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(builder: (context, setModalState) {
      return Padding(
        padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(alarm == null ? 'Alarm oluştur' : 'Alarmı düzenle', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          TextField(controller: label, decoration: const InputDecoration(labelText: 'Alarm adı')),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showTimePicker(context: context, initialTime: selectedTime);
              if (picked != null) setModalState(() => selectedTime = picked);
            },
            icon: const Icon(Icons.schedule),
            label: Text('${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}'),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final item in const [(1, 'Pzt'), (2, 'Sal'), (3, 'Çar'), (4, 'Per'), (5, 'Cum'), (6, 'Cmt'), (7, 'Paz')])
              FilterChip(
                label: Text(item.$2),
                selected: days.contains(item.$1),
                onSelected: (selected) => setModalState(() => selected ? days.add(item.$1) : days.remove(item.$1)),
              ),
          ]),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: snooze,
            dropdownColor: AppColors.panel,
            decoration: const InputDecoration(labelText: 'Erteleme'),
            items: const [5, 10, 15].map((value) => DropdownMenuItem(value: value, child: Text('$value dakika'))).toList(),
            onChanged: (value) => setModalState(() => snooze = value ?? 10),
          ),
          SwitchListTile(value: vibration, onChanged: (value) => setModalState(() => vibration = value), title: const Text('Titreşim')),
          SwitchListTile(value: enabled, onChanged: (value) => setModalState(() => enabled = value), title: const Text('Aktif')),
          Row(children: [
            if (alarm != null)
              Expanded(child: OutlinedButton.icon(
                onPressed: () {
                  context.read<AppState>().deleteAlarm(alarm);
                  Navigator.pop(sheetContext);
                },
                icon: const Icon(Icons.delete),
                label: const Text('Sil'),
              )),
            if (alarm != null) const SizedBox(width: 10),
            Expanded(child: PrimaryButton(label: 'KAYDET', icon: Icons.save, onPressed: () {
              final updated = AlarmSchedule(
                id: alarm?.id ?? DateTime.now().millisecondsSinceEpoch.remainder(1000000) + 5000,
                label: label.text.trim().isEmpty ? 'Alarm' : label.text.trim(),
                hour: selectedTime.hour,
                minute: selectedTime.minute,
                days: days.toList()..sort(),
                enabled: enabled,
                vibration: vibration,
                snoozeMinutes: snooze,
              );
              if (alarm == null) {
                context.read<AppState>().addAlarm(updated);
              } else {
                context.read<AppState>().updateAlarm(updated);
              }
              Navigator.pop(sheetContext);
            })),
          ]),
        ]),
      );
    }),
  ).whenComplete(label.dispose);
}

String _daysLabel(List<int> days) {
  if (days.isEmpty) return 'Tek seferlik';
  const names = {1: 'Pzt', 2: 'Sal', 3: 'Çar', 4: 'Per', 5: 'Cum', 6: 'Cmt', 7: 'Paz'};
  return days.map((day) => names[day] ?? '').where((name) => name.isNotEmpty).join(', ');
}
