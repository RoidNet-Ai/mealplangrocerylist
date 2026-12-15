import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/ads/banner_ad_bar.dart';
import '../../core/ads/full_screen_ads.dart';
import '../../core/ads/native_ad_card.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/planner.dart';
import '../recipes/recipe_page.dart';
import 'grocery_page.dart';
import 'wizard_page.dart';

class PlanPage extends StatefulWidget {
  const PlanPage({super.key, required this.plan});

  final Plan plan;

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  // The plan this page is showing. It starts as the one it was opened with
  // (which may be an older saved plan) and follows every edit made here.
  // The old stateless page only accepted app.plan when its createdAt matched
  // the opening plan, so Shuffle built a brand-new plan with a new createdAt
  // and the page silently kept showing the old week: the button looked dead.
  late Plan _plan;
  int _shuffles = 0;

  @override
  void initState() {
    super.initState();
    _plan = widget.plan;
  }

  Future<void> _apply(Plan next) async {
    setState(() => _plan = next);
    await AppScope.of(context).setPlan(next);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    // Edits made elsewhere to this same plan (same createdAt) still show.
    final plan = app.plan?.createdAt == _plan.createdAt ? app.plan! : _plan;

    Future<void> swap(MealSlot slot) async {
      final options = app.planner.alternatives(plan, app.allowedRecipeIds);
      final picked = await showModalBottomSheet<Recipe>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  s.t('choose_recipe'),
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
              ),
              if (options.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(s.t('no_other_recipe')),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (ctx, i) {
                      final recipe = options[i];
                      return ListTile(
                        title: Text(recipe.name(s.code)),
                        // Same rule as the plan card: two numbers, so a gap
                        // instead of a middot that reads as a digit.
                        subtitle: Row(
                          children: [
                            Text(
                              s.f('serves', [s.digits(recipe.baseServings)]),
                            ),
                            const SizedBox(width: 12),
                            Text(s.minutes(recipe.totalMin)),
                          ],
                        ),
                        trailing: const Icon(Icons.swap_horiz),
                        onTap: () => Navigator.of(ctx).pop(recipe),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
      if (picked == null) return;
      await _apply(plan.withRecipeAt(slot.dinnerIndex, picked));
    }

    Future<void> skip(MealSlot slot) =>
        _apply(plan.skipPot(slot.dinnerIndex));

    Future<void> restore(MealSlot slot) =>
        _apply(plan.restorePot(slot.dinnerIndex));

    final rows = <Widget>[];
    MealSlot? cook;
    final leftovers = <MealSlot>[];
    void flush() {
      final pot = cook;
      if (pot == null) return;
      if (plan.skipped.contains(pot.dinnerIndex)) {
        rows.add(_SkippedCard(slot: pot, onRestore: () => restore(pot)));
      } else {
        rows.add(
          _PotCard(slot: pot, onSwap: () => swap(pot), onSkip: () => skip(pot)),
        );
        for (final row in leftovers) {
          rows.add(_LeftoverRow(slot: row));
        }
      }
      leftovers.clear();
    }

    for (final slot in plan.slots) {
      if (slot.isLeftover) {
        leftovers.add(slot);
      } else {
        flush();
        cook = slot;
      }
    }
    flush();

    return Scaffold(
      appBar: AppBar(title: Text(s.t('your_week'))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  Text(
                    // Skips are counted in the line, not left to be noticed on
                    // the cards: a summary that says five dinners while one
                    // card says there is no cooking is the app arguing with
                    // itself.
                    s.weekSummaryLine(
                      plan.dinners,
                      plan.people,
                      plan.skipped.length,
                    ),
                    // Two numbers in one line, starting with a numeral: the
                    // direction has to be stated or the pair can swap.
                    textDirection: s.rtl
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  // What the person would otherwise have to work out: a kitchen
                  // with four dishes cannot fill a seven-night week, and the
                  // planner quietly reaches into other kitchens. Saying so is
                  // the difference between a plan and a surprise.
                  if (_kitchenShortfall(plan, s) case final short?)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        short,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  const SizedBox(height: 12),
                  ...rows,
                  NativeAdCard(label: s.t('ad_label')),
                ],
              ),
            ),
            // Banner above the bottom buttons, never under or over them.
            const BannerAdBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: [
                  FilledButton.icon(
                    icon: const Icon(Icons.shopping_basket_outlined),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GroceryPage(plan: plan),
                      ),
                    ),
                    label: Text(s.t('grocery')),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.shuffle),
                          onPressed: () async {
                            final currentIds = plan.cookingSlots
                                .map((slot) => slot.recipe.id)
                                .join(',');
                            Plan? next;
                            // Keep drawing until the week actually changes;
                            // one random seed can rebuild the same dinners.
                            for (var attempt = 0; attempt < 12; attempt++) {
                              final candidate = app.planner.buildPlan(
                                people: plan.people,
                                dinners: plan.dinners,
                                packId: plan.packId,
                                diet: plan.diet,
                                allowLeftovers: plan.allowLeftovers,
                                allowedIds: app.allowedRecipeIds,
                              );
                              final ids = candidate.cookingSlots
                                  .map((slot) => slot.recipe.id)
                                  .join(',');
                              if (ids != currentIds) {
                                next = candidate;
                                break;
                              }
                            }
                            if (!context.mounted) return;
                            final messenger = ScaffoldMessenger.of(context);
                            if (next == null) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(s.t('shuffle_same')),
                                ),
                              );
                              return;
                            }
                            await _apply(next);
                            _shuffles++;
                            messenger.showSnackBar(
                              SnackBar(content: Text(s.t('shuffled'))),
                            );
                            // A natural break, but only every third shuffle
                            // and still under the global frequency cap.
                            if (_shuffles % 3 == 0) {
                              await FullScreenAds.maybeShowInterstitial();
                            }
                          },
                          label: Text(s.t('shuffle')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.tune),
                          onPressed: () => Navigator.of(context)
                              .pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => const PlanWizardPage(),
                                ),
                              ),
                          label: Text(s.t('start_over')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The line about a kitchen that could not fill the week, or null when it did.
String? _kitchenShortfall(Plan plan, S s) {
  if (plan.packId.isEmpty) return null;
  // Pots that are still being cooked: the same set the summary counts, so the
  // two lines above the week cannot disagree after a night is skipped.
  final pots = plan.activeCookingSlots.length;
  final fromKitchen = plan.activeCookingSlots
      .where((slot) => slot.recipe.cuisine == plan.packId)
      .length;
  if (pots == 0) return null;
  if (fromKitchen >= pots) return null;
  return s.f('kitchen_short', [
    s.digits(fromKitchen),
    s.digits(pots),
    s.t('pack_${plan.packId}'),
  ]);
}

class _PotCard extends StatelessWidget {
  const _PotCard({
    required this.slot,
    required this.onSwap,
    required this.onSkip,
  });

  final MealSlot slot;
  final VoidCallback onSwap;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final recipe = slot.recipe;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RecipePage(recipe: recipe, servings: slot.servings),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DayBadge(day: slot.dinnerIndex),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name(s.code),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    // Two numbers, so no comma and no middot between them:
                    // a separator reads as a digit in Arabic.
                    Row(
                      children: [
                        // Both lines are text that grows with the language, so
                        // neither may claim the whole row: "يكفي 3 أشخاص" is
                        // wider than "Serves 3" and overflowed at 320 wide.
                        Flexible(
                          child: Text(
                            s.f('serves', [s.digits(slot.servings)]),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        // Space only, no mark: a dot between two numbers is
                        // read as an Arabic-Indic zero, and a bar as a one.
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            s.minutes(recipe.totalMin),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    if (slot.servings > slot.people) ...[
                      const SizedBox(height: 8),
                      _LeftoverBadge(
                        label: s.t('leftover_night'),
                        color: AppTheme.olive,
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<int>(
                tooltip: s.t('swap_recipe'),
                icon: const Icon(Icons.more_vert, size: 20),
                onSelected: (choice) => choice == 0 ? onSwap() : onSkip(),
                itemBuilder: (context) => [
                  PopupMenuItem(value: 0, child: Text(s.t('swap_recipe'))),
                  PopupMenuItem(value: 1, child: Text(s.t('skip_night'))),
                ],
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkippedCard extends StatelessWidget {
  const _SkippedCard({required this.slot, required this.onRestore});

  final MealSlot slot;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: AppTheme.sand.withValues(alpha: 0.5),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _DayBadge(day: slot.dinnerIndex),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('no_cook'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    slot.recipe.name(s.code),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            TextButton(onPressed: onRestore, child: Text(s.t('restore_night'))),
          ],
        ),
      ),
    );
  }
}

class _DayBadge extends StatelessWidget {
  const _DayBadge({required this.day});

  final int day;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.sand,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        AppScope.of(context).s.digits(day),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: AppTheme.ink),
      ),
    );
  }
}

class _LeftoverRow extends StatelessWidget {
  const _LeftoverRow({required this.slot});

  final MealSlot slot;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 52, bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.replay, size: 18, color: AppTheme.olive),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${s.digits(slot.dinnerIndex)}. ${s.t('leftover_night')}: ${slot.recipe.name(s.code)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeftoverBadge extends StatelessWidget {
  const _LeftoverBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}
