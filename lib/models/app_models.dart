class AuthUser {
  AuthUser({
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
    this.rememberMe = false,
    this.isLoggedIn = false,
  });

  String name;
  String email;
  String passwordHash;
  DateTime createdAt;
  bool rememberMe;
  bool isLoggedIn;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'createdAt': createdAt.toIso8601String(),
    'rememberMe': rememberMe,
    'isLoggedIn': isLoggedIn,
  };

  factory AuthUser.fromJson(Map<dynamic, dynamic> json) => AuthUser(
    name: json['name']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    passwordHash: json['passwordHash']?.toString() ?? '',
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    rememberMe: json['rememberMe'] == true,
    isLoggedIn: json['isLoggedIn'] == true,
  );
}

class UserProfile {
  UserProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.targetWeightKg,
    required this.goalType,
    required this.activityLevel,
    required this.nutritionPreferences,
    required this.calorieTarget,
    required this.proteinTarget,
    required this.carbsTarget,
    required this.fatTarget,
    required this.waterTargetMl,
    required this.plan,
  });

  String name;
  int age;
  String gender;
  int heightCm;
  double weightKg;
  double targetWeightKg;
  String goalType;
  String activityLevel;
  List<String> nutritionPreferences;
  int calorieTarget;
  int proteinTarget;
  int carbsTarget;
  int fatTarget;
  int waterTargetMl;
  String plan;

  Map<String, dynamic> toJson() => {
    'name': name,
    'age': age,
    'gender': gender,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'targetWeightKg': targetWeightKg,
    'goalType': goalType,
    'activityLevel': activityLevel,
    'nutritionPreferences': nutritionPreferences,
    'calorieTarget': calorieTarget,
    'proteinTarget': proteinTarget,
    'carbsTarget': carbsTarget,
    'fatTarget': fatTarget,
    'waterTargetMl': waterTargetMl,
    'plan': plan,
  };

  factory UserProfile.fromJson(Map<dynamic, dynamic> json) => UserProfile(
    name: json['name']?.toString() ?? '',
    age: (json['age'] as num?)?.toInt() ?? 22,
    gender: json['gender']?.toString() ?? 'Belirtmek istemiyorum',
    heightCm: (json['heightCm'] as num?)?.toInt() ?? 170,
    weightKg: (json['weightKg'] as num?)?.toDouble() ?? 70,
    targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? 70,
    goalType: json['goalType']?.toString() ?? 'Kilomu korumak',
    activityLevel: json['activityLevel']?.toString() ?? 'Az hareketli',
    nutritionPreferences: (json['nutritionPreferences'] as List?)?.map((item) => item.toString()).toList() ?? <String>[],
    calorieTarget: (json['calorieTarget'] as num?)?.toInt() ?? 2000,
    proteinTarget: (json['proteinTarget'] as num?)?.toInt() ?? 120,
    carbsTarget: (json['carbsTarget'] as num?)?.toInt() ?? 220,
    fatTarget: (json['fatTarget'] as num?)?.toInt() ?? 65,
    waterTargetMl: (json['waterTargetMl'] as num?)?.toInt() ?? 2500,
    plan: json['plan']?.toString() ?? 'Freemium',
  );
}

class FoodItem {
  FoodItem(this.name, this.calories, this.protein, this.carbs, this.fat, {this.source = 'manual', this.portionNote = ''});
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String source;
  final String portionNote;

  Map<String, dynamic> toJson() => {
    'name': name,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'source': source,
    'portionNote': portionNote,
  };

  factory FoodItem.fromJson(Map<dynamic, dynamic> json) => FoodItem(
    json['name']?.toString() ?? '',
    (json['calories'] as num?)?.toInt() ?? 0,
    (json['protein'] as num?)?.toInt() ?? 0,
    (json['carbs'] as num?)?.toInt() ?? 0,
    (json['fat'] as num?)?.toInt() ?? 0,
    source: json['source']?.toString() ?? 'manual',
    portionNote: json['portionNote']?.toString() ?? '',
  );
}

class Meal {
  Meal({required this.name, required this.targetCalories, required this.icon, required this.items});
  final String name;
  final int targetCalories;
  final String icon;
  final List<FoodItem> items;
  int get calories => items.fold(0, (sum, item) => sum + item.calories);

  Map<String, dynamic> toJson() => {
    'name': name,
    'targetCalories': targetCalories,
    'icon': icon,
    'items': items.map((item) => item.toJson()).toList(),
  };

  factory Meal.fromJson(Map<dynamic, dynamic> json) => Meal(
    name: json['name']?.toString() ?? '',
    targetCalories: (json['targetCalories'] as num?)?.toInt() ?? 0,
    icon: json['icon']?.toString() ?? '',
    items: (json['items'] as List?)?.map((item) => FoodItem.fromJson(item as Map<dynamic, dynamic>)).toList() ?? <FoodItem>[],
  );
}

class MacroSummary {
  const MacroSummary({required this.protein, required this.carbs, required this.fat});
  final int protein;
  final int carbs;
  final int fat;
}

class WaterEntry {
  WaterEntry(this.date, this.ml);
  final DateTime date;
  final int ml;
}

