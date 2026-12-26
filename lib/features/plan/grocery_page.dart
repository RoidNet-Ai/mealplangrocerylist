import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app.dart';
import '../../core/ads/banner_ad_bar.dart';
import '../../core/ads/full_screen_ads.dart';
import '../../data/planner.dart';

class GroceryPage extends StatefulWidget {
  const GroceryPage({super.key, required this.plan});

  final Plan plan;

  @override
  State<GroceryPage> createState() => _GroceryPageState();
}

class _GroceryPageState extends State<GroceryPage> {
  bool _onlyLeft = false;

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final app = AppScope.of(context);
    final s = app.s;
    final lines = app.planner.groceryList(plan);
    final checked = app.checkedFor(plan);
    final overrides = app.qtyOverridesFor(plan);
    final removed = app.removedFor(plan);
    // One row per ingredient. A spice two recipes want in different units used
    // to appear as two rows sharing one checkbox: tick one, both filled, and
    // the shopper could not tell whether that was one purchase or two. The
    // amounts belong on one line, because the decision is one.
    final rows = <GroceryRow>[];
    final byIngredient = <String, GroceryRow>{};
    for (final line in lines) {
      final row = byIngredient[line.ingredientId];
      if (row == null) {
        final fresh = GroceryRow(line.ingredientId, [line]);
        byIngredient[line.ingredientId] = fresh;
        rows.add(fresh);
      } else {
        row.lines.add(line);
      }
    }
    final byAisle = <String, List<GroceryRow>>{};
    for (final row in rows) {
      if (removed.contains(row.ingredientId)) continue;
      if (_onlyLeft && checked.contains(row.ingredientId)) continue;
      final aisle = app.repo.ingredient(row.ingredientId).aisle;
      byAisle.putIfAbsent(aisle, () => []).add(row);
    }
    final pack = app.repo.packs.where((p) => p.id == plan.packId).firstOrNull;
    final staples = pack == null
        ? const []
        : pack.items
              .where(
                (item) => lines.any((l) => l.ingredientId == item.ingredientId),
              )
              .toList();
    final extrasAll = app.extrasFor(plan).toList()..sort();
    final extras = _onlyLeft
        ? extrasAll.where((e) => !checked.contains('extra:$e')).toList()
        : extrasAll;
    final picked =
        rows
            .where((r) => !removed.contains(r.ingredientId))
            .where((r) => checked.contains(r.ingredientId))
            .length +
        extrasAll.where((e) => checked.contains('extra:$e')).length;
    final recent = app.recentItems
        .where((r) => !extrasAll.contains(r))
        .toList();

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
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(
              s.t('grocery_sub'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.f('picked', [
                      s.digits(picked),
                      s.digits(
                        rows
                                .where((r) => !removed.contains(r.ingredientId))
                                .length +
                            extrasAll.length,
                      ),
                    ]),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(s.t('only_left')),
                  selected: _onlyLeft,
                  visualDensity: VisualDensity.compact,
                  onSelected: (value) => setState(() => _onlyLeft = value),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // One action, so it gets one slim row instead of a card that ate
            // the top of the screen before the first aisle.
            Material(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => addExtra(context, app, plan),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Row(
                    children: [
                      const Icon(Icons.add, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.t('add_own'),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              s.t('add_item_hint'),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_left, size: 20),
                    ],
                  ),
                ),
              ),
            ),
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                s.t('recent_items'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final item in recent)
                    ActionChip(
                      label: Text(item),
                      onPressed: () => app.addExtra(plan, item),
                    ),
                ],
              ),
            ],
            if (extras.isNotEmpty) ...[
              const SizedBox(height: 12),
              _SectionHeader(title: s.t('my_extras')),
              for (final item in extras)
                CheckboxListTile(
                  value: checked.contains('extra:$item'),
                  onChanged: (_) => app.toggleChecked(plan, 'extra:$item'),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(item),
                  secondary: PopupMenuButton<String>(
                    tooltip: s.t('my_extras'),
                    icon: const Icon(Icons.more_vert, size: 18),
                    onSelected: (choice) => choice == 'rename'
                        ? renameExtra(context, app, plan, item)
                        : app.removeExtra(plan, item),
                    itemBuilder: (ctx) => [
                      PopupMenuItem(
                        value: 'rename',
                        child: Text(s.t('rename')),
                      ),
                      PopupMenuItem(
                        value: 'remove',
                        child: Text(s.t('remove')),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 16),
            if (staples.isNotEmpty) ...[
              _SectionHeader(
                title: s.t('staple_title'),
                subtitle: s.t('staple_hint'),
              ),
              for (final item in staples)
                if (!_onlyLeft || !checked.contains(item.ingredientId))
                  CheckboxListTile(
                    value: checked.contains(item.ingredientId),
                    onChanged: (_) =>
                        app.toggleChecked(plan, item.ingredientId),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      app.repo.ingredient(item.ingredientId).name(s.code),
                    ),
                    subtitle: Text(item.note(s.code)),
                  ),
              const SizedBox(height: 16),
            ],
            if (rows.any((r) => removed.contains(r.ingredientId))) ...[
              _SectionHeader(title: s.t('removed_items')),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final row in rows)
                    if (removed.contains(row.ingredientId))
                      ActionChip(
                        label: Text(
                          app.repo.ingredient(row.ingredientId).name(s.code),
                        ),
                        onPressed: () =>
                            app.toggleRemoved(plan, row.ingredientId),
                      ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            for (final entry in byAisle.entries) ...[
              _SectionHeader(title: s.aisle(entry.key), rule: true),
              for (final row in entry.value) ...[
                CheckboxListTile(
                  value: checked.contains(row.ingredientId),
                  onChanged: (_) => app.toggleChecked(plan, row.ingredientId),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsetsDirectional.only(
                    start: 4,
                    end: 4,
                  ),
                  title: Text(
                    app.repo.ingredient(row.ingredientId).name(s.code),
                  ),
                  secondary: PopupMenuButton<String>(
                    tooltip: s.t('qty_title'),
                    icon: const Icon(Icons.more_vert, size: 18),
                    onSelected: (_) =>
                        app.toggleRemoved(plan, row.ingredientId),
                    itemBuilder: (ctx) => [
                      PopupMenuItem(
                        value: 'remove',
                        child: Text(s.t('remove_from_list')),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The amount is the one thing on this row a shopper may
                      // need to disagree with, so it looks like a control.
                      TextButton(
                        onPressed: () => editAmount(context, app, plan, row),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 18),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(
                          s.digits(row.shown(overrides, arabic: s.rtl)),
                        ),
                      ),
                      if (row
                          .breakdown(
                            (id) => app.repo.recipe(id)?.name(s.code) ?? '',
                          )
                          .isNotEmpty)
                        Text(
                          s.digits(
                            row.breakdown(
                              (id) => app.repo.recipe(id)?.name(s.code) ?? '',
                            ),
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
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
              // Banner above the copy/share buttons, never over them.
              const BannerAdBar(),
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
                          // The list is finished and copied: a natural
                          // break, still under the frequency cap.
                          await FullScreenAds.maybeShowInterstitial();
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

  /// A grocery list that cannot be corrected is a list the shopper keeps in
  /// their head instead. Reviewers of the closest rival name this directly:
  /// "grocery list is difficult to customize".
  Future<void> editAmount(
    BuildContext context,
    AppState app,
    Plan plan,
    GroceryRow row,
  ) async {
    final s = app.s;
    final current = app.qtyOverridesFor(plan)[row.ingredientId];
    final calculated = row.lines.fold<double>(0, (sum, l) => sum + l.qty);
    final controller = TextEditingController(
      text: '${current ?? calculated}'.replaceAll(RegExp(r'\.0$'), ''),
    );
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('qty_title')),
        content: TextField(
          autofocus: true,
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: s.t('qty_hint'),
            suffixText: _unitLabel(row.lines.first.unit, s.rtl),
          ),
        ),
        actions: [
          if (current != null)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('reset'),
              child: Text(s.t('qty_reset')),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: Text(s.t('save')),
          ),
        ],
      ),
    );
    if (result == null) return;
    if (result == 'reset') {
      await app.setQtyOverride(plan, row.ingredientId, null);
      return;
    }
    final typed = double.tryParse(result.trim().replaceAll(',', '.'));
    if (typed == null || typed <= 0) return;
    await app.setQtyOverride(plan, row.ingredientId, typed);
  }

  /// The unit, on its own, for the field's suffix.
  String _unitLabel(String unit, bool arabic) {
    final sample = Planner.formatQty(1, unit, arabic: arabic);
    return sample.replaceFirst(RegExp(r'^[^ ]+ ?'), '');
  }

  Future<void> addExtra(BuildContext context, AppState app, Plan plan) async {
    final s = app.s;
    var typed = '';
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('add_own')),
        content: TextField(
          autofocus: true,
          maxLength: 60,
          onChanged: (v) => typed = v,
          decoration: InputDecoration(labelText: s.t('my_extras')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(typed.trim()),
            child: Text(s.t('add')),
          ),
        ],
      ),
    );
    if (text == null || text.isEmpty) return;
    await app.addExtra(plan, text);
  }

  /// Rename one of your own items in place. Reviewers of a rival list app ask
  /// for exactly this: fix a typo without deleting the item and retyping it.
  Future<void> renameExtra(
    BuildContext context,
    AppState app,
    Plan plan,
    String from,
  ) async {
    final s = app.s;
    var typed = from;
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('rename')),
        content: TextField(
          autofocus: true,
          maxLength: 60,
          controller: TextEditingController(text: from)
            ..selection = TextSelection(
              baseOffset: 0,
              extentOffset: from.length,
            ),
          onChanged: (v) => typed = v,
          decoration: InputDecoration(labelText: s.t('my_extras')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(typed.trim()),
            child: Text(s.t('save')),
          ),
        ],
      ),
    );
    if (text == null || text.isEmpty || text == from) return;
    await app.renameExtra(plan, from, text);
  }

  String _listText(BuildContext context, Plan plan, List<GroceryLine> lines) {
    final app = AppScope.of(context);
    final s = app.s;
    final overrides = app.qtyOverridesFor(plan);
    final buffer = StringBuffer()
      ..writeln(s.t('grocery_title'))
      ..writeln(s.weekSummary(plan.dinners, plan.people))
      ..writeln();
    final extras = app.extrasFor(plan).toList()..sort();
    if (extras.isNotEmpty) {
      buffer.writeln('\n[${s.t('my_extras')}]');
      for (final item in extras) {
        final done = app.checkedFor(plan).contains('extra:$item');
        // Plain ASCII, because this text leaves the app: the share sheet draws
        // it in whatever font the receiving app has, and a check mark no font
        // carries is a box in someone else's list. [x] and [ ] read the same in
        // every client.
        buffer.writeln('${done ? '[x]' : '[ ]'} $item');
      }
    }
    String? aisle;
    final byIngredient = <String, GroceryRow>{};
    for (final line in lines) {
      byIngredient
          .putIfAbsent(
            line.ingredientId,
            () => GroceryRow(line.ingredientId, []),
          )
          .lines
          .add(line);
    }
    for (final row in byIngredient.values) {
      final info = app.repo.ingredient(row.ingredientId);
      if (info.aisle != aisle) {
        aisle = info.aisle;
        buffer.writeln('[${s.aisle(aisle)}]');
      }
      buffer.writeln(
        '- ${info.name(s.code)}: '
        '${s.digits(row.shown(overrides, arabic: s.rtl))}',
      );
    }
    return buffer.toString();
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle, this.rule = false});

  final String title;
  final String? subtitle;

  /// An aisle header draws a hairline under itself, so the eye can tell one
  /// aisle from the next once the rows are tight.
  final bool rule;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The title scales down rather than breaking: a single Arabic word has no
          // space to wrap at, and Flutter breaks it between letters instead.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (rule) const SizedBox(height: 6),
          if (rule)
            Divider(
              height: 1,
              thickness: 1.2,
              color: Theme.of(context).colorScheme.outline,
            ),
        ],
      ),
    );
  }
}

