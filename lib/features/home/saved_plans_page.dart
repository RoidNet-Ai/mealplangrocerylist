import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/planner.dart';
import '../plan/plan_page.dart';

class SavedPlansPage extends StatelessWidget {
  const SavedPlansPage({super.key});

  Future<void> deleteSaved(
    BuildContext context,
    AppState app,
    Map<String, dynamic> raw,
  ) async {
    final s = app.s;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('delete_plan')),
        content: Text(s.t('delete_plan_ask')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.t('delete_plan')),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await app.deleteSaved(raw['createdAt'] as String);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final saved = app.savedPlans;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('saved_plans'))),
      body: saved.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  s.t('no_saved'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              itemCount: saved.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == saved.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      s.t('saved_footer'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                final raw = saved[index];
                final plan = Plan.fromJson(raw, app.repo);
                final date = plan.createdAt;
                return Card(
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(s.weekSummary(plan.dinners, plan.people)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.digits(
                            '${date.day.toString().padLeft(2, '0')}.'
                            '${date.month.toString().padLeft(2, '0')}.'
                            '${date.year}',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          plan.cookingSlots
                              .map((slot) => slot.recipe.name(s.code))
                              .take(3)
                              .join(s.rtl ? '، ' : ', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        // What opening this plan costs you, in one line. A
                        // card with a date and three dish names does not say
                        // whether the week is a small shop or a big one.
                        Text(
                          s.basketLine(
                            app.planner
                                .groceryList(plan)
                                .map((line) => line.ingredientId)
                                .toSet()
                                .length,
                          ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      tooltip: s.t('plan_options'),
                      icon: const Icon(Icons.more_vert, size: 20),
                      onSelected: (_) => deleteSaved(context, app, raw),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(s.t('delete_plan')),
                        ),
                      ],
                    ),
                    onTap: () async {
                      await app.setPlan(plan);
                      if (!context.mounted) return;
                      await Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => PlanPage(plan: plan)),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
