import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/app_models.dart';
import '../../providers/app_state.dart';
import '../alarm/alarm_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = [
      (Icons.checklist, 'Takip Araçları', 'Kafein, oruç, su ve aktivite takip ayarları'),
      (Icons.person, 'Hesap Ayarları', 'E-posta, şifre ve hesap güvenliği'),
      (Icons.account_circle, 'Profil', 'Ad, yaş ve temel bilgiler'),
      (Icons.monitor_weight, 'Vücut Değerleri', 'Kilo kaydı ve vücut ölçümleri'),
      (Icons.track_changes, 'Hedeflerim', 'Hedef tipi, hedef kilo ve makro hedefleri'),
      (Icons.notifications_none, 'Hatırlatıcılar', 'Yemek, su, kilo ve günlük özet bildirimleri'),
      (Icons.alarm, 'Alarm / Uyandırma', 'Güçlü alarm ve tekrar ayarları'),
      (Icons.straighten, 'Birimler', 'Metric veya US ölçü sistemi'),
      (Icons.palette_outlined, 'Görünüm', 'Tema ve renk seçimi'),
      (Icons.translate, 'Dil', 'Uygulama dili'),
      (Icons.cloud_sync, 'Backend / AI Ayarları', 'Koç, barkod ve fotoğraf analizi servis bağlantısı'),
      (Icons.workspace_premium, 'Abonelik', 'Plan durumu ve satın alma işlemleri'),
      (Icons.menu_book, 'Yardım ve Yasal', 'Referanslar, gizlilik ve iletişim'),
      (Icons.info_outline, 'Uygulama Hakkında', 'Çıkış, hesap silme ve sürüm bilgisi'),
      (Icons.logout, 'Çıkış Yap', 'Bu cihazdaki oturumu kapat'),
      (Icons.delete_forever, 'Verileri Sıfırla', 'Tüm local kayıtları ve oturumu sil'),
    ];
    return Scaffold(
      body: AppBackground(
        child: Column(children: [
          const AppHeader(compact: true),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton.filledTonal(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
                    const Icon(Icons.settings, size: 42),
                    Text('Ayarlar', style: Theme.of(context).textTheme.headlineLarge),
                    const Chip(label: Text('OTOMATİK KAYDETME'), avatar: Icon(Icons.verified_user, color: AppColors.green)),
                  ],
                ),
                const SizedBox(height: 22),
                GlassCard(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    for (var i = 0; i < rows.length; i++)
                      _SettingsRow(
                        icon: rows[i].$1,
                        title: rows[i].$2,
                        subtitle: rows[i].$3,
                        showDivider: i != rows.length - 1,
                      ),
                  ]),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.icon, required this.title, required this.subtitle, required this.showDivider});
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        leading: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(color: AppColors.cyan.withValues(alpha: .1), borderRadius: BorderRadius.circular(16)),
          child: Icon(icon, color: AppColors.cyan),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium),
        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
        onTap: () => _openSetting(context, title, subtitle),
      ),
      if (showDivider) const Divider(color: AppColors.line, height: 1),
    ]);
  }
}

void _openSetting(BuildContext context, String title, String subtitle) {
  switch (title) {
    case 'Profil':
    case 'Hedeflerim':
    case 'Vücut Değerleri':
      _showProfileEditor(context);
    case 'Hatırlatıcılar':
      _showReminderSettings(context);
    case 'Alarm / Uyandırma':
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AlarmScreen()));
    case 'Backend / AI Ayarları':
      _showBackendSettings(context);
    case 'Çıkış Yap':
      context.read<AppState>().logout();
      Navigator.of(context).popUntil((route) => route.isFirst);
    case 'Verileri Sıfırla':
      _confirmReset(context);
    default:
      showModalBottomSheet(
        context: context,
        backgroundColor: AppColors.panel,
        showDragHandle: true,
        builder: (_) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text('$subtitle. Bu bölüm şu an demo modunda; ödeme veya bulut hesap işlemi bağlanmadı.', style: Theme.of(context).textTheme.bodyLarge),
          ]),
        ),
      );
  }
}

