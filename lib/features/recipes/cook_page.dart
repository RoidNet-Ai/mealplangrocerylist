import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/models.dart';
import '../../data/planner.dart';

/// One step per screen, in large type, for standing at the stove.
class CookPage extends StatefulWidget {
  const CookPage({super.key, required this.recipe, this.servings});

  final Recipe recipe;
  final int? servings;

  @override
  State<CookPage> createState() => _CookPageState();
}

class _CookPageState extends State<CookPage> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _showIngredients(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final recipe = widget.recipe;
    final factor =
        (widget.servings ?? recipe.baseServings) / recipe.baseServings;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              s.t('ingredients'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final item in recipe.ingredients)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        app.repo.ingredient(item.ingredientId).name(s.code),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      s.digits(
                        Planner.formatQty(
                          item.qty * factor,
                          item.unit,
                          arabic: s.rtl,
                        ),
                      ),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    final steps = widget.recipe.steps(s.code);
    final last = steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe.name(s.code)),
        actions: [
          // At the stove the method is on screen, but the amounts are not.
          // One tap brings the scaled list up without leaving the step.
          IconButton(
            tooltip: s.t('ingredients'),
            icon: const Icon(Icons.list_alt),
            onPressed: () => _showIngredients(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.f('step_counter', [
                      s.digits(_index + 1),
                      s.digits(steps.length),
                    ]),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  // A step you can jump back to. Hands are busy at the stove,
                  // so re-reading step two must not mean paging back through
                  // five screens. The bar is the navigation.
                  Row(
                    children: [
                      for (var i = 0; i < steps.length; i++)
                        Expanded(
                          child: Semantics(
                            button: true,
                            label: s.f('step_counter', [
                              s.digits(i + 1),
                              s.digits(steps.length),
                            ]),
                            child: GestureDetector(
                              key: ValueKey('step-dot-$i'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _pages.jumpToPage(i),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Container(
                                  height: 6,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    color: i <= _index
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: steps.length,
                onPageChanged: (i) => setState(() => _index = i),
                // Centred vertically: the line a cook is reading sits where
                // their eyes rest, not up under the header.
                itemBuilder: (context, i) => Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    child: Text(
                      s.digits(steps[i]),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(height: 1.45),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  if (_index > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pages.previousPage(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                        ),
                        child: Text(s.t('back')),
                      ),
                    ),
                  if (_index > 0) const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: _index == last
                          ? () => Navigator.of(context).pop()
                          : () => _pages.nextPage(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOut,
                            ),
                      child: Text(_index == last ? s.t('done') : s.t('next')),
                    ),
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
