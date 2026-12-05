import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics.dart';
import 'firebase_analytics_adapter.dart';

final analyticsProvider = Provider<Analytics>(
  (ref) => FirebaseAnalyticsAdapter(FirebaseAnalytics.instance),
);
