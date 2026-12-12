import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/theme.dart';
import '../../data/planner.dart';
import '../pantry/pantry_page.dart';
import '../plan/plan_page.dart';
import '../plan/wizard_page.dart';
import '../recipes/recipes_page.dart';
import '../settings/settings_page.dart';
import 'saved_plans_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final plan = app.plan;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('app_name')),
        actions: [
          TextButton(
            onPressed: () => app.setLanguage(s.code == 'ar' ? 'en' : 'ar'),
            child: Text(
              s.code == 'ar' ? 'EN' : 'عربي',
              style: TextStyle(fontFamily: s.rtl ? 'Noto Sans' : 'Almarai'),
            ),
          ),
          IconButton(
            tooltip: s.t('settings'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SettingsPage())),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _HeroCard(
              title: s.t('plan_my_week'),
              subtitle: s.t('tagline'),
              onTap: () => _startPlan(context),
            ),
            if (plan != null) ...[
              const SizedBox(height: 12),
              _LastPlanCard(plan: plan),
            ],
            const SizedBox(height: 24),
            _NavTile(
              icon: Icons.menu_book_outlined,
              title: s.t('recipes'),
              subtitle: '${app.repo.recipes.length}',
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const RecipesPage())),
            ),
            const SizedBox(height: 10),
            _NavTile(
              icon: Icons.kitchen_outlined,
              title: s.t('pantry'),
              subtitle: '${app.repo.substitutions.length}',
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const PantryPage())),
            ),
            const SizedBox(height: 10),
            _NavTile(
              icon: Icons.bookmark_border,
              title: s.t('saved_plans'),
              subtitle: '${app.savedPlans.length}',
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SavedPlansPage())),
            ),
          ],
        ),
      ),
    );
  }

  void _startPlan(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PlanWizardPage()));
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.pomegranate,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            subtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.86),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.pomegranate,
            ),
            onPressed: onTap,
            icon: const Icon(Icons.playlist_add_check_circle_outlined),
            label: Text(title),
          ),
        ],
      ),
    );
  }
}

class _LastPlanCard extends StatelessWidget {
  const _LastPlanCard({required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => PlanPage(plan: plan))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.event_note_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('open_last_plan'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.f('week_summary', [
                        '${plan.dinners}',
                        '${plan.people}',
                      ]),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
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

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(icon),
        title: Text(title),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