class ActivityEntry {
  ActivityEntry(this.name, this.minutes, this.intensity, this.calories, this.date);
  final String name;
  final int minutes;
  final String intensity;
  final int calories;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'name': name,
    'minutes': minutes,
    'intensity': intensity,
    'calories': calories,
    'date': date.toIso8601String(),
  };

  factory ActivityEntry.fromJson(Map<dynamic, dynamic> json) => ActivityEntry(
    json['name']?.toString() ?? '',
    (json['minutes'] as num?)?.toInt() ?? 0,
    json['intensity']?.toString() ?? 'ORTA',
    (json['calories'] as num?)?.toInt() ?? 0,
    DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
  );
}

class WeightEntry {
  WeightEntry(this.date, this.kg);
  final DateTime date;
  final double kg;

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'kg': kg,
  };

  factory WeightEntry.fromJson(Map<dynamic, dynamic> json) => WeightEntry(
    DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
    (json['kg'] as num?)?.toDouble() ?? 0,
  );
}

class ProductScan {
  ProductScan({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.note,
    this.barcode = '',
    this.brand = '',
    this.serving = '',
    this.favorite = false,
  });
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String note;
  final String barcode;
  final String brand;
  final String serving;
  bool favorite;
}

class Challenge {
  Challenge(this.title, this.icon, this.progress, {this.done = false, this.locked = false});
  final String title;
  final String icon;
  final double progress;
  final bool done;
  final bool locked;
}

class HomeCardPreference {
  HomeCardPreference(this.key, this.title, this.enabled);
  final String key;
  final String title;
  bool enabled;
}

class ChatMessage {
  ChatMessage(this.text, this.isUser, {this.offline = false, this.loading = false});
  final String text;
  final bool isUser;
  final bool offline;
  final bool loading;
}

class ReminderSettings {
  ReminderSettings({
    this.notificationsEnabled = false,
    this.waterEnabled = true,
    this.mealEnabled = true,
    this.weightEnabled = false,
    this.dailySummaryEnabled = true,
    this.waterIntervalHours = 2,
    this.breakfastHour = 8,
    this.lunchHour = 13,
    this.dinnerHour = 19,
    this.weightHour = 9,
    this.summaryHour = 21,
    this.rescheduleAfterBoot = true,
  });

  bool notificationsEnabled;
  bool waterEnabled;
  bool mealEnabled;
  bool weightEnabled;
  bool dailySummaryEnabled;
  int waterIntervalHours;
  int breakfastHour;
  int lunchHour;
  int dinnerHour;
  int weightHour;
  int summaryHour;
  bool rescheduleAfterBoot;

  Map<String, dynamic> toJson() => {
    'notificationsEnabled': notificationsEnabled,
    'waterEnabled': waterEnabled,
    'mealEnabled': mealEnabled,
    'weightEnabled': weightEnabled,
    'dailySummaryEnabled': dailySummaryEnabled,
    'waterIntervalHours': waterIntervalHours,
    'breakfastHour': breakfastHour,
    'lunchHour': lunchHour,
    'dinnerHour': dinnerHour,
    'weightHour': weightHour,
    'summaryHour': summaryHour,
    'rescheduleAfterBoot': rescheduleAfterBoot,
  };

  factory ReminderSettings.fromJson(Map<dynamic, dynamic> json) => ReminderSettings(
    notificationsEnabled: json['notificationsEnabled'] == true,
    waterEnabled: json['waterEnabled'] != false,
    mealEnabled: json['mealEnabled'] != false,
    weightEnabled: json['weightEnabled'] == true,
    dailySummaryEnabled: json['dailySummaryEnabled'] != false,
    waterIntervalHours: (json['waterIntervalHours'] as num?)?.toInt() ?? 2,
    breakfastHour: (json['breakfastHour'] as num?)?.toInt() ?? 8,
    lunchHour: (json['lunchHour'] as num?)?.toInt() ?? 13,
    dinnerHour: (json['dinnerHour'] as num?)?.toInt() ?? 19,
    weightHour: (json['weightHour'] as num?)?.toInt() ?? 9,
    summaryHour: (json['summaryHour'] as num?)?.toInt() ?? 21,
    rescheduleAfterBoot: json['rescheduleAfterBoot'] != false,
  );
}

class AlarmSchedule {
  AlarmSchedule({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    required this.days,
    this.enabled = true,
    this.vibration = true,
    this.snoozeMinutes = 10,
  });

  final int id;
  String label;
  int hour;
  int minute;
  List<int> days;
  bool enabled;
  bool vibration;
  int snoozeMinutes;

  String get timeLabel => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'hour': hour,
    'minute': minute,
    'days': days,
    'enabled': enabled,
    'vibration': vibration,
    'snoozeMinutes': snoozeMinutes,
  };

  factory AlarmSchedule.fromJson(Map<dynamic, dynamic> json) => AlarmSchedule(
    id: (json['id'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
    label: json['label']?.toString() ?? 'Alarm',
    hour: (json['hour'] as num?)?.toInt() ?? 8,
    minute: (json['minute'] as num?)?.toInt() ?? 0,
    days: (json['days'] as List?)?.map((item) => (item as num).toInt()).toList() ?? <int>[],
    enabled: json['enabled'] != false,
    vibration: json['vibration'] != false,
    snoozeMinutes: (json['snoozeMinutes'] as num?)?.toInt() ?? 10,
  );
}
