import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/count_pill.dart';
import '../../data/models.dart';
import '../../data/planner.dart';
import '../plan/plan_page.dart';
import 'cook_page.dart';

class RecipePage extends StatefulWidget {
  const RecipePage({super.key, required this.recipe, this.servings});

  final Recipe recipe;
  final int? servings;

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  late int _servings = widget.servings ?? widget.recipe.baseServings;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final recipe = widget.recipe;
    final favourite = app.favourites.contains(recipe.id);
    final factor = _servings / recipe.baseServings;
    final plan = app.plan;
    final inPlan = plan != null && plan.usedRecipeIds.contains(recipe.id);

    // Central gate: every entry point (list, plan, saved plan, restore)
    // lands here, so a locked recipe shows the lock, never its content.
    if (!app.isRecipeUnlocked(recipe.id)) {
      return Scaffold(
        appBar: AppBar(title: Text(recipe.name(s.code))),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_outline, size: 48),
                const SizedBox(height: 16),
                Text(
                  s.rtl
                      ? 'هذه الوصفة ضمن خطة بلس. افتحها باشتراك أو بمشاهدة إعلان.'
                      : 'This recipe is part of Plus. Open it with a plan '
                            'or by watching an ad.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => app.upgrade.openLockedFeature(
                    context,
                    ar: s.rtl,
                    onRewardedUnlock: () => app.unlockWithReward(recipe.id),
                  ),
                  child: Text(s.rtl ? 'افتح الوصفة' : 'Unlock this recipe'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name(s.code)),
        actions: [
          IconButton(
            tooltip: s.rtl ? 'المفضلة' : 'Favorite',
            icon: Icon(favourite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => app.toggleFavourite(recipe.id),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(
              recipe.description(s.code),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (inPlan) ...[
              const SizedBox(height: 12),
              Material(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PlanPage(plan: plan)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.event_available,
                          size: 18,
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.t('in_plan'),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_left,
                          size: 20,
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryContainer,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // The minutes carry their noun, and the noun agrees with the
                // number: دقيقتان for two, 4 دقائق for four, 40 دقيقة for
                // forty. A bare د read as a letter.
                Chip(
                  label: Text(
                    '${s.t('prep_label')} ${s.minutes(recipe.prepMin)}',
                  ),
                ),
                Chip(
                  label: Text(
                    '${s.t('cook_label')} ${s.minutes(recipe.cookMin)}',
                  ),
                ),
                Chip(label: Text(s.t(recipe.difficulty))),
                if (recipe.covers > 1) Chip(label: Text(s.t('leftovers'))),
              ],
            ),
            const SizedBox(height: 20),
            _ServingsStepper(
              servings: _servings,
              // The pill beside the stepper already shows the count, so the
              // label names it once instead of repeating the number.
              label: s.t('servings_label'),
              onChanged: (value) => setState(() => _servings = value),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.local_fire_department_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        CookPage(recipe: recipe, servings: _servings),
                  ),
                ),
                label: Text(s.t('cook_now')),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              s.t('ingredients'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final item in recipe.ingredients)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(
                      child: Text(
                        app.repo.ingredient(item.ingredientId).name(s.code),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Amounts in their own right-aligned column so the eye can
                    // scan quantities down the list instead of hunting for them.
                    Text(
                      s.digits(
                        Planner.formatQty(
                          item.qty * factor,
                          item.unit,
                          arabic: s.rtl,
                        ),
                      ),
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            Text(s.t('steps'), style: Theme.of(context).textTheme.titleMedium),
            if (_servings != recipe.baseServings)
              Text(
                s.rtl
                    ? 'المقادير أعلاه معدّلة. أي كميات مذكورة في الطريقة تخص الوصفة الأصلية (عدد الحصص: ${s.digits(recipe.baseServings)}). اضبط كميات المكونات والماء بنسبة الحصص، ولا تضاعف درجات الحرارة أو مدة الطهي.'
                    : 'The ingredient list above is scaled. Amounts in the method are for the original ${recipe.baseServings} servings. Adjust ingredient and water amounts in proportion, but do not multiply temperatures or cooking times.',
              ),
            if (recipe.cookSafety(s.code).isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(s.digits(recipe.cookSafety(s.code))),
              ),
            const SizedBox(height: 8),
            for (var i = 0; i < recipe.steps(s.code).length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        '${s.digits(i + 1)}.',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(child: Text(s.digits(recipe.steps(s.code)[i]))),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            _NoteCard(
              title: s.t('tips'),
              body: recipe.tips(s.code),
              icon: Icons.lightbulb_outline,
            ),
            const SizedBox(height: 10),
            _NoteCard(
              title: s.t('leftover_note'),
              body:
                  '${recipe.leftover(s.code)}\n\n${recipe.ingredients.any((i) => i.ingredientId == 'basmati_rice' || i.ingredientId == 'short_rice') ? (s.rtl ? 'برّد الأرز في وعاء ضحل خلال ساعة، واحفظه في الثلاجة وتناوله خلال 24 ساعة، أو جمّده.' : 'Cool rice in a shallow container within an hour. Refrigerate and eat within 24 hours, or freeze it.') : (s.rtl ? 'احفظ الباقي في أوعية ضحلة بالثلاجة خلال ساعتين (ساعة إذا تجاوزت الحرارة 32°م)، وتناوله خلال يومين أو جمّده.' : 'Refrigerate leftovers in shallow containers within two hours (one hour above 32°C). Eat within two days or freeze.')} ${s.rtl ? 'عند التسخين، سخّن الحصة مرة واحدة حتى تبلغ 74°م.' : 'When reheating, heat only the portion you need, once, to 74°C.'}',
              icon: Icons.replay,
            ),
            if (_substitutionsFor(recipe).isNotEmpty) ...[
              const SizedBox(height: 10),
              _NoteCard(
                title: s.t('subs'),
                body: _substitutionsFor(recipe)
                    .map((sub) => '${sub.missing(s.code)}: ${sub.use(s.code)}')
                    .join('\n\n'),
                icon: Icons.swap_horiz,
              ),
            ],
            if (recipe.allergens.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                '${s.t('allergens')}: ${recipe.allergens.map((id) => s.rtl ? (const {'dairy': 'حليب', 'gluten': 'غلوتين', 'nuts': 'مكسرات', 'sesame': 'سمسم', 'fish': 'سمك', 'shellfish': 'قشريات', 'eggs': 'بيض', 'soy': 'صويا'}[id] ?? id) : id).join(s.rtl ? '، ' : ', ')}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Substitution> _substitutionsFor(Recipe recipe) {
    final repo = AppScope.of(context).repo;
    final ids = recipe.ingredients.map((i) => i.ingredientId).toSet();
    return repo.substitutions
        .where((sub) => sub.forIngredientIds.any(ids.contains))
        .toList();
  }
}

class _ServingsStepper extends StatelessWidget {
  const _ServingsStepper({
    required this.servings,
    required this.label,
    required this.onChanged,
  });

  final int servings;
  final String label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Expanded, not Spacer: a long label at three-digit servings used to
        // overflow the row instead of wrapping.
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.titleSmall),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: AppScope.of(context).s.t('fewer'),
          icon: const Icon(Icons.remove),
          onPressed: servings > 1 ? () => onChanged(servings - 1) : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: CountPill(text: AppScope.of(context).s.digits(servings)),
        ),
        IconButton.filledTonal(
          tooltip: AppScope.of(context).s.t('more'),
          icon: const Icon(Icons.add),
          onPressed: servings < 20 ? () => onChanged(servings + 1) : null,
        ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(body, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
