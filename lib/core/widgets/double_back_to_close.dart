import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app.dart';

/// Android habit: the first back press warns, the second closes the app.
class DoubleBackToClose extends StatefulWidget {
  const DoubleBackToClose({super.key, required this.child});

  final Widget child;

  @override
  State<DoubleBackToClose> createState() => _DoubleBackToCloseState();
}

class _DoubleBackToCloseState extends State<DoubleBackToClose> {
  DateTime? _lastPress;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastPress == null ||
            now.difference(_lastPress!) > const Duration(seconds: 2)) {
          _lastPress = now;
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(s.t('press_back')),
                duration: const Duration(seconds: 2),
              ),
            );
        } else {
          SystemNavigator.pop();
        }
      },
      child: widget.child,
    );
  }
}