void _showProfileEditor(BuildContext context) {
  final state = context.read<AppState>();
  final age = TextEditingController(text: '${state.profile.age}');
  final height = TextEditingController(text: '${state.profile.heightCm}');
  final weight = TextEditingController(text: state.profile.weightKg.toStringAsFixed(1));
  final target = TextEditingController(text: state.profile.targetWeightKg.toStringAsFixed(1));
  final calories = TextEditingController(text: '${state.profile.calorieTarget}');
  final protein = TextEditingController(text: '${state.profile.proteinTarget}');
  final carbs = TextEditingController(text: '${state.profile.carbsTarget}');
  final fat = TextEditingController(text: '${state.profile.fatTarget}');
  final water = TextEditingController(text: '${state.profile.waterTargetMl}');
  var goalType = state.profile.goalType;
  var activityLevel = state.profile.activityLevel;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(builder: (context, setModalState) {
      return Padding(
        padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Profil ve hedefler', style: Theme.of(context).textTheme.headlineMedium),
            _numberField(age, 'Yaş'),
            _numberField(height, 'Boy (cm)'),
            _numberField(weight, 'Mevcut kilo (kg)'),
            _numberField(target, 'Hedef kilo (kg)'),
            DropdownButtonFormField<String>(
              initialValue: goalType,
              dropdownColor: AppColors.panel,
              decoration: const InputDecoration(labelText: 'Hedef tipi'),
              items: const ['Kilo vermek', 'Kilo almak', 'Kilomu korumak', 'Kas yapmak', 'Daha sağlıklı beslenmek', 'Protein hedefimi tutturmak'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) => setModalState(() => goalType = value ?? goalType),
            ),
            DropdownButtonFormField<String>(
              initialValue: activityLevel,
              dropdownColor: AppColors.panel,
              decoration: const InputDecoration(labelText: 'Aktivite seviyesi'),
              items: const ['Hareketsiz', 'Az hareketli', 'Orta hareketli', 'Aktif', 'Çok aktif'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) => setModalState(() => activityLevel = value ?? activityLevel),
            ),
            _numberField(calories, 'Günlük kalori'),
            _numberField(protein, 'Protein (g)'),
            _numberField(carbs, 'Karbonhidrat (g)'),
            _numberField(fat, 'Yağ (g)'),
            _numberField(water, 'Su hedefi (ml)'),
            const SizedBox(height: 14),
            PrimaryButton(label: 'KAYDET', icon: Icons.save, onPressed: () {
              state.profile
                ..age = int.tryParse(age.text) ?? state.profile.age
                ..heightCm = int.tryParse(height.text) ?? state.profile.heightCm
                ..weightKg = double.tryParse(weight.text.replaceAll(',', '.')) ?? state.profile.weightKg
                ..targetWeightKg = double.tryParse(target.text.replaceAll(',', '.')) ?? state.profile.targetWeightKg
                ..goalType = goalType
                ..activityLevel = activityLevel
                ..calorieTarget = int.tryParse(calories.text) ?? state.profile.calorieTarget
                ..proteinTarget = int.tryParse(protein.text) ?? state.profile.proteinTarget
                ..carbsTarget = int.tryParse(carbs.text) ?? state.profile.carbsTarget
                ..fatTarget = int.tryParse(fat.text) ?? state.profile.fatTarget
                ..waterTargetMl = int.tryParse(water.text) ?? state.profile.waterTargetMl;
              state.saveWeight();
              Navigator.pop(sheetContext);
            }),
          ]),
        ),
      );
    }),
  );
}

Widget _numberField(TextEditingController controller, String label) {
  return Padding(
    padding: const EdgeInsets.only(top: 10),
    child: TextField(controller: controller, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: label)),
  );
}

