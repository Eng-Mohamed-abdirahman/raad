import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:raad_core/raad_core.dart';
import 'package:raad_driver/location/driver_location_permissions.dart';
import 'package:raad_driver/location/location_permission_screen.dart';

void main() {
  runApp(const RaadDriverApp());
}

/// The root widget for the Raad driver application.
class RaadDriverApp extends StatelessWidget {
  /// Creates the Raad driver application.
  const RaadDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Raad Driver',
      theme: RaadTheme.light(),
      debugShowCheckedModeBanner: false,
      home: const DriverHomeScreen(),
    );
  }
}

/// The primary screen shown by the Raad driver application.
class DriverHomeScreen extends StatefulWidget {
  /// Creates the driver home screen.
  const DriverHomeScreen({
    super.key,
    this.permissions = const DriverLocationPermissions(),
  });

  /// The Android permission service used to decide if setup is needed.
  final DriverLocationPermissions permissions;

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _refresh();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() => unawaited(_readLocationStatus());

  Future<void> _readLocationStatus() async {
    if (!widget.permissions.isSupported) return;
    try {
      final status = await widget.permissions.read();
      if (mounted) setState(() => _ready = status.ready);
    } on Object {
      if (mounted) setState(() => _ready = false);
    }
  }

  Future<void> _openLocationSetup() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            LocationPermissionScreen(permissions: widget.permissions),
      ),
    );
    if (mounted) await _readLocationStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // The navy tile helps drivers distinguish this app from the parent app.
        leading: const Padding(
          padding: EdgeInsets.all(12),
          child: RaadMark(navyTile: true),
        ),
        title: const Text('Raad Driver'),
        actions: [
          if (kDebugMode)
            IconButton(
              tooltip: 'Design system',
              icon: const RaadIcon(RaadIcons.layers, color: RaadColors.white),
              onPressed: () =>
                  Navigator.of(
                    context,
                  ).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RaadDesignSystemScreen(),
                    ),
                  ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(RaadSpace.s5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Raad Driver', style: RaadText.h1),
            const SizedBox(height: RaadSpace.s2),
            Text(
              'Trips, stops and location sharing come next.',
              style: RaadText.body.copyWith(color: RaadColors.textSecondary),
            ),
            if (widget.permissions.isSupported && !_ready) ...[
              const SizedBox(height: RaadSpace.s6),
              RaadButton(
                label:
                    View.of(context).platformDispatcher.locale.languageCode ==
                        'so'
                    ? 'Deji gelitaanka goobta'
                    : 'Set up location',
                onPressed: _openLocationSetup,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
