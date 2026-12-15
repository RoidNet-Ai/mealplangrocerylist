import 'package:material_ui/material_ui.dart';

import 'core/strings.dart';
import 'upgrade/gate.dart';
import 'upgrade/pro_store.dart';
import 'upgrade/revenuecat_offers.dart';
import 'upgrade/upgrade_screen.dart';
import 'core/theme.dart';
import 'data/planner.dart';
import 'data/repository.dart';
import 'data/storage.dart';
import 'core/widgets/double_back_to_close.dart';
import 'features/home/home_page.dart';

/// Holds the loaded content, the saved plan and the user's small preferences.
class AppState extends ChangeNotifier {
  AppState({
    required this.storage,
    required this.repo,
    StoreOffers offers = const RevenueCatOffers(),
  }) : planner = Planner(repo),
       upgrade = UpgradePrompt(offers),
       _lang = storage.language,
       _favourites = storage.favourites,
       _saved = storage.savedPlans;

  final Storage storage;
  final ContentRepository repo;
  final Planner planner;
  final UpgradePrompt upgrade;

  String _lang;
  Plan? _plan;
  late final Set<String> _favourites;

  List<Map<String, dynamic>> _saved;

  /// Recipes this user may open/use right now (free 35% per cuisine,
  /// rewarded unlocks, or everything for a subscriber).
  Set<String> get allowedRecipeIds => Gate.allowedRecipeIds(
    repo.recipes,
    pro: ProStore.instance.pro,
    rewardedIds: storage.rewardedUnlocked,
  );

  bool isRecipeUnlocked(String recipeId) =>
      allowedRecipeIds.contains(recipeId);

  Future<void> unlockWithReward(String recipeId) async {
    await storage.addRewardedUnlock(recipeId);
    notifyListeners();
  }

  String get lang => _lang;
  S get s => S(_lang);
  Plan? get plan => _plan;
  Set<String> get favourites => _favourites;
  Set<String> checkedFor(Plan plan) =>
      storage.checkedFor(plan.createdAt.toIso8601String());
  List<Map<String, dynamic>> get savedPlans => _saved;
  Set<String> removedFor(Plan plan) =>
      storage.removedFor(plan.createdAt.toIso8601String());

  Future<void> toggleRemoved(Plan plan, String ingredientId) async {
    final removed = removedFor(plan);
    if (!removed.remove(ingredientId)) removed.add(ingredientId);
    await storage.setRemoved(plan.createdAt.toIso8601String(), removed);
    notifyListeners();
  }

  Map<String, double> qtyOverridesFor(Plan plan) =>
      storage.qtyOverrides(plan.createdAt.toIso8601String());
  Set<String> extrasFor(Plan plan) =>
      storage.extrasFor(plan.createdAt.toIso8601String());
  List<String> get recentItems => storage.recentItems;

  Future<void> addExtra(Plan plan, String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final next = extrasFor(plan)..add(clean);
    await storage.setExtras(plan.createdAt.toIso8601String(), next);
    await storage.rememberItem(clean);
    notifyListeners();
  }

  /// A competitor's reviewers ask to fix a typo in an item they added without
  /// deleting and retyping it. Renaming keeps the tick and the recents entry.
  Future<void> renameExtra(Plan plan, String from, String to) async {
    final clean = to.trim();
    if (clean.isEmpty || clean == from) return;
    final id = plan.createdAt.toIso8601String();
    final next = extrasFor(plan)
      ..remove(from)
      ..add(clean);
    await storage.setExtras(id, next);
    final checked = checkedFor(plan);
    if (checked.remove('extra:$from')) {
      checked.add('extra:$clean');
      await storage.setChecked(id, checked);
    }
    await storage.rememberItem(clean);
    notifyListeners();
  }

  Future<void> removeExtra(Plan plan, String text) async {
    final next = extrasFor(plan)..remove(text);
    await storage.setExtras(plan.createdAt.toIso8601String(), next);
    final checked = checkedFor(plan)..remove('extra:$text');
    await storage.setChecked(plan.createdAt.toIso8601String(), checked);
    notifyListeners();
  }

  void restore() {
    final raw = storage.lastPlan;
    if (raw != null) _plan = Plan.fromJson(raw, repo);
  }

  Future<void> setLanguage(String code) async {
    _lang = code;
    await storage.setLanguage(code);
    notifyListeners();
  }

  Future<void> setPlan(Plan plan) async {
    _plan = plan;
    await storage.setLastPlan(plan.toJson());
    await storage.savePlan(plan.toJson());
    _saved = storage.savedPlans;
    notifyListeners();
  }

  Future<void> clearPlan() async {
    _plan = null;
    await storage.setLastPlan(null);
    notifyListeners();
  }

  Future<void> toggleChecked(Plan plan, String id) async {
    final checked = checkedFor(plan);
    if (!checked.remove(id)) checked.add(id);
    await storage.setChecked(plan.createdAt.toIso8601String(), checked);
    notifyListeners();
  }

  Future<void> setQtyOverride(
    Plan plan,
    String ingredientId,
    double? qty,
  ) async {
    await storage.setQtyOverride(
      plan.createdAt.toIso8601String(),
      ingredientId,
      qty,
    );
    notifyListeners();
  }

  Future<void> clearChecked(Plan plan) async {
    await storage.setChecked(plan.createdAt.toIso8601String(), {});
    notifyListeners();
  }

  Future<void> toggleFavourite(String id) async {
    if (!_favourites.remove(id)) _favourites.add(id);
    await storage.setFavourites(_favourites);
    notifyListeners();
  }

  Future<void> deleteSaved(String createdAt) async {
    await storage.deletePlan(createdAt);
    _saved = storage.savedPlans;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.notifier!;
  }
}

class MealPlanApp extends StatefulWidget {
  const MealPlanApp({
    super.key,
    required this.storage,
    required this.repo,
    this.storeOffers = const RevenueCatOffers(),
  });

  final Storage storage;
  final ContentRepository repo;
  final StoreOffers storeOffers;

  @override
  State<MealPlanApp> createState() => _MealPlanAppState();
}

class _MealPlanAppState extends State<MealPlanApp> {
  late final AppState _state = AppState(
    storage: widget.storage,
    repo: widget.repo,
    offers: widget.storeOffers,
  )..restore();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          final s = _state.s;
          return MaterialApp(
            title: s.t('app_name'),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(arabic: s.rtl),
            darkTheme: AppTheme.dark(arabic: s.rtl),
            themeMode: ThemeMode.system,
            // The languages this app carries. It ships a string table for
            // every code in kLocales and nothing else, so the declaration is
            // read from kLocales rather than typed twice; a test compares the
            // two and fails if a table is added without a line here.
            supportedLocales: [for (final c in kLocales) Locale(c)],
            locale: Locale(s.code),
            // The framework's own strings in the same language: the date
            // picker's buttons, the back button tooltip, the semantics labels.
            // Direction alone was solved here, which is why the app looked
            // right until the framework spoke.
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (context, child) => Directionality(
              textDirection: s.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: const DoubleBackToClose(child: HomePage()),
          );
        },
      ),
    );
  }
}