void _showReminderSettings(BuildContext context) {
  final state = context.read<AppState>();
  final settings = ReminderSettings.fromJson(state.reminderSettings.toJson());
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(builder: (context, setModalState) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Hatırlatıcılar', style: Theme.of(context).textTheme.headlineMedium),
            SwitchListTile(value: settings.notificationsEnabled, onChanged: (value) => setModalState(() => settings.notificationsEnabled = value), title: const Text('Bildirimler aktif')),
            SwitchListTile(value: settings.waterEnabled, onChanged: (value) => setModalState(() => settings.waterEnabled = value), title: const Text('Su hatırlatması')),
            DropdownButtonFormField<int>(
              initialValue: settings.waterIntervalHours,
              dropdownColor: AppColors.panel,
              decoration: const InputDecoration(labelText: 'Su aralığı'),
              items: const [1, 2, 3, 4, 6].map((hour) => DropdownMenuItem(value: hour, child: Text('$hour saatte bir'))).toList(),
              onChanged: (value) => setModalState(() => settings.waterIntervalHours = value ?? 2),
            ),
            SwitchListTile(value: settings.mealEnabled, onChanged: (value) => setModalState(() => settings.mealEnabled = value), title: const Text('Öğün hatırlatmaları')),
            SwitchListTile(value: settings.weightEnabled, onChanged: (value) => setModalState(() => settings.weightEnabled = value), title: const Text('Kilo kaydı hatırlatması')),
            SwitchListTile(value: settings.dailySummaryEnabled, onChanged: (value) => setModalState(() => settings.dailySummaryEnabled = value), title: const Text('Günlük özet')),
            SwitchListTile(value: settings.rescheduleAfterBoot, onChanged: (value) => setModalState(() => settings.rescheduleAfterBoot = value), title: const Text('Telefon yeniden başlayınca tekrar kur')),
            const SizedBox(height: 12),
            PrimaryButton(label: 'İZİN AL VE KAYDET', icon: Icons.notifications_active, onPressed: () async {
              if (settings.notificationsEnabled) {
                await state.enableNotifications();
              }
              await state.updateReminderSettings(settings);
              if (sheetContext.mounted) Navigator.pop(sheetContext);
            }),
          ]),
        ),
      );
    }),
  );
}

void _confirmReset(BuildContext context) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.panel,
      title: const Text('Verileri sıfırla'),
      content: const Text('Tüm local veriler, oturum, günlük kayıtlar, favoriler ve ayarlar silinecek. Bu işlem geri alınamaz.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Vazgeç')),
        FilledButton(
          onPressed: () async {
            await context.read<AppState>().resetAllLocalData();
            if (dialogContext.mounted) Navigator.pop(dialogContext);
            if (context.mounted) Navigator.of(context).popUntil((route) => route.isFirst);
          },
          child: const Text('Sıfırla'),
        ),
      ],
    ),
  );
}

void _showBackendSettings(BuildContext context) {
  final state = context.read<AppState>();
  final controller = TextEditingController(text: state.backendUrl);
  String? result;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setModalState) {
        return Padding(
          padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Backend / AI Ayarları', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text('Local test için emülatörde http://10.0.2.2:3000, gerçek telefonda Wi-Fi IP adresini veya deploy URL adresini kullan.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 14),
            TextField(controller: controller, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'Backend URL', hintText: 'https://nova-fit-backend.onrender.com')),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: PrimaryButton(label: 'KAYDET', icon: Icons.save, onPressed: () async {
                await state.setBackendUrl(controller.text);
                setModalState(() => result = 'Backend URL kaydedildi.');
              })),
              const SizedBox(width: 10),
              Expanded(child: PrimaryButton(label: 'TEST ET', light: true, icon: Icons.health_and_safety, onPressed: () async {
                await state.setBackendUrl(controller.text);
                final ok = await state.testBackendConnection();
                setModalState(() => result = ok ? 'Backend bağlantısı başarılı.' : 'Backend bağlantısı kurulamadı.');
              })),
            ]),
            if (result != null) ...[
              const SizedBox(height: 12),
              Text(result!, style: TextStyle(color: result!.contains('başarılı') || result!.contains('kaydedildi') ? AppColors.green : AppColors.danger, fontWeight: FontWeight.w900)),
            ],
          ]),
        );
      },
    ),
  ).whenComplete(controller.dispose);
}
