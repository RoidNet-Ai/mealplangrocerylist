import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../upgrade/gate.dart';
import '../../upgrade/iap_config.dart';
import '../../upgrade/pro_store.dart';

class PantryPage extends StatelessWidget {
  const PantryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final repo = app.repo;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('pantry_title'))),
      body: SafeArea(
        child: AnimatedBuilder(
          // The pantry packs and the substitution cards are the paid tier, so
          // the page follows the store rather than a flag read at startup.
          animation: ProStore.instance,
          builder: (context, _) {
            final pro = ProStore.instance.pro;
            void openPaid() =>
                app.upgrade.openLockedFeature(context, ar: s.rtl);
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Text(
                  s.t('pantry_sub'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                for (final (index, pack) in repo.packs.indexed) ...[
                  if (pro || index < Gate.freeCountFor(repo.packs.length))
                    Card(
                      child: Theme(
                        data: Theme.of(context)
                            .copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          shape: const Border(),
                          title: Text(
                            pack.name(s.code),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            s.rtl
                                ? 'عدد المكوّنات: ${s.digits(pack.items.length)}'
                                : '${pack.items.length} items',
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            12,
                          ),
                          children: [
                            Text(
                              pack.intro(s.code),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            for (final item in pack.items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('•  '),
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                          children: [
                                            TextSpan(
                                              text:
                                                  '${repo.ingredient(item.ingredientId).name(s.code)}: ',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            TextSpan(text: item.note(s.code)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    )
                  else
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.lock_outline),
                        title: Text(pack.name(s.code)),
                        onTap: openPaid,
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                Text(
                  s.t('subs'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final (index, sub) in repo.substitutions.indexed)
                  if (pro ||
                      index <
                          Gate.freeSubstitutionCount(
                            repo.substitutions.length,
                          ))
                    Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.f('missing', [sub.missing(s.code)]),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              sub.use(s.code),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                if (!pro)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: Text(
                        s.rtl ? IapConfig.titleAr : IapConfig.titleEn,
                      ),
                      subtitle: Text(
                        s.rtl
                            ? 'بقية بطاقات البدائل مع بقية الوصفات وحزم المؤونة'
                            : 'The rest of the substitution cards, recipes '
                                  'and pantry packs',
                      ),
                      onTap: openPaid,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
