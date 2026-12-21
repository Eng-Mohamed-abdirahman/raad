import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

/// Reads and requests Android permissions without starting a location stream.
class DriverLocationPermissions {
  /// Creates the Android location permission service.
  const DriverLocationPermissions();

  static const _platform = MethodChannel('raad/driver_location');

  /// Whether the Android setup flow is available on this device.
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Reads the current permission and location-service state.
  Future<DriverLocationStatus> read() async => DriverLocationStatus(
    foreground: await Permission.locationWhenInUse.status,
    background: await Permission.locationAlways.status,
    notifications: await Permission.notification.status,
    gpsEnabled: await Geolocator.isLocationServiceEnabled(),
    backgroundUsesDialog: await _androidSdk == 29,
  );

  Future<int?> get _androidSdk => _platform.invokeMethod<int>('sdkInt');

  /// Requests location access while the app is in use.
  Future<void> requestForeground() async {
    await Permission.locationWhenInUse.request();
  }

  /// Requests background access using the UI provided by this Android version.
  Future<void> requestBackground() async {
    if (!await Permission.locationWhenInUse.isGranted) return;

    final sdk = await _androidSdk;
    if (sdk == null || sdk >= 30) {
      await openSettings();
    } else if (sdk == 29) {
      await Permission.locationAlways.request();
    }
  }

  /// Requests permission to show trip notifications.
  Future<void> requestNotifications() async {
    await Permission.notification.request();
  }

  /// Opens the app's system settings.
  Future<void> openSettings() async {
    if (!await openAppSettings()) throw StateError('Could not open settings');
  }

  /// Opens the system settings for device-wide location services.
  Future<void> openGpsSettings() async {
    if (!await Geolocator.openLocationSettings()) {
      throw StateError('Could not open location settings');
    }
  }
}

/// A snapshot of the driver app's Android location prerequisites.
class DriverLocationStatus {
  /// Creates the snapshot from the device's current settings.
  const DriverLocationStatus({
    required this.foreground,
    required this.background,
    required this.notifications,
    required this.gpsEnabled,
    this.backgroundUsesDialog = false,
  });

  /// Location access while the app is in use.
  final PermissionStatus foreground;

  /// Location access while the app is in the background.
  final PermissionStatus background;

  /// Permission to post optional trip notifications.
  final PermissionStatus notifications;

  /// Whether system location services are enabled.
  final bool gpsEnabled;

  /// Whether Android offers background access via a permission dialog.
  final bool backgroundUsesDialog;

  /// Whether location can be used both in the foreground and background.
  bool get ready => foreground.isGranted && background.isGranted && gpsEnabled;
}
