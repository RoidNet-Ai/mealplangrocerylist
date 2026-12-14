import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/models.dart';
import '../../data/planner.dart';
import '../../data/storage.dart';
import 'step_data.dart';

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
                              // The bar stays 6 px tall so the row of steps
                              // reads as one line, but the thing a finger has
                              // to hit is the whole 48 px strip around it. At
                              // the stove a 22 px target is a miss.
                              child: SizedBox(
                                height: 48,
                                child: Center(
                                  child: Container(
                                    height: 6,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3),
                                      color: i <= _index
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : Theme.of(context)
                                                .colorScheme
                                                .surfaceContainerHighest,
                                    ),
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
                itemBuilder: (context, i) => _StepBody(
                  index: i,
                  step: steps[i],
                  next: i < last ? steps[i + 1] : null,
                  servings: widget.servings ?? widget.recipe.baseServings,
                  recipe: widget.recipe,
                  storage: AppScope.of(context).storage,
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

/// One step, with the two things a cook needs beside it and nothing else.
/// Every slot has a fixed height, so the instruction line does not jump up
/// and down as the cook advances through steps that carry different extras.
class _StepBody extends StatelessWidget {
  const _StepBody({
    required this.index,
    required this.step,
    required this.next,
    required this.servings,
    required this.recipe,
    required this.storage,
  });

  final int index;
  final String step;
  final String? next;
  final int servings;
  final Recipe recipe;
  final Storage storage;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final theme = Theme.of(context);
    final factor = servings / recipe.baseServings;

    final uses = stepIngredients(
      step: step,
      ingredients: [
        for (final item in recipe.ingredients)
          (
            name: app.repo.ingredient(item.ingredientId).name(s.code),
            amount: s.digits(
              Planner.formatQty(item.qty * factor, item.unit, arabic: s.rtl),
            ),
          ),
      ],
    );
    final timers = stepDurations(step, arabic: s.rtl);

    // What goes in, what to do, how long: one block that sits together and
    // centres as a group, so the chips belong to the sentence between them
    // instead of drifting to the ends of the screen. The next step and the
    // button stay pinned below.
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (uses.isNotEmpty) ...[
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final use in uses)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  use.name,
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  use.amount,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                  Text(
                    s.digits(step),
                    textAlign: TextAlign.center,
                    // Big enough to read from a countertop with wet hands.
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 30,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (timers.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < timers.length; i++)
                          _StepTimer(
                            storage: storage,
                            storageKey: timerKey(recipe.id, index, i),
                            duration: timers[i].seconds,
                            label: timers[i].label,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          height: 58,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  next == null
                      ? Icons.flag_outlined
                      : Icons.subdirectory_arrow_left,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final style = theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.3,
                      );
                      return Text(
                        clipAtWord(
                          next == null
                              ? s.t('last_step')
                              : '${s.t('next_up')}: ${next!}',
                          style ?? const TextStyle(),
                          maxWidth: box.maxWidth,
                          maxLines: 2,
                        ),
                        maxLines: 2,
                        style: style,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A countdown that keeps the end time, not a tick count, so it survives the
/// screen locking and the cook paging to another step and back. It never
/// starts on its own: a timer you did not ask for is a timer you distrust.
class _StepTimer extends StatefulWidget {
  const _StepTimer({
    required this.storage,
    required this.storageKey,
    required this.duration,
    required this.label,
  });

  final Storage storage;
  final String storageKey;
  final int duration;
  final String label;

  @override
  State<_StepTimer> createState() => _StepTimerState();
}

class _StepTimerState extends State<_StepTimer> with WidgetsBindingObserver {
  Timer? _ticker;
  DateTime? _end;
  int _left = 0;
  bool _announced = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _end = decodeTimerEnd(widget.storage.timerEnd(widget.storageKey));
    _left = _remaining();
    if (_left > 0) _startTicker();
  }

  /// A locked screen stops the ticker; it does not stop the clock. The end time
  /// is what the timer counts from, so the moment the app comes back the chip
  /// shows the truth rather than waiting up to a second for the next tick, or
  /// showing the countdown it had when the screen went dark.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    final left = _remaining();
    setState(() => _left = left);
    if (left > 0) _startTicker();
  }

  /// One sound and one buzz when the countdown reaches zero with the app open.
  /// A timer nobody hears is a timer that burnt the onions.
  void _announce() {
    if (_announced || _end == null) return;
    _announced = true;
    final hook = timerAlertHook;
    if (hook != null) {
      hook();
      return;
    }
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.mediumImpact();
  }

  int _remaining() {
    final end = _end;
    if (end == null) return 0;
    final left = end.difference(stepTimerClock()).inSeconds;
    return left > 0 ? left : 0;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _remaining();
      setState(() => _left = left);
      if (left <= 0) {
        _ticker?.cancel();
        _announce();
      }
    });
  }

  Future<void> _start() async {
    final end = stepTimerClock().add(Duration(seconds: widget.duration));
    await widget.storage.setTimerEnd(widget.storageKey, encodeTimerEnd(end));
    if (!mounted) return;
    setState(() {
      _end = end;
      _left = widget.duration;
      _announced = false;
    });
    _startTicker();
  }

  Future<void> _stop() async {
    _ticker?.cancel();
    await widget.storage.setTimerEnd(widget.storageKey, null);
    if (!mounted) return;
    setState(() {
      _end = null;
      _left = 0;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    final theme = Theme.of(context);
    final running = _left > 0;
    final finished = _end != null && _left == 0;
    final label = running
        ? s.digits(clock(_left))
        : finished
        ? s.t('timer_done')
        : s.digits(widget.label);
    return Semantics(
      button: true,
      label: running ? s.t('timer_stop') : s.t('timer_start'),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: running ? _stop : _start,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: running
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
            color: running
                ? theme.colorScheme.primary.withValues(alpha: 0.08)
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                running
                    ? Icons.timer_off_outlined
                    : finished
                    ? Icons.refresh
                    : Icons.timer_outlined,
                size: 18,
                color: running ? theme.colorScheme.primary : null,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: running ? FontWeight.w700 : FontWeight.w500,
                  color: running ? theme.colorScheme.primary : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
