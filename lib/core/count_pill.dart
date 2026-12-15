import 'package:material_ui/material_ui.dart';

/// A number that has to read as a value, not as a divider.
///
/// Arabic-Indic 1 is a bare vertical stroke, so a count sitting between a plus
/// and a minus needs weight, size and its own tinted pill to be unmistakable.
class CountPill extends StatelessWidget {
  const CountPill({super.key, required this.text, this.large = false});

  final String text;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: BoxConstraints(minWidth: large ? 76 : 56),
      padding: EdgeInsets.symmetric(
        horizontal: large ? 20 : 14,
        vertical: large ? 10 : 6,
      ),
      decoration: BoxDecoration(
        // Solid, not a tint: on the device a pale pill faded into the card and
        // the stroke of 1 could still read as a divider.
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontSize: large ? 34 : 24,
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.onPrimary,
          height: 1.1,
        ),
      ),
    );
  }
}
