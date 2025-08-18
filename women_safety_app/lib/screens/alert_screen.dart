import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../services/sos_orchestrator.dart';

class AlertScreen extends StatelessWidget {
  static const String routeName = '/alert';
  const AlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Active')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appState.sosActive ? 'Sharing live location…' : 'SOS inactive',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Text('Live Map here'),
              ),
            ),
            const SizedBox(height: 12),
            const _RecordingStatus(),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () async {
                await SosOrchestrator.stopSos(context);
                if (context.mounted) Navigator.of(context).pop();
              },
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('Stop SOS'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordingStatus extends StatelessWidget {
  const _RecordingStatus();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.black.withOpacity(0.05),
      ),
      child: const Row(
        children: [
          Icon(Icons.videocam, color: Colors.red),
          SizedBox(width: 8),
          Text('Recording & uploading evidence…'),
        ],
      ),
    );
  }
}