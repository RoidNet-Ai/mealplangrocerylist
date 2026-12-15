import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Everything the app remembers on the device. No account, no network.
class Storage {
  Storage(this._prefs);

  final SharedPreferences _prefs;

  static const _langKey = 'lang';
  static const _favKey = 'favourites';
  static const _checkedKey = 'checked';
  static const _planKey = 'plan';
  static const _savedKey = 'saved_plans';
  static const _extrasKey = 'extras';
  static const _recentKey = 'recent_items';
  static const _maxSaved = 10;

  static Future<Storage> load() async =>
      Storage(await SharedPreferences.getInstance());

  /// Cooking timers are stored by their end time, not by a tick count, so a
  /// locked screen or a step change cannot restart them.
  String? timerEnd(String key) => _prefs.getString(key);

  Future<void> setTimerEnd(String key, String? value) async {
    if (value == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, value);
    }
  }

  /// Recipes opened by watching a rewarded ad. They stay open.
  Set<String> get rewardedUnlocked =>
      (_prefs.getStringList('rewarded_unlocked') ?? []).toSet();
  Future<void> addRewardedUnlock(String recipeId) async {
    final next = rewardedUnlocked..add(recipeId);
    await _prefs.setStringList('rewarded_unlocked', next.toList());
  }

  /// The paywall is offered once, right after the first plan is built
  /// (after onboarding, never during it), and never again unprompted.
  bool get paywallOfferedAfterOnboarding =>
      _prefs.getBool('paywall_after_onboarding') ?? false;
  Future<void> markPaywallOfferedAfterOnboarding() async {
    await _prefs.setBool('paywall_after_onboarding', true);
  }

  bool get completedIntro => _prefs.getBool('completed_intro') ?? false;
  Future<void> finishIntro() async {
    await _prefs.setBool('completed_intro', true);
  }

  String get language => _prefs.getString(_langKey) ?? 'en';
  Future<void> setLanguage(String code) => _prefs.setString(_langKey, code);

  Set<String> get favourites => (_prefs.getStringList(_favKey) ?? []).toSet();
  Future<void> setFavourites(Set<String> ids) =>
      _prefs.setStringList(_favKey, ids.toList());

  Set<String> checkedFor(String planId) =>
      (_prefs.getStringList('$_checkedKey:$planId') ?? []).toSet();

  Future<void> setChecked(String planId, Set<String> ids) async {
    await _prefs.setStringList('$_checkedKey:$planId', ids.toList());
  }

  /// Amounts the shopper corrected for this trip, by ingredient. A list that
  /// says 1.2 kg when the family eats 2 kg is a list they stop trusting.
  /// Ingredients the shopper took off this trip's list: they have it, they do
  /// not want it, or they are swapping it. Reversible from the list itself.
  Set<String> removedFor(String planId) =>
      (_prefs.getStringList('removed:$planId') ?? []).toSet();

  Future<void> setRemoved(String planId, Set<String> ids) async {
    await _prefs.setStringList('removed:$planId', ids.toList());
  }

  Map<String, double> qtyOverrides(String planId) {
    final raw = _prefs.getString('qty:$planId');
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return {
      for (final entry in map.entries)
        entry.key: (entry.value as num).toDouble(),
    };
  }

  Future<void> setQtyOverride(
    String planId,
    String ingredientId,
    double? qty,
  ) async {
    final map = qtyOverrides(planId);
    if (qty == null) {
      map.remove(ingredientId);
    } else {
      map[ingredientId] = qty;
    }
    await _prefs.setString('qty:$planId', jsonEncode(map));
  }

  Map<String, dynamic>? get lastPlan {
    final raw = _prefs.getString(_planKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> setLastPlan(Map<String, dynamic>? plan) async {
    if (plan == null) {
      await _prefs.remove(_planKey);
    } else {
      await _prefs.setString(_planKey, jsonEncode(plan));
    }
  }

  List<Map<String, dynamic>> get savedPlans {
    final raw = _prefs.getString(_savedKey);
    if (raw == null) return const [];
    return (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<void> savePlan(Map<String, dynamic> plan) async {
    final key = plan['createdAt'] as String;
    final list = savedPlans.where((p) => p['createdAt'] != key).toList()
      ..insert(0, plan);
    final trimmed = list.take(_maxSaved).toList();
    await _prefs.setString(_savedKey, jsonEncode(trimmed));
  }

  Set<String> extrasFor(String planId) =>
      (_prefs.getStringList('$_extrasKey:$planId') ?? []).toSet();

  Future<void> setExtras(String planId, Set<String> items) async {
    await _prefs.setStringList('$_extrasKey:$planId', items.toList());
  }

  List<String> get recentItems =>
      (_prefs.getStringList(_recentKey) ?? const []).toList();

  Future<void> rememberItem(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final next = [clean, ...recentItems.where((x) => x != clean)];
    await _prefs.setStringList(_recentKey, next.take(12).toList());
  }

  Future<void> deletePlan(String createdAt) async {
    final list = savedPlans.where((p) => p['createdAt'] != createdAt).toList();
    await _prefs.setString(_savedKey, jsonEncode(list));
  }
}
