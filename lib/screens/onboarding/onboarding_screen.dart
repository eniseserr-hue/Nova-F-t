import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../providers/app_state.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  bool showPassword = false;
  bool rememberMe = true;
  bool healthAccepted = false;
  String? error;

  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  final age = TextEditingController(text: '22');
  final height = TextEditingController(text: '170');
  final weight = TextEditingController(text: '70');
  final targetWeight = TextEditingController(text: '70');
  final calorie = TextEditingController();
  final protein = TextEditingController();
  final carbs = TextEditingController();
  final fat = TextEditingController();
  final water = TextEditingController();

  String gender = 'Belirtmek istemiyorum';
  String goalType = 'Kilomu korumak';
  String activityLevel = 'Az hareketli';
  final preferences = <String>{};

  @override
  void dispose() {
    for (final controller in [name, email, password, confirmPassword, age, height, weight, targetWeight, calorie, protein, carbs, fat, water]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pages = [
      _welcome(),
      state.hasRegisteredUser ? _login() : _register(),
      _profile(),
      _goal(),
      _activity(),
      _preferences(),
      _health(),
      _targets(),
    ];

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('NOVA FIT', style: Theme.of(context).textTheme.headlineLarge)),
                Text('${step + 1}/${pages.length}', style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 18),
              LinearProgressIndicator(value: (step + 1) / pages.length, color: AppColors.cyan, backgroundColor: AppColors.line, minHeight: 8, borderRadius: BorderRadius.circular(8)),
              const SizedBox(height: 24),
              AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: KeyedSubtree(key: ValueKey(step), child: pages[step])),
              if (error != null) ...[
                const SizedBox(height: 14),
                Text(error!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w900)),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  Widget _welcome() {
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.auto_awesome, color: AppColors.cyan, size: 44),
      const SizedBox(height: 16),
      Text('Hoş geldin', style: Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height: 12),
      Text('Kilo, beslenme, su, aktivite ve alışkanlıklarını tek yerde takip et.', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 22),
      PrimaryButton(label: 'BAŞLA', icon: Icons.arrow_forward, onPressed: () => setState(() => step = 1)),
    ]));
  }

  Widget _register() {
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Hesap oluştur', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 14),
      _field(name, 'İsim', icon: Icons.person),
      _field(email, 'E-posta', icon: Icons.mail, keyboardType: TextInputType.emailAddress),
      _field(password, 'Şifre', icon: Icons.lock, obscure: !showPassword),
      _field(confirmPassword, 'Şifre doğrulama', icon: Icons.lock_outline, obscure: !showPassword, suffix: IconButton(onPressed: () => setState(() => showPassword = !showPassword), icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility))),
      const SizedBox(height: 14),
      PrimaryButton(label: 'KAYIT OL', icon: Icons.person_add, onPressed: _registerSubmit),
    ]));
  }

  Widget _login() {
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Giriş yap', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 14),
      _field(email, 'E-posta', icon: Icons.mail, keyboardType: TextInputType.emailAddress),
      _field(password, 'Şifre', icon: Icons.lock, obscure: !showPassword, suffix: IconButton(onPressed: () => setState(() => showPassword = !showPassword), icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility))),
      CheckboxListTile(
        value: rememberMe,
        onChanged: (value) => setState(() => rememberMe = value ?? true),
        title: const Text('Beni hatırla'),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
      ),
      PrimaryButton(label: 'GİRİŞ YAP', icon: Icons.login, onPressed: _loginSubmit),
    ]));
  }

  Widget _profile() {
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Profil bilgileri', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 14),
      _field(age, 'Yaş', icon: Icons.cake, keyboardType: TextInputType.number),
      _choice('Cinsiyet', ['Erkek', 'Kadın', 'Belirtmek istemiyorum'], gender, (v) => setState(() => gender = v)),
      _field(height, 'Boy (cm)', icon: Icons.height, keyboardType: TextInputType.number),
      _field(weight, 'Mevcut kilo (kg)', icon: Icons.monitor_weight, keyboardType: TextInputType.number),
      _field(targetWeight, 'Hedef kilo (kg)', icon: Icons.track_changes, keyboardType: TextInputType.number),
      PrimaryButton(label: 'DEVAM', icon: Icons.arrow_forward, onPressed: () => setState(() => step++)),
    ]));
  }

  Widget _goal() {
    return _selectionPage('Hedefin', ['Kilo vermek', 'Kilo almak', 'Kilomu korumak', 'Kas yapmak', 'Daha sağlıklı beslenmek', 'Protein hedefimi tutturmak'], goalType, (v) => setState(() => goalType = v));
  }

  Widget _activity() {
    return _selectionPage('Aktivite seviyen', ['Hareketsiz', 'Az hareketli', 'Orta hareketli', 'Aktif', 'Çok aktif'], activityLevel, (v) => setState(() => activityLevel = v));
  }

  Widget _preferences() {
    const values = ['Normal', 'Yüksek protein', 'Vejetaryen', 'Laktoz hassasiyeti', 'Glutensiz tercih', 'Şeker azaltmak istiyorum', 'Gece atıştırmasını azaltmak istiyorum'];
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Beslenme tercihleri', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 12),
      for (final value in values)
        CheckboxListTile(
          value: preferences.contains(value),
          onChanged: (checked) => setState(() => checked == true ? preferences.add(value) : preferences.remove(value)),
          title: Text(value),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
      PrimaryButton(label: 'DEVAM', icon: Icons.arrow_forward, onPressed: () => setState(() => step++)),
    ]));
  }

  Widget _health() {
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Sağlık uyarısı', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 12),
      Text('Bu uygulama doktor veya diyetisyen yerine geçmez. Diyabet, tansiyon, kronik hastalık, hamilelik veya yeme bozukluğu geçmişin varsa profesyonel destek al.', style: Theme.of(context).textTheme.bodyLarge),
      CheckboxListTile(
        value: healthAccepted,
        onChanged: (value) => setState(() => healthAccepted = value ?? false),
        title: const Text('Kabul ediyorum'),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
      ),
      PrimaryButton(label: 'DEVAM', icon: Icons.verified_user, onPressed: () {
        if (!healthAccepted) {
          setState(() => error = 'Devam etmek için sağlık uyarısını kabul etmelisin.');
          return;
        }
        _fillTargets();
        setState(() {
          error = null;
          step++;
        });
      }),
    ]));
  }

  Widget _targets() {
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Tahmini hedeflerin', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      Text('Bu değerler tahminidir. İstersen manuel düzenleyebilirsin.', style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 14),
      _field(calorie, 'Günlük kalori hedefi', icon: Icons.local_fire_department, keyboardType: TextInputType.number),
      _field(protein, 'Protein hedefi (g)', icon: Icons.egg_alt, keyboardType: TextInputType.number),
      _field(carbs, 'Karbonhidrat hedefi (g)', icon: Icons.rice_bowl, keyboardType: TextInputType.number),
      _field(fat, 'Yağ hedefi (g)', icon: Icons.opacity, keyboardType: TextInputType.number),
      _field(water, 'Su hedefi (ml)', icon: Icons.water_drop, keyboardType: TextInputType.number),
      PrimaryButton(label: 'NOVA FIT’E BAŞLA', icon: Icons.check, onPressed: _complete),
    ]));
  }

  Widget _selectionPage(String title, List<String> values, String selected, ValueChanged<String> onSelected) {
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 12),
      for (final value in values)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(value == selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: value == selected ? AppColors.cyan : AppColors.muted),
          title: Text(value),
          onTap: () => onSelected(value),
        ),
      PrimaryButton(label: 'DEVAM', icon: Icons.arrow_forward, onPressed: () => setState(() => step++)),
    ]));
  }

  Widget _choice(String label, List<String> values, String selected, ValueChanged<String> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: selected,
        dropdownColor: AppColors.panel,
        decoration: InputDecoration(labelText: label),
        items: values.map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
        onChanged: (value) => value == null ? null : onChanged(value),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, {IconData? icon, bool obscure = false, Widget? suffix, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        decoration: InputDecoration(prefixIcon: icon == null ? null : Icon(icon), suffixIcon: suffix, labelText: label),
      ),
    );
  }

  Future<void> _registerSubmit() async {
    final emailValue = email.text.trim();
    if (name.text.trim().isEmpty) return _setError('İsim boş olamaz.');
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(emailValue)) return _setError('Geçerli bir e-posta gir.');
    if (password.text.length < 6) return _setError('Şifre minimum 6 karakter olmalı.');
    if (password.text != confirmPassword.text) return _setError('Şifre doğrulama aynı olmalı.');
    await context.read<AppState>().registerUser(name: name.text, email: emailValue, password: password.text);
    password.clear();
    confirmPassword.clear();
    setState(() => error = 'Kayıt tamamlandı. Şimdi giriş yap.');
  }

  Future<void> _loginSubmit() async {
    final result = await context.read<AppState>().login(email: email.text, password: password.text, rememberMe: rememberMe);
    if (result != null) return _setError(result);
    setState(() {
      error = null;
      step = 2;
    });
  }

  Future<void> _complete() async {
    await context.read<AppState>().completeOnboarding(
      age: int.tryParse(age.text) ?? 22,
      gender: gender,
      heightCm: int.tryParse(height.text) ?? 170,
      weightKg: double.tryParse(weight.text.replaceAll(',', '.')) ?? 70,
      targetWeightKg: double.tryParse(targetWeight.text.replaceAll(',', '.')) ?? 70,
      goalType: goalType,
      activityLevel: activityLevel,
      nutritionPreferences: preferences.toList(),
      calorieTarget: int.tryParse(calorie.text) ?? 2000,
      proteinTarget: int.tryParse(protein.text) ?? 120,
      carbsTarget: int.tryParse(carbs.text) ?? 220,
      fatTarget: int.tryParse(fat.text) ?? 65,
      waterTargetMl: int.tryParse(water.text) ?? 2500,
    );
  }

  void _fillTargets() {
    final kg = double.tryParse(weight.text.replaceAll(',', '.')) ?? 70;
    final cm = int.tryParse(height.text) ?? 170;
    final years = int.tryParse(age.text) ?? 22;
    final bmr = (10 * kg) + (6.25 * cm) - (5 * years) + (gender == 'Kadın' ? -161 : 5);
    final factor = switch (activityLevel) {
      'Hareketsiz' => 1.2,
      'Az hareketli' => 1.35,
      'Orta hareketli' => 1.5,
      'Aktif' => 1.7,
      _ => 1.85,
    };
    var calories = (bmr * factor).round();
    if (goalType == 'Kilo vermek') calories -= 350;
    if (goalType == 'Kilo almak' || goalType == 'Kas yapmak') calories += 250;
    calories = calories.clamp(1400, 3800);
    final proteinTarget = (kg * (goalType == 'Kas yapmak' || preferences.contains('Yüksek protein') ? 1.8 : 1.4)).round();
    final fatTarget = (calories * .28 / 9).round();
    final carbsTarget = ((calories - proteinTarget * 4 - fatTarget * 9) / 4).round().clamp(100, 520);
    calorie.text = '$calories';
    protein.text = '$proteinTarget';
    carbs.text = '$carbsTarget';
    fat.text = '$fatTarget';
    water.text = '${(kg * 35).round().clamp(1800, 4500)}';
  }

  void _setError(String value) {
    setState(() => error = value);
  }
}
