import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

class ShakeService {
  static const double shakeThresholdGravity = 2.7; // ~2.7G
  static const int slopTimeMs = 500; // min interval between shakes

  StreamSubscription<AccelerometerEvent>? _sub;
  int _lastShakeTs = 0;

  Future<void> start({required void Function() onShake}) async {
    _sub?.cancel();
    _sub = SensorsPlatform.instance.accelerometerEventStream().listen((AccelerometerEvent event) {
      final double gX = event.x / 9.80665;
      final double gY = event.y / 9.80665;
      final double gZ = event.z / 9.80665;

      final double gForce = sqrt(gX * gX + gY * gY + gZ * gZ);
      if (gForce > shakeThresholdGravity) {
        final int now = DateTime.now().millisecondsSinceEpoch;
        if (_lastShakeTs + slopTimeMs < now) {
          _lastShakeTs = now;
          onShake();
        }
      }
    });
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }
}