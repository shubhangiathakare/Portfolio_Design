import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class WearableService {
  StreamSubscription<List<ScanResult>>? _scanSub;

  Future<void> startListeningForButton({
    required void Function() onPressed,
    String? deviceNamePrefix,
  }) async {
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));

    _scanSub = FlutterBluePlus.scanResults.listen((results) async {
      for (final r in results) {
        final String name = r.device.platformName;
        if (deviceNamePrefix != null && !name.startsWith(deviceNamePrefix)) {
          continue;
        }
        await FlutterBluePlus.stopScan();
        await r.device.connect(timeout: const Duration(seconds: 10));
        // This is a placeholder. Real implementation would discover services and subscribe
        // to a characteristic notification that represents the button press.
        onPressed();
        break;
      }
    });
  }

  Future<void> stop() async {
    await _scanSub?.cancel();
    _scanSub = null;
  }
}