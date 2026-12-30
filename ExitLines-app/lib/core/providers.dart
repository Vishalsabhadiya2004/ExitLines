import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/shapes/shape_catalog.dart';

/// Loaded once in main() before the app starts, then provided here.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Overridden in main()'),
);

final shapeCatalogProvider = Provider<ShapeCatalog>((ref) => throw UnimplementedError('Overridden in main()'));
