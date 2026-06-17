import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/backend_service.dart';
import '../services/local_store.dart';
import '../services/notification_service.dart';

class AppState extends ChangeNotifier {
  LocalStore? _store;

  bool isReady = false;
  bool onboardingCompleted = false;
  AuthUser? authUser;
  bool nextStepVisible = true;
  int waterMl = 0;
  int activityMinutes = 0;
  String activityName = 'Yürüyüş';
  String intensity = 'ORTA';
  String backendUrl = 'http://10.0.2.2:3000';
  bool coachLoading = false;

  UserProfile profile = UserProfile(
    name: '',
    age: 22,
    gender: 'Belirtmek istemiyorum',
    heightCm: 170,
    weightKg: 70,
    targetWeightKg: 70,
    goalType: 'Kilomu korumak',
    activityLevel: 'Az hareketli',
    nutritionPreferences: const [],
    calorieTarget: 2000,
    proteinTarget: 120,
    carbsTarget: 220,
    fatTarget: 65,
    waterTargetMl: 2500,
    plan: 'Freemium',
  );

  final List<Meal> meals = [];
  final List<ActivityEntry> activities = [];
  final List<WeightEntry> weights = [];
  final List<ProductScan> scans = [];
  final List<ProductScan> favorites = [];
  final List<AlarmSchedule> alarms = [];
  final Map<String, Map<String, double>> dailySummaries = {};
  ReminderSettings reminderSettings = ReminderSettings();
  final List<ChatMessage> messages = [
    ChatMessage('Merhaba, ben Nova. Günlük beslenme ve alışkanlıklarında küçük, güvenli ve uygulanabilir adımlar önermek için buradayım. Bugün ne hakkında konuşmak istersin?', false),
  ];

  final List<HomeCardPreference> homeCards = [
    HomeCardPreference('fasting', 'Oruç Takipçisi', false),
    HomeCardPreference('water', 'Su Takipçisi', true),
    HomeCardPreference('caffeine', 'Kafein Takipçisi', false),
    HomeCardPreference('activity', 'Aktivite Takipçisi', true),
    HomeCardPreference('body', 'Vücut Ölçüleri', true),
    HomeCardPreference('notes', 'Notlar', false),
  ];

  Future<void> load() async {
    try {
      _store = await LocalStore.open();
      waterMl = _safeGet<int>('waterMl') ?? 0;
      backendUrl = _safeGet<String>('backendUrl') ?? backendUrl;
      onboardingCompleted = _safeGet<bool>('onboardingCompleted') ?? false;

      final authJson = _safeGet<Map>('authUser');
      if (authJson != null) {
        authUser = AuthUser.fromJson(authJson);
        if (authUser?.rememberMe != true) {
          authUser?.isLoggedIn = false;
          await _store?.put('authUser', authUser!.toJson());
        }
      }

      final profileJson = _safeGet<Map>('profile');
      if (profileJson != null) {
        profile = UserProfile.fromJson(profileJson);
      }

      final enabled = _safeGet<List>('homeCards')?.map((item) => item.toString()).toList();
      if (enabled != null) {
        for (final card in homeCards) {
          card.enabled = enabled.contains(card.key);
        }
      }

      final storedMeals = _safeGet<List>('meals');
      if (storedMeals != null) {
        meals
          ..clear()
          ..addAll(storedMeals.whereType<Map>().map(Meal.fromJson));
      } else if (onboardingCompleted) {
        _resetDefaultMeals();
        await _saveMeals();
      }

      final storedActivities = _safeGet<List>('activities');
      if (storedActivities != null) {
        activities
          ..clear()
          ..addAll(storedActivities.whereType<Map>().map(ActivityEntry.fromJson));
      }

      final storedWeights = _safeGet<List>('weights');
      if (storedWeights != null) {
        weights
          ..clear()
          ..addAll(storedWeights.whereType<Map>().map(WeightEntry.fromJson));
      }

      final storedSummaries = _safeGet<Map>('dailySummaries');
      if (storedSummaries != null) {
        dailySummaries
          ..clear()
          ..addAll(storedSummaries.map((key, value) {
            if (value is! Map) return MapEntry(key.toString(), <String, double>{});
            return MapEntry(key.toString(), value.map((metric, amount) => MapEntry(metric.toString(), (amount as num?)?.toDouble() ?? 0)));
          }));
      }

      if (dailySummaries.containsKey(_todayKey)) {
        waterMl = (dailySummaries[_todayKey]?['water'] ?? waterMl).round();
      }

      final reminderJson = _safeGet<Map>('reminderSettings');
      if (reminderJson != null) {
        reminderSettings = ReminderSettings.fromJson(reminderJson);
      }

      final storedAlarms = _safeGet<List>('alarms');
      if (storedAlarms != null) {
        alarms
          ..clear()
          ..addAll(storedAlarms.whereType<Map>().map(AlarmSchedule.fromJson));
      }

      for (final raw in _safeGet<List>('favorites')?.map((item) => item.toString()).toList() ?? <String>[]) {
        final item = jsonDecode(raw) as Map<String, dynamic>;
        favorites.add(ProductScan(
          name: item['name']?.toString() ?? 'Favori ürün',
          calories: (item['calories'] as num?)?.toInt() ?? 0,
          protein: (item['protein'] as num?)?.toInt() ?? 0,
          carbs: (item['carbs'] as num?)?.toInt() ?? 0,
          fat: (item['fat'] as num?)?.toInt() ?? 0,
          note: item['note']?.toString() ?? '',
          barcode: item['barcode']?.toString() ?? '',
          brand: item['brand']?.toString() ?? '',
          serving: item['serving']?.toString() ?? '',
          favorite: true,
        ));
      }
    } catch (_) {
      await _store?.clear();
      onboardingCompleted = false;
      authUser = null;
      meals.clear();
      activities.clear();
      weights.clear();
      favorites.clear();
      alarms.clear();
      dailySummaries.clear();
    }

    isReady = true;
  }

