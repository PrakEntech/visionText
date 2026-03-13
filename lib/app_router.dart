import 'package:flutter/material.dart';

import 'views/intro_screen.dart';
import 'views/distance_calibration_screen.dart';
import 'views/text_test_screen.dart';
import 'views/result_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const IntroScreen());
        
      case '/calibrate':
        return MaterialPageRoute(builder: (_) => const DistanceCalibrationScreen());
        
      case '/test':
        final distanceCm = settings.arguments as double? ?? 40.0;
        return MaterialPageRoute(
          builder: (_) => TextTestScreen(distanceCm: distanceCm),
        );
        
      case '/result':
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        final distanceCm = args['distanceCm'] as double? ?? 40.0;
        final minFontSize = args['minFontSize'] as double? ?? 14.0;
        
        return MaterialPageRoute(
          builder: (_) => ResultScreen(
            distanceCm: distanceCm,
            minFontSize: minFontSize,
          ),
        );
        
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
