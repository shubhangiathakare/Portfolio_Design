import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationService {
  StreamSubscription<Position>? _subscription;

  Future<Position> getCurrentLocation() async {
    final hasPermission = await _ensurePermission();
    if (!hasPermission) {
      throw Exception('Location permission denied');
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
      ),
    );
  }

  Future<bool> _ensurePermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;
    return true;
  }

  Future<StreamSubscription<Position>> startLocationUpdates({
    Duration interval = const Duration(seconds: 10),
    required void Function(Position) onUpdate,
  }) async {
    final hasPermission = await _ensurePermission();
    if (!hasPermission) throw Exception('No location permission');

    _subscription?.cancel();

    final positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 0,
      ),
    );

    // Throttle updates manually to roughly the chosen interval
    DateTime lastEmit = DateTime.fromMillisecondsSinceEpoch(0);
    _subscription = positionStream.listen((pos) {
      final now = DateTime.now();
      if (now.difference(lastEmit) >= interval) {
        lastEmit = now;
        onUpdate(pos);
      }
    });
    return _subscription!;
  }

  Future<void> stopLocationUpdates() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}