import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers.dart';
import 'engine/shapes/shape_catalog.dart';

/// Loads only what the first screen needs. Sounds, ads and the store start
/// later, so a slow or missing network never holds the game up.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));
  final (prefs, shapes) = await (
    SharedPreferences.getInstance(),
    rootBundle.loadString('assets/shapes/shapes.json'),
  ).wait;

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        shapeCatalogProvider.overrideWithValue(ShapeCatalog.fromJson(shapes)),
      ],
      child: const ExitLinesApp(),
    ),
  );
}