  bool get hasRegisteredUser => authUser != null;
  bool get isLoggedIn => authUser?.isLoggedIn == true;
  bool get canOpenApp => isLoggedIn && onboardingCompleted;

  Future<void> registerUser({required String name, required String email, required String password}) async {
    final normalizedEmail = email.trim().toLowerCase();
    authUser = AuthUser(
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: _hashPassword(normalizedEmail, password),
      createdAt: DateTime.now(),
    );
    profile.name = name.trim();
    await _store?.put('authUser', authUser!.toJson());
    await _store?.put('profile', profile.toJson());
    notifyListeners();
  }

  Future<String?> login({required String email, required String password, required bool rememberMe}) async {
    final user = authUser;
    final normalizedEmail = email.trim().toLowerCase();
    if (user == null || user.email != normalizedEmail) {
      return 'E-posta bulunamadı.';
    }
    if (_hashPassword(user.email, password) != user.passwordHash) {
      return 'Şifre yanlış.';
    }
    user.rememberMe = rememberMe;
    user.isLoggedIn = true;
    await _store?.put('authUser', user.toJson());
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    final user = authUser;
    if (user != null) {
      user.isLoggedIn = false;
      await _store?.put('authUser', user.toJson());
    }
    notifyListeners();
  }

  Future<void> resetAllLocalData() async {
    await _store?.clear();
    onboardingCompleted = false;
    authUser = null;
    nextStepVisible = true;
    waterMl = 0;
    activityMinutes = 0;
    activityName = 'Yürüyüş';
    intensity = 'ORTA';
    backendUrl = 'http://10.0.2.2:3000';
    coachLoading = false;
    profile = UserProfile(
      name: '',
      age: 22,
      gender: 'Belirtmek istemiyorum',
      heightCm: 170,
      weightKg: 70,
      targetWeightKg: 70,
      goalType: 'Kilomu korumak',
      activityLevel: 'Az hareketli',
      nutritionPreferences: const [],
      calorieTarget: 2000,
      proteinTarget: 120,
      carbsTarget: 220,
      fatTarget: 65,
      waterTargetMl: 2500,
      plan: 'Freemium',
    );
    meals.clear();
    activities.clear();
    weights.clear();
    scans.clear();
    favorites.clear();
    alarms.clear();
    dailySummaries.clear();
    reminderSettings = ReminderSettings();
    messages
      ..clear()
      ..add(ChatMessage('Merhaba, ben Nova. Günlük beslenme ve alışkanlıklarında küçük, güvenli ve uygulanabilir adımlar önermek için buradayım. Bugün ne hakkında konuşmak istersin?', false));
    for (final card in homeCards) {
      card.enabled = card.key == 'water' || card.key == 'activity' || card.key == 'body';
    }
    notifyListeners();
  }

