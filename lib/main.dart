import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/repository.dart';
import 'data/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await ContentRepository.load();
  final storage = await Storage.load();
  runApp(MealPlanApp(repo: repo, storage: storage));
}
