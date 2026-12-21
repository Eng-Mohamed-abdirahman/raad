import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:raad_core/raad_core.dart';
import 'package:raad_driver/location/driver_location_permissions.dart';

/// Explains and requests the location access needed for a trip.
class LocationPermissionScreen extends StatefulWidget {
  /// Creates a setup screen backed by [permissions].
  const LocationPermissionScreen({required this.permissions, super.key});

  /// The service used to read and request Android permissions.
  final DriverLocationPermissions permissions;

  @override
  State<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  late final AppLifecycleListener _lifecycle;
  DriverLocationStatus? _status;
  bool _busy = false;
  bool _failed = false;
  bool _requestedForeground = false;
  bool _requestedNotifications = false;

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

  void _refresh() => unawaited(_run());

  Future<void> _run([Future<void> Function()? action]) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });

    try {
      await action?.call();
      final status = await widget.permissions.read();
      if (!mounted) return;
      final notificationsHandled =
          status.notifications.isGranted ||
          status.notifications.isPermanentlyDenied ||
          _requestedNotifications;
      if (status.ready &&
          notificationsHandled &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
        return;
      }
      setState(() => _status = status);
    } on Object {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final somali =
        View.of(context).platformDispatcher.locale.languageCode == 'so';
    String words(String english, String so) => somali ? so : english;

    final status = _status;
    final padding = MediaQuery.paddingOf(context);
    if (status == null && !_failed) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    late final String title;
    late final String message;
    late final String primaryLabel;
    late final Future<void> Function()? primaryAction;
    var steps = <String>[];

    if (_failed || status == null) {
      title = words(
        'Couldn’t check location access',
        'Lama hubin karo gelitaanka goobta',
      );
      message = words(
        'Try again or come back later.',
        'Mar kale isku day ama dib u soo noqo.',
      );
      primaryLabel = words('Try again', 'Mar kale isku day');
      primaryAction = null;
    } else if (!status.foreground.isGranted) {
      final blocked =
          status.foreground.isPermanentlyDenied ||
          status.foreground.isRestricted;
      title = words('Allow location access', 'Oggolow gelitaanka goobta');
      final disclosure = words(
        'Raad shares the bus location with parents only while a trip '
            'is active.',
        'Raad waxay waalidiinta la wadaagtaa goobta baska keliya '
            'inta safarku socdo.',
      );
      final guidance = blocked
          ? words(
              'Open settings, then choose Location → Allow only while using '
                  'the app.',
              'Fur dejinta, kadib dooro Goobta → Oggolow keliya marka abka '
                  'la isticmaalayo.',
            )
          : _requestedForeground
          ? words(
              'Location was denied. You can try again.',
              'Goobta waa la diiday. Mar kale waad isku dayi kartaa.',
            )
          : words(
              'Choose “While using the app” to get started.',
              'Si aad u bilowdo, dooro “Marka abka la isticmaalayo”.',
            );
      message = '$disclosure $guidance';
      primaryLabel = blocked
          ? words('Open settings', 'Fur dejinta')
          : words('Allow location', 'Oggolow goobta');
      primaryAction = blocked
          ? widget.permissions.openSettings
          : () async {
              _requestedForeground = true;
              await widget.permissions.requestForeground();
            };
    } else if (!status.background.isGranted) {
      final blocked =
          status.background.isPermanentlyDenied ||
          status.background.isRestricted;
      final usesDialog = status.backgroundUsesDialog && !blocked;
      title = words(
        'Allow location “all the time”',
        'Oggolow goobta “mar walba”',
      );
      message = words(
        'Raad Driver sends the bus position every 10–15 seconds during '
            'a trip — even with the screen off. Location is never collected '
            'outside a trip.',
        'Raad Driver waxay dirtaa goobta baska 10–15 ilbiriqsi kasta '
            'inta safarku socdo, xitaa marka shaashaddu dansan tahay. '
            'Goobta lama ururiyo marka safar aanu socon.',
      );
      steps = usesDialog
          ? [words('Choose Allow all the time', 'Dooro Oggolow mar walba')]
          : [
              words('Tap Open settings', 'Taabo Fur dejinta'),
              words(
                'Location → Allow all the time',
                'Goobta → Oggolow mar walba',
              ),
              words(
                'Battery → Don’t optimise Raad Driver',
                'Baytariga → Ha xaddidin Raad Driver',
              ),
            ];
      primaryLabel = usesDialog
          ? words('Allow background location', 'Oggolow goobta mar walba')
          : words('Open settings', 'Fur dejinta');
      primaryAction = blocked
          ? widget.permissions.openSettings
          : widget.permissions.requestBackground;
    } else if (!status.gpsEnabled) {
      title = words('Turn on location services', 'Daar adeegyada goobta');
      message = words(
        'Turn on your phone’s location services so Raad can find the bus '
            'during a trip.',
        'Daar adeegyada goobta ee taleefanka si Raad u ogaato goobta baska '
            'inta safarku socdo.',
      );
      primaryLabel = words('Open location settings', 'Fur dejinta goobta');
      primaryAction = widget.permissions.openGpsSettings;
    } else {
      title = words('Allow trip notifications', 'Oggolow ogeysiisyada safarka');
      message = words(
        'Notifications show when Raad is sharing the bus location '
            'during a trip.',
        'Ogeysiisyadu waxay kuu sheegaan marka Raad ay wadaagayso '
            'goobta baska inta safarku socdo.',
      );
      primaryLabel = words('Allow notifications', 'Oggolow ogeysiisyada');
      primaryAction = () async {
        await widget.permissions.requestNotifications();
        _requestedNotifications = true;
      };
    }

    return Scaffold(
      backgroundColor: RaadColors.bgApp,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    RaadSpace.s6,
                    math.max(RaadSpace.s6, 88 - padding.top),
                    RaadSpace.s6,
                    math.max(RaadSpace.s3, RaadSpace.s8 - padding.bottom),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          width: 96,
                          height: 96,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: RaadColors.yellow100,
                            shape: BoxShape.circle,
                          ),
                          child: SvgPicture.asset(
                            'assets/location_permission/pin.svg',
                            width: 40,
                            height: 40,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: RaadSpace.s4),
                      Text(
                        title,
                        style: RaadText.h1.copyWith(
                          color: RaadColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: RaadSpace.s4),
                      Text(
                        message,
                        style: RaadText.body.copyWith(
                          color: RaadColors.textSecondary,
                        ),
                      ),
                      if (steps.isNotEmpty) ...[
                        const SizedBox(height: RaadSpace.s4),
                        _SettingsSteps(steps),
                      ],
                      const SizedBox(height: RaadSpace.s2),
                      const Spacer(),
                      Center(
                        child: TextButton(
                          onPressed: _busy
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: Text(words('Not now', 'Hadda maya')),
                        ),
                      ),
                      RaadButton(
                        label: primaryLabel,
                        labelStyle: RaadText.title.copyWith(height: 1.25),
                        size: RaadButtonSize.lg,
                        expand: true,
                        leading: SvgPicture.asset(
                          'assets/location_permission/arrow.svg',
                          width: 20,
                          height: 20,
                          excludeFromSemantics: true,
                        ),
                        onPressed: _busy
                            ? null
                            : () => unawaited(_run(primaryAction)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsSteps extends StatelessWidget {
  const _SettingsSteps(this.steps);

  final List<String> steps;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: RaadColors.bgSurface,
      border: Border.all(color: RaadColors.borderSubtle),
      borderRadius: BorderRadius.circular(RaadRadius.lg),
      boxShadow: RaadShadows.e1,
    ),
    child: Padding(
      padding: const EdgeInsets.all(RaadSpace.s4 + 1),
      child: Column(
        spacing: RaadSpace.s3,
        children: [
          for (final (index, step) in steps.indexed)
            Row(
              spacing: RaadSpace.s3,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: RaadColors.navy900,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${index + 1}',
                    style: RaadText.title.copyWith(
                      fontSize: 13,
                      height: 16 / 13,
                      color: RaadColors.yellow300,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    step,
                    style: RaadText.title.copyWith(
                      fontSize: 14,
                      height: 20 / 14,
                      color: RaadColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}