  Future<bool> enableNotifications() async {
    final granted = await NotificationService.instance.requestPermissions();
    reminderSettings.notificationsEnabled = granted;
    await _saveReminderSettings();
    await NotificationService.instance.scheduleReminders(reminderSettings);
    notifyListeners();
    return granted;
  }

  Future<void> updateReminderSettings(ReminderSettings settings) async {
    reminderSettings = settings;
    if (settings.notificationsEnabled) {
      await NotificationService.instance.scheduleReminders(settings);
    } else {
      await NotificationService.instance.cancelReminderNotifications();
    }
    await _saveReminderSettings();
    notifyListeners();
  }

  Future<void> addAlarm(AlarmSchedule alarm) async {
    alarms.add(alarm);
    await NotificationService.instance.requestPermissions();
    await NotificationService.instance.scheduleAlarm(alarm);
    await _saveAlarms();
    notifyListeners();
  }

  Future<void> updateAlarm(AlarmSchedule alarm) async {
    final index = alarms.indexWhere((item) => item.id == alarm.id);
    if (index >= 0) {
      alarms[index] = alarm;
      if (alarm.enabled) {
        await NotificationService.instance.scheduleAlarm(alarm);
      } else {
        await NotificationService.instance.cancelAlarm(alarm);
      }
      await _saveAlarms();
      notifyListeners();
    }
  }

