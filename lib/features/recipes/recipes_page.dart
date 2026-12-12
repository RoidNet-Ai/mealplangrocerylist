import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/models.dart';
import 'recipe_page.dart';

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  String _query = '';
  String _filter = 'all';

  List<Recipe> _filtered(List<Recipe> all) {
    final query = _query.trim().toLowerCase();
    return all.where((r) {
      final matchesQuery =
          query.isEmpty ||
          r.nameEn.toLowerCase().contains(query) ||
          r.nameAr.contains(_query.trim()) ||
          r.tags.any((t) => t.contains(query));
      final matchesFilter = switch (_filter) {
        'quick' => r.totalMin <= 45,
        'veg' => r.hasTag('vegetarian'),
        'batch' => r.covers > 1,
        _ => true,
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final recipes = _filtered(app.repo.recipes);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('recipes_title'))),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: s.t('search'),
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  isDense: true,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final entry in {
                    'all': s.t('all'),
                    'quick': s.t('filter_quick'),
                    'veg': s.t('filter_veg'),
                    'batch': s.t('filter_batch'),
                  }.entries)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FilterChip(
                        label: Text(entry.value),
                        selected: _filter == entry.key,
                        onSelected: (_) => setState(() => _filter = entry.key),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: recipes.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(s.t('no_results')),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: recipes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final recipe = recipes[index];
                        return Card(
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: Text(recipe.name(s.code)),
                            subtitle: Text(
                              '${s.digits(recipe.totalMin)} '
                              '${s.code == 'ar' ? 'دقيقة' : 'min'}، '
                              '${s.t(recipe.difficulty)}، '
                              '${s.t(recipe.cuisine == 'gulf' ? 'pack_gulf' : 'pack_levantine')}',
                            ),
                            trailing: Icon(
                              app.favourites.contains(recipe.id)
                                  ? Icons.favorite
                                  : Icons.chevron_right,
                              color: app.favourites.contains(recipe.id)
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                            ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => RecipePage(recipe: recipe),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
