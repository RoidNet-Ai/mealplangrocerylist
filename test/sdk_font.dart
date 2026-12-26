import 'dart:io';

/// Where the MaterialIcons face lives.
///
/// The face ships inside the Flutter SDK that is running the test, so it is
/// resolved from that SDK. The previous hardcoded /tmp/flutter/bin/cache/...
/// path worked on one machine and nowhere else, where it threw a
/// PathNotFoundException that reads like an app defect.
String materialIconsPath() {
  const rel = 'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final tried = <String>[];
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null && root.isNotEmpty) {
    final p = '$root/$rel';
    if (File(p).existsSync()) return p;
    tried.add(p);
  }
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final p = '${dir.path}/$rel';
    if (File(p).existsSync()) return p;
    tried.add(p);
    final up = dir.parent;
    if (up.path == dir.path) break;
    dir = up;
  }
  throw StateError('MaterialIcons-Regular.otf not found. Looked in: $tried');
}