/// Every amount one ingredient is needed in, for this plan. One row per
/// ingredient, so a spice measured in pinches by one recipe and spoons by
/// another still gets a single line and a single checkbox.
class GroceryRow {
  GroceryRow(this.ingredientId, this.lines);

  final String ingredientId;
  final List<GroceryLine> lines;

  /// What to buy, not what each recipe asked for: lines that share a unit are
  /// summed, so two teaspoons and one teaspoon read as three, not as a sum the
  /// shopper has to do in the aisle. Units that cannot be added stay separate.
  String totals({required bool arabic}) {
    final byUnit = <String, double>{};
    for (final line in lines) {
      byUnit[line.unit] = (byUnit[line.unit] ?? 0) + line.qty;
    }
    return byUnit.entries
        .map((e) => Planner.formatQty(e.value, e.key, arabic: arabic))
        .join(' + ');
  }

  /// What this row shows: the shopper's own amount if they corrected it, and
  /// the calculated total otherwise.
  String shown(Map<String, double> overrides, {required bool arabic}) {
    final override = overrides[ingredientId];
    if (override == null) return totals(arabic: arabic);
    return Planner.formatQty(override, lines.first.unit, arabic: arabic);
  }

  /// Who asked for it, for the shopper who wants to know. Empty when one
  /// recipe needs the whole amount, because then there is nothing to explain.
  String breakdown(String Function(String recipeId) nameOf) {
    if (lines.length < 2) return '';
    final names = <String>[];
    for (final line in lines) {
      for (final id in line.recipeIds) {
        final name = nameOf(id);
        if (name.isNotEmpty && !names.contains(name)) names.add(name);
      }
    }
    return names.join('، ');
  }
}
