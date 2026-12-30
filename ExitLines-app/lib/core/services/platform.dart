import 'dart:io';

import 'package:flutter/foundation.dart';

/// Ads, billing and notifications only exist on phones (not in tests or on desktop).
bool get isPhone => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
