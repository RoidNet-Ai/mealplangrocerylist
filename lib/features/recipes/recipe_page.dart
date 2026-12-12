import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/models.dart';
import '../../data/planner.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name(s.code)),
        actions: [
          IconButton(
            tooltip: s.t('share_app'),
            icon: Icon(favourite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => app.toggleFavourite(recipe.id),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(recipe.description(s.code),
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(s.f('prep', ['${recipe.prepMin}']))),
                Chip(label: Text(s.f('cook', ['${recipe.cookMin}']))),
                Chip(label: Text(s.t(recipe.difficulty))),
                if (recipe.covers > 1)
                  Chip(label: Text(s.t('leftovers'))),
              ],
            ),
            const SizedBox(height: 20),
            _ServingsStepper(
              servings: _servings,
              label: s.f('scaled', ['$_servings']),
              onChanged: (value) => setState(() => _servings = value),
            ),
            const SizedBox(height: 20),
            Text(s.t('ingredients'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final item in recipe.ingredients)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(
                      child: Text(
                        '${app.repo.ingredient(item.ingredientId).name(s.code)}'
                        ' — ${Planner.formatQty(item.qty * factor, item.unit, arabic: s.rtl)}',
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            Text(s.t('steps'), style: Theme.of(context).textTheme.titleMedium),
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
                        '${i + 1}.',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(child: Text(recipe.steps(s.code)[i])),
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
              body: recipe.leftover(s.code),
              icon: Icons.replay,
            ),
            if (_substitutionsFor(recipe).isNotEmpty) ...[
              const SizedBox(height: 10),
              _NoteCard(
                title: s.t('subs'),
                body: _substitutionsFor(recipe)
                    .map((sub) =>
                        '${sub.missing(s.code)}: ${sub.use(s.code)}')
                    .join('\n\n'),
                icon: Icons.swap_horiz,
              ),
            ],
            if (recipe.allergens.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                '${s.t('allergens')}: ${recipe.allergens.join(', ')}',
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
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const Spacer(),
        IconButton.filledTonal(
          icon: const Icon(Icons.remove),
          onPressed: servings > 1 ? () => onChanged(servings - 1) : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('$servings',
              style: Theme.of(context).textTheme.titleLarge),
        ),
        IconButton.filledTonal(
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
                  Text(title,
                      style: Theme.of(context).textTheme.titleSmall),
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
