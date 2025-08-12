import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../services/location_service.dart';
import '../services/sos_orchestrator.dart';
import '../services/shake_service.dart';
import 'contacts_screen.dart';
import 'settings_screen.dart';
import 'alert_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  String _locationText = 'Locating…';
  final ShakeService _shakeService = ShakeService();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      lowerBound: 0.95,
      upperBound: 1.05,
    )..repeat(reverse: true);

    final locationService = context.read<LocationService>();
    locationService.getCurrentLocation().then((pos) {
      if (!mounted) return;
      setState(() {
        _locationText = 'Lat: ${pos.latitude.toStringAsFixed(5)}, Lng: ${pos.longitude.toStringAsFixed(5)}';
      });
    }).catchError((_) {
      if (!mounted) return;
      setState(() => _locationText = 'Location unavailable');
    });

    // Start shake listener
    _shakeService.start(onShake: () async {
      final appState = context.read<AppState>();
      if (!appState.shakeEnabled || appState.sosActive) return;
      await SosOrchestrator.startSos(context);
      if (!mounted) return;
      Navigator.of(context).pushNamed(AlertScreen.routeName);
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shakeService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    Future<void> handleSosTap() async {
      if (appState.sosActive) return;
      final navigator = Navigator.of(context);
      await SosOrchestrator.startSos(context);
      if (!mounted) return;
      navigator.pushNamed(AlertScreen.routeName);
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.secondary,
      appBar: AppBar(
        title: const Text('SafeAssist'),
        backgroundColor: theme.colorScheme.secondary,
        elevation: 0,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          ScaleTransition(
            scale: _pulseController,
            child: GestureDetector(
              onTap: handleSosTap,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'SOS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            appState.sosActive ? 'SOS active' : _locationText,
            style: theme.textTheme.bodyLarge,
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _BottomButton(
                  label: 'Contacts',
                  color: theme.colorScheme.tertiary,
                  onTap: () => Navigator.of(context).pushNamed(ContactsScreen.routeName),
                ),
                _BottomButton(
                  label: 'Settings',
                  color: theme.colorScheme.tertiary,
                  onTap: () => Navigator.of(context).pushNamed(SettingsScreen.routeName),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BottomButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}