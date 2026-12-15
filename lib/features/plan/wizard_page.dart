import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/ads/full_screen_ads.dart';
import '../../core/count_pill.dart';
import '../../upgrade/pro_store.dart';
import 'plan_page.dart';

/// Four questions, one per screen, then the week.
class PlanWizardPage extends StatefulWidget {
  const PlanWizardPage({super.key});

  @override
  State<PlanWizardPage> createState() => _PlanWizardPageState();
}

class _PlanWizardPageState extends State<PlanWizardPage> {
  static const _steps = 4;

  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    // App-open/interstitial stay away while onboarding is open.
    FullScreenAds.onboardingOpenCount++;
  }

  @override
  void dispose() {
    FullScreenAds.onboardingOpenCount--;
    super.dispose();
  }
  int _step = 0;
  int _people = 4;
  int _dinners = 4;
  String _pack = 'levantine';
  String _diet = 'any';
  bool _leftovers = true;

  void _next() {
    if (_step < _steps - 1) {
      setState(() => _step++);
    } else {
      _build();
    }
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).pop();
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _build() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    final app = AppScope.of(context);
    final plan = app.planner.buildPlan(
      people: _people,
      dinners: _dinners,
      packId: _pack == 'none' ? '' : _pack,
      diet: _diet,
      allowLeftovers: _leftovers,
      allowedIds: app.allowedRecipeIds,
    );
    final first = !app.storage.completedIntro && app.plan == null;
    await app.setPlan(plan);
    if (first) await app.storage.finishIntro();
    if (!mounted) return;
    final nav = Navigator.of(context);
    nav.pushReplacement(MaterialPageRoute(builder: (_) => PlanPage(plan: plan)));
    // The paywall is offered once, after onboarding completes (never
    // during the wizard, never to a subscriber). Later plan builds may
    // show an interstitial at this natural break instead.
    if (first && !app.storage.paywallOfferedAfterOnboarding) {
      await app.storage.markPaywallOfferedAfterOnboarding();
      // The wizard route is gone after pushReplacement; show the sheet
      // from the navigator's own context or it silently never appears.
      // ignore: use_build_context_synchronously
      await app.upgrade.finishOnboarding(nav.context, ar: app.s.rtl);
    } else if (!ProStore.instance.pro) {
      await FullScreenAds.maybeShowInterstitial();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          // Named for a screen reader: an icon alone announces nothing.
          tooltip: s.t('back'),
          icon: const Icon(Icons.arrow_back),
          onPressed: _back,
        ),
        title: Text(
          s.f('step_counter', [s.digits(_step + 1), s.digits(_steps)]),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ProgressDots(step: _step, total: _steps),
              const SizedBox(height: 28),
              Expanded(child: _body(context)),
              FilledButton(
                onPressed: _finishing ? null : _next,
                child: Text(_step == _steps - 1 ? s.t('build') : s.t('next')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final s = AppScope.of(context).s;
    return switch (_step) {
      0 => _StepperQuestion(
        title: s.t('step_people'),
        hint: s.t('step_people_hint'),
        value: _people,
        min: 1,
        max: 8,
        onChanged: (v) => setState(() => _people = v),
      ),
      1 => _StepperQuestion(
        title: s.t('step_dinners'),
        hint: s.t('step_dinners_hint'),
        value: _dinners,
        min: 3,
        max: 7,
        onChanged: (v) => setState(() => _dinners = v),
      ),
      2 => _ChoiceQuestion(
        title: s.t('step_kitchen'),
        hint: s.t('step_kitchen_hint'),
        // Every kitchen the library actually carries. The wizard offered two
        // of the seven for a while, so Egyptian, Turkish, North African, Iraqi
        // and Yemeni food could be reached only by picking Mixed and hoping.
        // A test holds this list to the cuisines in the data.
        options: [
          for (final (id, icon) in _kitchens)
            _Option(id, s.t('pack_$id'), icon, s.t('pack_${id}_eg')),
        ],
        selected: _pack,
        onSelected: (v) => setState(() => _pack = v),
      ),
      _ => _DietQuestion(
        title: s.t('step_diet'),
        hint: s.t('step_diet_hint'),
        selected: _diet,
        onSelected: (v) => setState(() => _diet = v),
        leftovers: _leftovers,
        leftoversTitle: s.t('leftovers'),
        leftoversHint: s.t('leftovers_hint'),
        onLeftovers: (v) => setState(() => _leftovers = v),
        options: [
          _Option('any', s.t('diet_any'), Icons.restaurant_menu),
          _Option('vegetarian', s.t('diet_vegetarian'), Icons.eco_outlined),
          _Option('chicken', s.t('diet_chicken'), Icons.set_meal_outlined),
          _Option('fish', s.t('diet_fish'), Icons.water_outlined),
        ],
      ),
    };
  }
}

/// The kitchens a person can pick, in the order they are offered, and the icon
/// each one carries. The ids are the cuisine values in assets/data.
const _kitchens = <(String, IconData)>[
  ('levantine', Icons.local_dining_outlined),
  ('gulf', Icons.rice_bowl_outlined),
  ('egyptian', Icons.soup_kitchen_outlined),
  ('turkish', Icons.bakery_dining_outlined),
  ('maghrebi', Icons.dinner_dining_outlined),
  ('iraqi', Icons.set_meal_outlined),
  ('yemeni', Icons.rice_bowl_outlined),
  ('none', Icons.shuffle),
];

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsetsDirectional.only(end: i == total - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: i <= step ? scheme.primary : scheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}

class _StepperQuestion extends StatelessWidget {
  const _StepperQuestion({
    required this.title,
    required this.hint,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(hint, style: theme.textTheme.bodyMedium),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _RoundButton(
              tooltip: AppScope.of(context).s.t('fewer'),
              icon: Icons.remove,
              onPressed: value > min ? () => onChanged(value - 1) : null,
            ),
            CountPill(text: AppScope.of(context).s.digits(value), large: true),
            _RoundButton(
              tooltip: AppScope.of(context).s.t('more'),
              icon: Icons.add,
              onPressed: value < max ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
        const Spacer(),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });

  final IconData icon;

  /// An icon alone announces nothing to a screen reader.
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: tooltip,
      iconSize: 32,
      padding: const EdgeInsets.all(16),
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}

class _Option {
  const _Option(this.id, this.label, this.icon, [this.examples]);

  final String id;
  final String label;
  final IconData icon;

  /// Two dishes from this kitchen, so a person knows what they are choosing
  /// before they open it. A cuisine name alone says nothing to someone who has
  /// never cooked it.
  final String? examples;
}

class _ChoiceQuestion extends StatelessWidget {
  const _ChoiceQuestion({
    required this.title,
    required this.hint,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final String hint;
  final List<_Option> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(hint, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 20),
        // Eight kitchens do not fit a phone screen, and a list that runs off
        // the bottom hides the one a person came for.
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              for (final option in options) ...[
                _OptionCard(
                  option: option,
                  selected: option.id == selected,
                  onTap: () => onSelected(option.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _Option option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(option.icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      option.label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (option.examples != null)
                      Text(
                        option.examples!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _DietQuestion extends StatelessWidget {
  const _DietQuestion({
    required this.title,
    required this.hint,
    required this.selected,
    required this.onSelected,
    required this.options,
    required this.leftovers,
    required this.leftoversTitle,
    required this.leftoversHint,
    required this.onLeftovers,
  });

  final String title;
  final String hint;
  final String selected;
  final ValueChanged<String> onSelected;
  final List<_Option> options;
  final bool leftovers;
  final String leftoversTitle;
  final String leftoversHint;
  final ValueChanged<bool> onLeftovers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      children: [
        Text(title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(hint, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(option.label),
                avatar: Icon(option.icon, size: 18),
                selected: option.id == selected,
                onSelected: (_) => onSelected(option.id),
              ),
          ],
        ),
        const SizedBox(height: 24),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: leftovers,
          onChanged: onLeftovers,
          title: Text(leftoversTitle),
          subtitle: Text(leftoversHint),
        ),
      ],
    );
  }
}
