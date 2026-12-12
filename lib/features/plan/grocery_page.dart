import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app.dart';
import '../../data/planner.dart';

class GroceryPage extends StatelessWidget {
  const GroceryPage({super.key, required this.plan});

  final Plan plan;

  Future<void> _toggle(
    BuildContext context,
    AppState app,
    String id,
    bool? checked,
  ) async {
    await app.toggleChecked(plan, id);
    if (context.mounted &&
        checked == true &&
        app.checkedFor(plan).length == 1) {
      await app.upgrade.afterFirstValue(context, ar: app.s.rtl);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final lines = app.planner.groceryList(plan);
    final byAisle = <String, List<GroceryLine>>{};
    for (final line in lines) {
      final aisle = app.repo.ingredient(line.ingredientId).aisle;
      byAisle.putIfAbsent(aisle, () => []).add(line);
    }
    final pack = app.repo.packs.where((p) => p.id == plan.packId).firstOrNull;
    final staples = pack == null
        ? const []
        : pack.items
              .where(
                (item) => lines.any((l) => l.ingredientId == item.ingredientId),
              )
              .toList();
    final checked = app.checkedFor(plan);
    final picked = lines.where((l) => checked.contains(l.ingredientId)).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('grocery_title')),
        actions: [
          IconButton(
            tooltip: s.t('clear'),
            icon: const Icon(Icons.clear_all),
            onPressed: () => app.clearChecked(plan),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text(
              s.t('grocery_sub'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (staples.isNotEmpty) ...[
              _SectionHeader(
                title: s.t('staple_title'),
                subtitle: s.t('staple_hint'),
              ),
              for (final item in staples)
                CheckboxListTile(
                  value: checked.contains(item.ingredientId),
                  onChanged: (checked) =>
                      _toggle(context, app, item.ingredientId, checked),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    app.repo.ingredient(item.ingredientId).name(s.code),
                  ),
                  subtitle: Text(item.note(s.code)),
                ),
              const SizedBox(height: 16),
            ],
            for (final entry in byAisle.entries) ...[
              _SectionHeader(title: s.aisle(entry.key)),
              for (final line in entry.value)
                CheckboxListTile(
                  value: checked.contains(line.ingredientId),
                  onChanged: (checked) =>
                      _toggle(context, app, line.ingredientId, checked),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    app.repo.ingredient(line.ingredientId).name(s.code),
                  ),
                  subtitle: Text(
                    Planner.formatQty(line.qty, line.unit, arabic: s.rtl),
                  ),
                ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.f('picked', ['$picked', '${lines.length}']),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.copy_all_outlined),
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: _listText(context, plan, lines)),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.t('copied'))),
                          );
                        }
                      },
                      label: Text(s.t('copy')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.share_outlined),
                      onPressed: () {
                        final box = context.findRenderObject() as RenderBox?;
                        SharePlus.instance.share(
                          ShareParams(
                            text: _listText(context, plan, lines),
                            subject: s.t('grocery_title'),
                            sharePositionOrigin: box == null
                                ? null
                                : box.localToGlobal(Offset.zero) & box.size,
                          ),
                        );
                      },
                      label: Text(s.t('share')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _listText(BuildContext context, Plan plan, List<GroceryLine> lines) {
    final app = AppScope.of(context);
    final s = app.s;
    final buffer = StringBuffer()
      ..writeln(s.t('grocery_title'))
      ..writeln(s.f('week_summary', ['${plan.dinners}', '${plan.people}']))
      ..writeln();
    String? aisle;
    for (final line in lines) {
      final info = app.repo.ingredient(line.ingredientId);
      if (info.aisle != aisle) {
        aisle = info.aisle;
        buffer.writeln('[${s.aisle(aisle)}]');
      }
      buffer.writeln(
        '- ${info.name(s.code)}: '
        '${Planner.formatQty(line.qty, line.unit, arabic: s.rtl)}',
      );
    }
    return buffer.toString();
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
