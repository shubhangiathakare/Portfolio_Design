import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

class SettingsScreen extends StatelessWidget {
  static const String routeName = '/settings';
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            value: appState.shakeEnabled,
            title: const Text('Shake to Activate'),
            onChanged: (v) => context.read<AppState>().setShakeEnabled(v),
          ),
          const SizedBox(height: 12),
          Text('Emergency message', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: appState.customEmergencyMessage,
            maxLines: 3,
            onChanged: (v) => context.read<AppState>().setCustomEmergencyMessage(v),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Your default SOS message',
            ),
          ),
        ],
      ),
    );
  }
}