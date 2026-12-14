import 'package:material_ui/material_ui.dart';

import '../../core/ads/banner_ad_bar.dart';

import '../../app.dart';
import '../../core/theme.dart';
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
    final theme = Theme.of(context);
    final now = DateTime.now();
    final start = (plan?.createdAt ?? now).toLocal();
    final first = DateTime.utc(start.year, start.month, start.day);
    final today = DateTime.utc(now.year, now.month, now.day);
    final days = plan?.slots.length ?? 4;
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const ar = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    String t(String en, String ar) => s.rtl ? ar : en;
    void open(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    return Scaffold(
      // Collapses to nothing until an ad has loaded, so a build with ads off,
      // unfilled or unconfigured leaves no empty box behind.
      bottomNavigationBar: const BannerAdBar(),
      appBar: AppBar(
        title: Text(s.t('app_name')),
        actions: [
          IconButton(
            tooltip: t('Change language', 'تغيير اللغة'),
            icon: const Icon(Icons.language),
            onPressed: () => app.setLanguage(s.rtl ? 'en' : 'ar'),
          ),
          IconButton(
            tooltip: s.t('settings'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => open(const SettingsPage()),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Text(
              t('THE FAMILY TABLE', 'مائدة العائلة'),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t('Dinner this week', 'عشاء هذا الأسبوع'),
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              plan == null
                  ? t(
                      'Choose your dinner nights and shop from one list.',
                      'اختر ليالي العشاء وتسوّق من قائمة واحدة.',
                    )
                  : s.weekSummary(plan.dinners, plan.people),
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            if (plan == null)
              Container(
                padding: const EdgeInsets.fromLTRB(18, 24, 18, 22),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.restaurant_menu,
                      size: 38,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      t('No plan yet', 'لا خطة بعد'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t(
                        'Pick your nights once, then shop and cook from one plan.',
                        'اختر لياليك مرة واحدة، ثم تسوّق واطبخ من خطة واحدة.',
                      ),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            for (var i = 0; i < (plan == null ? 0 : days); i++) ...[
              Builder(
                builder: (context) {
                  final date = first.add(Duration(days: i));
                  final current = date == today;
                  final meal = plan?.slots[i];
                  final dot = current
                      ? AppTheme.pomegranate
                      : theme.colorScheme.primary;
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 28,
                          child: Column(
                            children: [
                              const SizedBox(height: 10),
                              Icon(
                                current
                                    ? Icons.radio_button_checked
                                    : Icons.circle,
                                size: current ? 18 : 8,
                                color: dot,
                              ),
                              if (i < days - 1)
                                Expanded(
                                  child: Container(
                                    width: 1,
                                    color: theme.colorScheme.outlineVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    Text(
                                      '${(s.rtl ? ar : en)[date.weekday - 1]} ${s.digits(date.day)}',
                                      style: theme.textTheme.labelLarge,
                                    ),
                                    if (current)
                                      Text(
                                        t('Today', 'اليوم'),
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: dot,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  meal?.recipe.name(s.code) ??
                                      t(
                                        'Dinner not planned yet',
                                        'لم يُخطّط العشاء بعد',
                                      ),
                                  style: theme.textTheme.titleMedium,
                                ),
                                if (meal?.isLeftover ?? false)
                                  Text(
                                    t(
                                      'Leftovers from the previous dinner',
                                      'بواقي عشاء الليلة السابقة',
                                    ),
                                    style: theme.textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => open(
                plan == null ? const PlanWizardPage() : PlanPage(plan: plan),
              ),
              child: Text(
                s.t(plan == null ? 'plan_my_week' : 'open_last_plan'),
              ),
            ),
            if (plan != null)
              TextButton(
                onPressed: () => open(const PlanWizardPage()),
                child: Text(s.t('plan_my_week')),
              ),
            const SizedBox(height: 8),
            const Divider(),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => open(const RecipesPage()),
                  child: Text(s.t('recipes')),
                ),
                TextButton(
                  onPressed: () => open(const PantryPage()),
                  child: Text(s.t('pantry')),
                ),
                TextButton(
                  onPressed: () => open(const SavedPlansPage()),
                  child: Text(s.t('saved_plans')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
