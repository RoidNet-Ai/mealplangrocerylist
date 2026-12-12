import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/planner.dart';
import '../plan/plan_page.dart';

class SavedPlansPage extends StatelessWidget {
  const SavedPlansPage({super.key});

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
              padding: const EdgeInsets.all(16),
              itemCount: saved.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final raw = saved[index];
                final plan = Plan.fromJson(raw, app.repo);
                final date = plan.createdAt;
                return Card(
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(
                      s.f('week_summary', [
                        '${plan.dinners}',
                        '${plan.people}',
                      ]),
                    ),
                    subtitle: Text(
                      '${date.day.toString().padLeft(2, '0')}.'
                      '${date.month.toString().padLeft(2, '0')}.'
                      '${date.year}',
                    ),
                    trailing: IconButton(
                      tooltip: s.t('delete_plan'),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          app.deleteSaved(raw['createdAt'] as String),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PlanPage(plan: plan),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
