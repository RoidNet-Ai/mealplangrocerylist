import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/ads/banner_ad_bar.dart';
import '../../core/ads/native_ad_card.dart';
import '../../data/models.dart';
import '../../upgrade/gate.dart';
import '../../upgrade/iap_config.dart';
import '../../upgrade/pro_store.dart';
import 'recipe_page.dart';

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  String _query = '';
  String _filter = 'all';

  List<Recipe> _filtered(List<Recipe> all, Set<String> favourites) {
    final query = _query.trim().toLowerCase();
    return all.where((r) {
      final matchesQuery =
          query.isEmpty ||
          r.nameEn.toLowerCase().contains(query) ||
          r.nameAr.contains(_query.trim()) ||
          r.tags.any((t) => t.contains(query));
      final matchesFilter = switch (_filter) {
        'fav' => favourites.contains(r.id),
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
    final all = _filtered(app.repo.recipes, app.favourites);

    return Scaffold(
      bottomNavigationBar: const BannerAdBar(),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in {
                    'all': s.t('all'),
                    'fav': s.t('filter_fav'),
                    'quick': s.t('filter_quick'),
                    'veg': s.t('filter_veg'),
                    'batch': s.t('filter_batch'),
                  }.entries)
                    FilterChip(
                      label: Text(entry.value),
                      selected: _filter == entry.key,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() => _filter = entry.key),
                    ),
                ],
              ),
            ),
            // The size of the library, on the screen. It is the number the
            // store listing claims, and the walk asserts it, so a data file
            // that loses dishes is caught by a phone run and not only by the
            // copy gate.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  s.recipeCount(all.length),
                  key: const ValueKey('recipe-count'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // The rewarded entry is visible up front, before the free
            // recipes run out, not only behind a locked tap.
            AnimatedBuilder(
              animation: ProStore.instance,
              builder: (context, _) {
                if (ProStore.instance.pro) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(s.t('rewarded_entry')),
                    onPressed: () {
                      final locked = app.repo.recipes.where(
                        (r) => !app.allowedRecipeIds.contains(r.id),
                      );
                      if (locked.isEmpty) return;
                      app.upgrade.openLockedFeature(
                        context,
                        ar: s.rtl,
                        onRewardedUnlock: () =>
                            app.unlockWithReward(locked.first.id),
                      );
                    },
                  ),
                );
              },
            ),
            Expanded(
              child: AnimatedBuilder(
                // A purchase changes how much of the library is readable, so
                // the list follows the store instead of a flag set at startup.
                animation: ProStore.instance,
                builder: (context, _) {
                  final pro = ProStore.instance.pro;
                  // The free set comes from the whole library (35% per
                  // cuisine), never from this filtered result, so search
                  // cannot pull a locked recipe into the free window.
                  final allowed = Gate.allowedRecipeIds(
                    app.repo.recipes,
                    pro: pro,
                    rewardedIds: app.storage.rewardedUnlocked,
                  );
                  final recipes = all;
                  final locked = all
                      .where((r) => !allowed.contains(r.id))
                      .length;
                  if (all.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          _filter == 'fav' ? s.t('no_fav') : s.t('no_results'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount:
                        recipes.length +
                        (locked > 0 ? 1 : 0) +
                        (recipes.length > 6 ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      if (recipes.length > 6 && index == 6) {
                        return NativeAdCard(label: s.t('ad_label'));
                      }
                      final recipeIndex = (recipes.length > 6 && index > 6)
                          ? index - 1
                          : index;
                      if (recipeIndex >= recipes.length) {
                        return Card(
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            leading: const Icon(Icons.lock_outline),
                            title: Text(
                              s.rtl ? IapConfig.titleAr : IapConfig.titleEn,
                            ),
                            subtitle: Text(
                              s.rtl
                                  ? 'بقية الوصفات مع حزم المؤونة وبدائل المكوّنات'
                                  : 'The rest of the recipes, the pantry packs '
                                        'and the substitution cards',
                            ),
                            onTap: () => app.upgrade.openLockedFeature(
                              context,
                              ar: s.rtl,
                            ),
                          ),
                        );
                      }
                      final recipe = recipes[recipeIndex];
                      final isLocked = !allowed.contains(recipe.id);
                      return Card(
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: Text(recipe.name(s.code)),
                          subtitle: Text(
                            '${s.minutes(recipe.totalMin)}، '
                            '${s.t(recipe.difficulty)}، '
                            '${s.t('pack_${recipe.cuisine}')}',
                            // Starts with a numeral, so without a direction
                            // the line reads with the time on the wrong end.
                            textDirection: s.rtl
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                          ),
                          trailing: Icon(
                            isLocked
                                ? Icons.lock_outline
                                : app.favourites.contains(recipe.id)
                                ? Icons.favorite
                                : Icons.chevron_right,
                            color: app.favourites.contains(recipe.id)
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                          onTap: isLocked
                              ? () => app.upgrade.openLockedFeature(
                                  context,
                                  ar: s.rtl,
                                  onRewardedUnlock: () =>
                                      app.unlockWithReward(recipe.id),
                                )
                              : () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        RecipePage(recipe: recipe),
                                  ),
                                ),
                        ),
                      );
                    },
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
