import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:raad_core/raad_core.dart';
import 'package:raad_driver/location/driver_location_permissions.dart';
import 'package:raad_driver/main.dart';

class _Permissions extends DriverLocationPermissions {
  final actions = <String>[];
  PermissionStatus foreground = PermissionStatus.denied;
  PermissionStatus background = PermissionStatus.denied;
  PermissionStatus notifications = PermissionStatus.denied;
  PermissionStatus nextForeground = PermissionStatus.granted;
  bool gpsEnabled = true;
  bool backgroundUsesDialog = false;

  @override
  bool get isSupported => true;

  @override
  Future<DriverLocationStatus> read() async => DriverLocationStatus(
    foreground: foreground,
    background: background,
    notifications: notifications,
    gpsEnabled: gpsEnabled,
    backgroundUsesDialog: backgroundUsesDialog,
  );

  @override
  Future<void> requestForeground() async {
    actions.add('foreground');
    foreground = nextForeground;
  }

  @override
  Future<void> requestBackground() async => actions.add('background');

  @override
  Future<void> requestNotifications() async {
    actions.add('notifications');
    notifications = PermissionStatus.granted;
  }

  @override
  Future<void> openSettings() async => actions.add('settings');

  @override
  Future<void> openGpsSettings() async => actions.add('gps');
}

Future<void> _loadHome(WidgetTester tester, _Permissions permissions) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: RaadTheme.light(),
      home: DriverHomeScreen(permissions: permissions),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final button = find.text(label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _resume(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('asks for foreground, background, then notifications', (
    tester,
  ) async {
    final permissions = _Permissions();
    await _loadHome(tester, permissions);
    expect(permissions.actions, isEmpty);
    await _tap(tester, 'Set up location');
    await _tap(tester, 'Allow location');
    expect(find.text('Allow location “all the time”'), findsOneWidget);
    await _tap(tester, 'Open settings');
    expect(permissions.actions, ['foreground', 'background']);

    permissions.background = PermissionStatus.granted;
    await _resume(tester);
    await _tap(tester, 'Allow notifications');
    expect(permissions.actions, ['foreground', 'background', 'notifications']);
    expect(find.text('Set up location'), findsNothing);
  });

  testWidgets('offers retry after denial and settings after permanent denial', (
    tester,
  ) async {
    final permissions = _Permissions()
      ..nextForeground = PermissionStatus.denied;
    await _loadHome(tester, permissions);
    await _tap(tester, 'Set up location');
    await _tap(tester, 'Allow location');
    expect(find.textContaining('Location was denied'), findsOneWidget);
    expect(find.text('Allow location'), findsOneWidget);

    permissions.nextForeground = PermissionStatus.permanentlyDenied;
    await _tap(tester, 'Allow location');
    expect(
      find.textContaining('Allow only while using the app'),
      findsOneWidget,
    );
    await _tap(tester, 'Open settings');
    expect(permissions.actions, ['foreground', 'foreground', 'settings']);
    await _tap(tester, 'Not now');
    expect(find.text('Set up location'), findsOneWidget);
  });

  testWidgets('describes the Android 10 background permission dialog', (
    tester,
  ) async {
    final permissions = _Permissions()
      ..foreground = PermissionStatus.granted
      ..backgroundUsesDialog = true;
    await _loadHome(tester, permissions);
    await _tap(tester, 'Set up location');
    expect(find.text('Choose Allow all the time'), findsOneWidget);
    await _tap(tester, 'Allow background location');
    expect(permissions.actions, ['background']);
  });

  testWidgets('rechecks GPS on return and app permissions after revocation', (
    tester,
  ) async {
    final permissions = _Permissions()
      ..foreground = PermissionStatus.granted
      ..background = PermissionStatus.granted
      ..notifications = PermissionStatus.granted
      ..gpsEnabled = false;
    await _loadHome(tester, permissions);
    await _tap(tester, 'Set up location');
    expect(find.text('Turn on location services'), findsOneWidget);
    await _tap(tester, 'Open location settings');
    expect(permissions.actions, ['gps']);
    permissions.gpsEnabled = true;
    await _resume(tester);
    expect(find.text('Set up location'), findsNothing);

    permissions.background = PermissionStatus.denied;
    await _resume(tester);
    await _tap(tester, 'Set up location');
    expect(find.text('Allow location “all the time”'), findsOneWidget);
  });

  testWidgets('uses Somali explanation and actions for a Somali device', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('so');
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
    final permissions = _Permissions()..foreground = PermissionStatus.granted;
    await _loadHome(tester, permissions);
    await _tap(tester, 'Deji gelitaanka goobta');
    expect(find.text('Oggolow goobta “mar walba”'), findsOneWidget);
    expect(find.text('Fur dejinta'), findsOneWidget);
  });
}
