import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import 'analytics.dart';

class FirebaseAnalyticsAdapter implements Analytics {
  FirebaseAnalyticsAdapter(this._firebaseAnalytics);

  final FirebaseAnalytics _firebaseAnalytics;

  @override
  Future<void> track(AnalyticsEvent event) async {
    try {
      await _firebaseAnalytics.logEvent(
        name: event.name,
        parameters: event.parameters,
      );
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('Analytics event "${event.name}" failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }
}
