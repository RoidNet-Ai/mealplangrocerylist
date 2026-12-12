import 'package:material_ui/material_ui.dart';

import 'core/strings.dart';
import 'core/theme.dart';
import 'data/planner.dart';
import 'data/repository.dart';
import 'data/storage.dart';
import 'core/widgets/double_back_to_close.dart';
import 'features/home/home_page.dart';

/// Holds the loaded content, the saved plan and the user's small preferences.
class AppState extends ChangeNotifier {
  AppState({required this.storage, required this.repo})
      : planner = Planner(repo),
        _lang = storage.language,
        _favourites = storage.favourites,
        _checked = storage.checked,
        _saved = storage.savedPlans;

  final Storage storage;
  final ContentRepository repo;
  final Planner planner;

  String _lang;
  Plan? _plan;
  late final Set<String> _favourites;
  Set<String> _checked;
  List<Map<String, dynamic>> _saved;

  String get lang => _lang;
  S get s => S(_lang);
  Plan? get plan => _plan;
  Set<String> get favourites => _favourites;
  Set<String> get checked => _checked;
  List<Map<String, dynamic>> get savedPlans => _saved;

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
    _checked = {};
    await storage.setLastPlan(plan.toJson());
    await storage.setChecked({});
    await storage.savePlan(plan.toJson());
    _saved = storage.savedPlans;
    notifyListeners();
  }

  Future<void> clearPlan() async {
    _plan = null;
    await storage.setLastPlan(null);
    notifyListeners();
  }

  Future<void> toggleChecked(String id) async {
    if (!_checked.remove(id)) _checked.add(id);
    await storage.setChecked(_checked);
    notifyListeners();
  }

  Future<void> clearChecked() async {
    _checked = {};
    await storage.setChecked({});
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
  const MealPlanApp({super.key, required this.storage, required this.repo});

  final Storage storage;
  final ContentRepository repo;

  @override
  State<MealPlanApp> createState() => _MealPlanAppState();
}

class _MealPlanAppState extends State<MealPlanApp> {
  late final AppState _state = AppState(
    storage: widget.storage,
    repo: widget.repo,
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
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.system,
            home: Directionality(
              textDirection: s.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: const DoubleBackToClose(child: HomePage()),
            ),
          );
        },
      ),
    );
  }
}
