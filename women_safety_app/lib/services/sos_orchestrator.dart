import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'firebase_service.dart';
import 'location_service.dart';
import 'messaging_service.dart';
import 'recording_service.dart';

class SosOrchestrator {
  static StreamSubscription<Position>? _locSub;

  static Future<void> startSos(BuildContext context) async {
    final appState = context.read<AppState>();
    final locService = context.read<LocationService>();
    final recService = context.read<RecordingService>();
    final msgService = context.read<MessagingService>();
    final String customMessage = appState.customEmergencyMessage;

    appState.activateSos();

    // Start recording (fire-and-forget)
    unawaited(recService.startRecording());

    // Start location updates and send messages
    final Position initial = await locService.getCurrentLocation();
    await _broadcast(
      msgService: msgService,
      customMessage: customMessage,
      position: initial,
    );

    _locSub = await locService.startLocationUpdates(
      interval: const Duration(seconds: 15),
      onUpdate: (pos) async {
        if (!appState.sosActive) return;
        await _broadcast(
          msgService: msgService,
          customMessage: customMessage,
          position: pos,
        );
      },
    );

    // Log event start
    try {
      FirebaseService.sosEventsRef().push().set({
        'startedAt': DateTime.now().toIso8601String(),
        'lat': initial.latitude,
        'lng': initial.longitude,
      });
    } catch (_) {}
  }

  static Future<void> _broadcast({
    required MessagingService msgService,
    required String customMessage,
    required Position position,
  }) async {
    final String maps = msgService.buildMapsLink(
      latitude: position.latitude,
      longitude: position.longitude,
    );
    final String body = '$customMessage\n$maps';

    // Placeholders for where to send (to be wired to contacts later)
    final List<String> demoNumbers = ['+10000000000'];
    for (final n in demoNumbers) {
      try {
        await msgService.sendSmsViaIntent(n, body);
      } catch (_) {}
      try {
        await msgService.sendWhatsAppIntent(n, body);
      } catch (_) {}
    }
  }

  static Future<void> stopSos(BuildContext context) async {
    final appState = context.read<AppState>();
    final locService = context.read<LocationService>();
    final recService = context.read<RecordingService>();

    await _locSub?.cancel();
    await locService.stopLocationUpdates();
    _locSub = null;

    File? video;
    try {
      video = await recService.stopRecordingAndGetFile();
    } catch (_) {}

    // Upload recording if available
    if (video != null) {
      try {
        // In a real app, upload to Firebase Storage and link in DB
        // final storageRef = FirebaseStorage.instance.ref('evidence/${path.basename(video.path)}');
        // await storageRef.putFile(video);
      } catch (_) {}
    }

    appState.deactivateSos();
  }
}