  Future<void> deleteAlarm(AlarmSchedule alarm) async {
    alarms.removeWhere((item) => item.id == alarm.id);
    await NotificationService.instance.cancelAlarm(alarm);
    await _saveAlarms();
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required int age,
    required String gender,
    required int heightCm,
    required double weightKg,
    required double targetWeightKg,
    required String goalType,
    required String activityLevel,
    required List<String> nutritionPreferences,
    required int calorieTarget,
    required int proteinTarget,
    required int carbsTarget,
    required int fatTarget,
    required int waterTargetMl,
  }) async {
    profile = UserProfile(
      name: authUser?.name ?? profile.name,
      age: age,
      gender: gender,
      heightCm: heightCm,
      weightKg: weightKg,
      targetWeightKg: targetWeightKg,
      goalType: goalType,
      activityLevel: activityLevel,
      nutritionPreferences: nutritionPreferences,
      calorieTarget: calorieTarget,
      proteinTarget: proteinTarget,
      carbsTarget: carbsTarget,
      fatTarget: fatTarget,
      waterTargetMl: waterTargetMl,
      plan: 'Freemium',
    );
    onboardingCompleted = true;
    authUser?.isLoggedIn = true;
    _resetDefaultMeals();
    waterMl = 0;
    activities.clear();
    weights
      ..clear()
      ..add(WeightEntry(DateTime.now(), weightKg));
    dailySummaries.clear();
    _syncTodaySummary();
    messages
      ..clear()
      ..add(ChatMessage('Merhaba ${profile.name}, ben Nova. Hedeflerin, su durumun, öğünlerin ve aktivitelerine göre sana kısa ve güvenli öneriler verebilirim. Bugün neye odaklanalım?', false));
    await _store?.put('profile', profile.toJson());
    await _store?.put('authUser', authUser?.toJson());
    await _store?.put('onboardingCompleted', true);
    await _saveMeals();
    await _saveActivities();
    await _saveWeights();
    await _saveDailySummaries();
    notifyListeners();
  }

  int get totalCalories => meals.fold(0, (sum, meal) => sum + meal.calories);
  int get activityCalories => activities.fold(0, (sum, item) => sum + item.calories);
  int get remainingCalories => profile.calorieTarget - totalCalories + activityCalories;
  int get displayedRemainingCalories => remainingCalories.clamp(0, 9999);
  int get waterLeft => (profile.waterTargetMl - waterMl).clamp(0, profile.waterTargetMl);
  double get waterProgress => profile.waterTargetMl == 0 ? 0 : (waterMl / profile.waterTargetMl).clamp(0, 1);

  MacroSummary get macros {
    var protein = 0;
    var carbs = 0;
    var fat = 0;
    for (final meal in meals) {
      for (final item in meal.items) {
        protein += item.protein;
        carbs += item.carbs;
        fat += item.fat;
      }
    }
    return MacroSummary(protein: protein, carbs: carbs, fat: fat);
  }

  String get balanceAdvice {
    final macro = macros;
    if (waterMl < profile.waterTargetMl * .35) {
      return 'Su hedefin geride. Önce bir bardak su eklemek günün ritmini toparlayabilir.';
    }
    if (macro.protein < profile.proteinTarget * .55) {
      return 'Protein hedefin için biraz destek iyi olur. Yoğurt, yumurta, tavuk, balık veya bakliyat ekleyebilirsin.';
    }
    if (macro.carbs > profile.carbsTarget) {
      return 'Karbonhidrat hedefini aşmışsın. Kalan öğünlerde sebze ve protein ağırlıklı daha hafif seçenekler iyi gider.';
    }
    if (macro.fat > profile.fatTarget) {
      return 'Yağ alımın yükselmiş. Kalan öğünlerde ızgara, haşlama veya daha az yağlı pişirme tercih edebilirsin.';
    }
    if (remainingCalories < 250) {
      return 'Bugün kalori alanın az kalmış. Küçük ve hafif bir ara öğün daha uygun görünüyor.';
    }
    return 'Bugün iyi ilerliyorsun. Kalan öğünlerinde protein, sebze ve ölçülü karbonhidrat dengesini koru.';
  }

  bool cardEnabled(String key) => homeCards.firstWhere((card) => card.key == key).enabled;

  void hideNextStep() {
    nextStepVisible = false;
    notifyListeners();
  }

  Future<void> addWater(int ml) async {
    waterMl = (waterMl + ml).clamp(0, profile.waterTargetMl);
    _syncTodaySummary();
    await _store?.put('waterMl', waterMl);
    await _saveDailySummaries();
    notifyListeners();
  }

  Future<void> resetWater() async {
    waterMl = 0;
    await _store?.put('waterMl', waterMl);
    _syncTodaySummary();
    await _saveDailySummaries();
    notifyListeners();
  }

  void changeWeight(double delta) {
    profile.weightKg = double.parse((profile.weightKg + delta).clamp(30, 250).toStringAsFixed(1));
    notifyListeners();
  }

  Future<void> saveWeight() async {
    weights.add(WeightEntry(DateTime.now(), profile.weightKg));
    await _store?.put('profile', profile.toJson());
    await _saveWeights();
    _syncTodaySummary();
    await _saveDailySummaries();
    notifyListeners();
  }

  Future<void> addFood(int mealIndex, FoodItem item) async {
    meals[mealIndex].items.add(item);
    await _saveMeals();
    _syncTodaySummary();
    await _saveDailySummaries();
    notifyListeners();
  }

  void setActivityName(String value) {
    activityName = value;
    notifyListeners();
  }

  void setIntensity(String value) {
    intensity = value;
    notifyListeners();
  }

  void changeActivityMinutes(int delta) {
    activityMinutes = (activityMinutes + delta).clamp(0, 300);
    notifyListeners();
  }

  Future<void> addActivity() async {
    if (activityMinutes <= 0) return;
    final multiplier = intensity == 'DÜŞÜK' ? 3 : intensity == 'YÜKSEK' ? 8 : 5;
    activities.add(ActivityEntry(activityName, activityMinutes, intensity, activityMinutes * multiplier, DateTime.now()));
    activityMinutes = 0;
    _syncTodaySummary();
    await _saveActivities();
    await _saveDailySummaries();
    notifyListeners();
  }

  ProductScan mockScan() {
    final scan = ProductScan(
      name: 'Protein Bar',
      calories: 210,
      protein: 18,
      carbs: 22,
      fat: 7,
      note: 'Protein açısından iyi, fakat şeker içeriğine dikkat etmek gerekebilir.',
    );
    scans.insert(0, scan);
    notifyListeners();
    return scan;
  }

  Future<ProductScan> lookupBarcode(String barcode) async {
    final product = await BackendService(backendUrl).lookupBarcode(barcode);
    final scan = ProductScan(
      barcode: product['barcode']?.toString() ?? barcode,
      name: product['name']?.toString() ?? 'İsimsiz ürün',
      brand: product['brand']?.toString() ?? '',
      serving: product['serving']?.toString() ?? '',
      calories: _number(product['calories100g']).round(),
      protein: _number(product['protein100g']).round(),
      carbs: _number(product['carbs100g']).round(),
      fat: _number(product['fat100g']).round(),
      note: product['note']?.toString() ?? 'Ürün veritabanı sonucudur; etiketteki değerlerle karşılaştır.',
    );
    scans.insert(0, scan);
    notifyListeners();
    return scan;
  }

  Future<Map<String, dynamic>> analyzeFoodPhoto(File image) {
    return BackendService(backendUrl).analyzeFoodPhoto(image: image, context: coachContext());
  }

  Future<void> toggleFavorite(ProductScan product) async {
    product.favorite = !product.favorite;
    if (product.favorite && !favorites.any((item) => item.name == product.name)) {
      favorites.add(product);
    } else if (!product.favorite) {
      favorites.removeWhere((item) => item.name == product.name);
    }
    await _store?.put('favorites', favorites.map((item) => jsonEncode({
      'name': item.name,
      'calories': item.calories,
      'protein': item.protein,
      'carbs': item.carbs,
      'fat': item.fat,
      'note': item.note,
      'barcode': item.barcode,
      'brand': item.brand,
      'serving': item.serving,
    })).toList());
    notifyListeners();
  }

  Future<void> saveHomeCards() async {
    await _store?.put('homeCards', homeCards.where((card) => card.enabled).map((card) => card.key).toList());
    notifyListeners();
  }

  void toggleHomeCard(HomeCardPreference card) {
    card.enabled = !card.enabled;
    notifyListeners();
  }

  void sendMessage(String text) {
    sendCoachMessage(text).ignore();
  }

  Future<void> setBackendUrl(String value) async {
    backendUrl = value.trim();
    await _store?.put('backendUrl', backendUrl);
    notifyListeners();
  }

  Future<bool> testBackendConnection() async {
    try {
      return await BackendService(backendUrl).healthCheck();
    } catch (_) {
      return false;
    }
  }

  Map<String, dynamic> coachContext() {
    final macro = macros;
    return {
      'user': {
        'name': profile.name,
        'age': profile.age,
        'gender': profile.gender,
        'heightCm': profile.heightCm,
        'currentWeightKg': profile.weightKg,
        'targetWeightKg': profile.targetWeightKg,
        'goalType': profile.goalType,
        'activityLevel': profile.activityLevel,
        'nutritionPreferences': profile.nutritionPreferences,
        'plan': profile.plan,
      },
      'goals': {
        'calorieGoal': profile.calorieTarget,
        'proteinGoal': profile.proteinTarget,
        'carbsGoal': profile.carbsTarget,
        'fatGoal': profile.fatTarget,
        'waterGoalMl': profile.waterTargetMl,
      },
      'today': {
        'caloriesTaken': totalCalories,
        'remainingCalories': remainingCalories,
        'activityCalories': activityCalories,
        'protein': macro.protein,
        'carbs': macro.carbs,
        'fat': macro.fat,
        'waterMl': waterMl,
        'meals': meals.map((meal) => {
          'name': meal.name,
          'calories': meal.calories,
          'foods': meal.items.map((item) => item.toJson()).toList(),
        }).toList(),
        'activities': activities.map((item) => {
          'name': item.name,
          'minutes': item.minutes,
          'intensity': item.intensity,
          'calories': item.calories,
        }).toList(),
      },
      'recentWeights': weights.reversed.take(5).map((item) => {
        'date': item.date.toIso8601String(),
        'kg': item.kg,
      }).toList(),
      'last7Days': _lastDailySummaries(),
    };
  }

  Future<void> sendCoachMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || coachLoading) return;
    messages.add(ChatMessage(trimmed, true));
    coachLoading = true;
    notifyListeners();

    try {
      final reply = await BackendService(backendUrl).sendCoachMessage(
        message: trimmed,
        history: messages.take(messages.length - 1).map((item) => {
          'role': item.isUser ? 'user' : 'assistant',
          'text': item.text,
        }).toList(),
        context: coachContext(),
      );
      messages.add(ChatMessage(reply, false));
    } catch (_) {
      messages.add(ChatMessage(
        'Çevrimdışı öneri: Bugünkü verilerine göre küçük ve güvenli bir adım seç. Protein düşükse yoğurt, yumurta veya bakliyat ekleyebilirsin; su hedefin gerideyse bir bardak suyla başla. Sağlık sorunun varsa doktoruna danış.',
        false,
        offline: true,
      ));
    } finally {
      coachLoading = false;
      notifyListeners();
    }
  }

  void _resetDefaultMeals() {
    meals
      ..clear()
      ..addAll([
        Meal(name: 'Kahvaltı', targetCalories: (profile.calorieTarget * .25).round(), icon: '☕', items: []),
        Meal(name: 'Ara Öğün', targetCalories: (profile.calorieTarget * .10).round(), icon: '🍎', items: []),
        Meal(name: 'Öğle', targetCalories: (profile.calorieTarget * .30).round(), icon: '🥗', items: []),
        Meal(name: 'Ara Öğün', targetCalories: (profile.calorieTarget * .10).round(), icon: '🍏', items: []),
        Meal(name: 'Akşam', targetCalories: (profile.calorieTarget * .25).round(), icon: '🍽', items: []),
      ]);
  }

  Future<void> _saveMeals() async {
    await _store?.put('meals', meals.map((meal) => meal.toJson()).toList());
  }

  Future<void> _saveWeights() async {
    await _store?.put('weights', weights.map((item) => item.toJson()).toList());
  }

  Future<void> _saveActivities() async {
    await _store?.put('activities', activities.map((item) => item.toJson()).toList());
  }

  Future<void> _saveDailySummaries() async {
    await _store?.put('dailySummaries', dailySummaries);
  }

  Future<void> _saveReminderSettings() async {
    await _store?.put('reminderSettings', reminderSettings.toJson());
  }

  Future<void> _saveAlarms() async {
    await _store?.put('alarms', alarms.map((alarm) => alarm.toJson()).toList());
  }

  List<double> metricSeries(String metric, {int days = 7}) {
    final today = DateTime.now();
    return List.generate(days, (index) {
      final date = today.subtract(Duration(days: days - index - 1));
      return dailySummaries[_dateKey(date)]?[metric] ?? 0;
    });
  }

  bool get hasEnoughProgressData => dailySummaries.values.any((item) => item.values.any((value) => value > 0)) || weights.isNotEmpty;

  String get _todayKey => _dateKey(DateTime.now());

  String _dateKey(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }

  void _syncTodaySummary() {
    final macro = macros;
    dailySummaries[_todayKey] = {
      'calories': totalCalories.toDouble(),
      'water': waterMl.toDouble(),
      'activity': activityCalories.toDouble(),
      'protein': macro.protein.toDouble(),
      'carbs': macro.carbs.toDouble(),
      'fat': macro.fat.toDouble(),
      'weight': profile.weightKg,
    };
  }

  List<Map<String, dynamic>> _lastDailySummaries() {
    final entries = dailySummaries.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return entries.reversed.take(7).toList().reversed.map((entry) => {
      'date': entry.key,
      ...entry.value,
    }).toList();
  }

  String _hashPassword(String email, String password) {
    return sha256.convert(utf8.encode('$email:$password')).toString();
  }

  T? _safeGet<T>(String key) {
    final value = _store?.get<dynamic>(key);
    return value is T ? value : null;
  }

  double _number(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
