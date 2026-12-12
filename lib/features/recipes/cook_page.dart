import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/models.dart';

/// One step per screen, in large type, for standing at the stove.
class CookPage extends StatefulWidget {
  const CookPage({super.key, required this.recipe});

  final Recipe recipe;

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

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    final steps = widget.recipe.steps(s.code);
    final last = steps.length - 1;

    return Scaffold(
      appBar: AppBar(title: Text(widget.recipe.name(s.code))),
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
                  LinearProgressIndicator(
                    value: (_index + 1) / steps.length,
                    minHeight: 4,
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: steps.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Text(
                    s.digits(steps[i]),
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(height: 1.45),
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
