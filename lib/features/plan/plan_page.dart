import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/theme.dart';
import '../../data/planner.dart';
import '../recipes/recipe_page.dart';
import 'grocery_page.dart';
import 'wizard_page.dart';

class PlanPage extends StatelessWidget {
  const PlanPage({super.key, required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;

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
                    s.weekSummary(plan.dinners, plan.people),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  for (final slot in plan.slots)
                    slot.isLeftover
                        ? _LeftoverRow(slot: slot)
                        : _PotCard(slot: slot),
                ],
              ),
            ),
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
                          onPressed: () {
                            final next = app.planner.buildPlan(
                              people: plan.people,
                              dinners: plan.dinners,
                              packId: plan.packId,
                              diet: plan.diet,
                              allowLeftovers: plan.allowLeftovers,
                            );
                            app.setPlan(next);
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => PlanPage(plan: next),
                              ),
                            );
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

class _PotCard extends StatelessWidget {
  const _PotCard({required this.slot});

  final MealSlot slot;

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
                    Text(
                      '${s.f('serves', ['${slot.servings}'])}, '
                      '${s.digits(recipe.totalMin)} ${s.code == 'ar' ? 'دقيقة' : 'min'}',
                      style: Theme.of(context).textTheme.bodySmall,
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
              const Icon(Icons.chevron_right),
            ],
          ),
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
