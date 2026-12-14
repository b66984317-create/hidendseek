import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:universal_ble/universal_ble.dart';

import '../ble/ble_rssi_window.dart';

class BleTestScreen extends StatefulWidget {
  const BleTestScreen({super.key});

  static const String serviceUuid = '56e6b80a-5011-4a7c-ae34-7b08bb4fa201';
  static const List<int> testDistances = [1, 2, 3, 5, 10];
  static const _channel = MethodChannel('hide_and_seek/ble_test');

  @override
  State<BleTestScreen> createState() => _BleTestScreenState();
}

class _BleTestScreenState extends State<BleTestScreen> {
  final _rssiWindow = BleRssiWindow();
  final Map<int, double> _markedAverages = {};
  StreamSubscription<BleDevice>? _scanSubscription;
  Timer? _elapsedTimer;
  DateTime? _scanStartedAt;
  DateTime? _lastReadingAt;
  int? _latestRssi;
  int _elapsedSeconds = 0;
  bool _scanning = false;
  bool _advertising = false;
  bool _busy = false;
  bool _bleTouched = false;
  String? _message;

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _scanSubscription?.cancel();
    if (_bleTouched) unawaited(_stopBle());
    super.dispose();
  }

  Future<bool> _prepareBluetooth({required bool checkLocationServices}) async {
    try {
      await UniversalBle.requestPermissions(withAndroidFineLocation: false);
    } catch (error) {
      _showMessage(_permissionMessage(error));
      return false;
    }

    if (checkLocationServices) {
      try {
        final locationEnabled = await BleTestScreen._channel.invokeMethod<bool>(
          'legacyLocationServicesEnabled',
        );
        if (locationEnabled == false) {
          _showMessage(
            'Turn on Location services to scan for BLE devices on Android 11 and earlier. No location is read or shown.',
          );
          return false;
        }
      } on MissingPluginException {
        _showMessage('Unable to check Android Location services.');
        return false;
      } on PlatformException {
        _showMessage('Unable to check Android Location services.');
        return false;
      }
    }

    final state = await UniversalBle.getBluetoothAvailabilityState();
    if (state != AvailabilityState.poweredOn) {
      _showMessage(_bluetoothMessage(state));
      return false;
    }
    return true;
  }

  Future<void> _advertise() async {
    if (_busy || _advertising) return;
    _bleTouched = true;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      if (!await _prepareBluetooth(checkLocationServices: false)) return;
      final capabilities = await UniversalBlePeripheral.getCapabilities();
      if (!capabilities.supportsPeripheralMode) {
        _showMessage(
          'This phone cannot advertise as a BLE device. Try another phone.',
        );
        return;
      }
      final readiness = await UniversalBlePeripheral.getAvailabilityState();
      if (readiness == PeripheralReadinessState.bluetoothOff) {
        _showMessage('Bluetooth is off. Turn it on, then try again.');
        return;
      }
      if (readiness == PeripheralReadinessState.unauthorized) {
        _showMessage(
          'Bluetooth permission denied. Allow Nearby devices, then try again.',
        );
        return;
      }
      if (readiness != PeripheralReadinessState.ready) {
        _showMessage(
          'This phone cannot advertise as a BLE device. Try another phone.',
        );
        return;
      }

      final services = await UniversalBlePeripheral.getServices();
      if (!services.contains(BleTestScreen.serviceUuid)) {
        await UniversalBlePeripheral.addService(
          BlePeripheralService(
            uuid: BleTestScreen.serviceUuid,
            characteristics: [
              BlePeripheralCharacteristic(
                uuid: '56e6b80a-5011-4a7c-ae34-7b08bb4fa202',
                properties: [CharacteristicProperty.read],
                permissions: [PeripheralAttributePermission.readable],
                value: Uint8List.fromList([1]),
              ),
            ],
          ),
        );
      }
      await UniversalBlePeripheral.startAdvertising(
        services: [BleTestScreen.serviceUuid],
      );
      if (mounted) {
        setState(() {
          _advertising = true;
          _message = 'Advertising test service.';
        });
      }
    } catch (error) {
      _showMessage(_advertisingMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scan() async {
    if (_busy || _scanning) return;
    _bleTouched = true;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      if (!await _prepareBluetooth(checkLocationServices: true)) return;
      _scanSubscription ??= UniversalBle.scanStream.listen(
        _onScanResult,
        onError: (Object error) {
          if (mounted) _showMessage(_scanErrorMessage(error));
        },
      );
      _rssiWindow.clear();
      _lastReadingAt = null;
      _latestRssi = null;
      _elapsedSeconds = 0;
      _scanStartedAt = DateTime.now();
      await UniversalBle.startScan(
        scanFilter: ScanFilter(withServices: [BleTestScreen.serviceUuid]),
      );
      if (mounted) {
        setState(() {
          _scanning = true;
          _message = 'Scanning for the test service.';
        });
      }
      _elapsedTimer?.cancel();
      _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          _elapsedSeconds = _lastReadingAt == null
              ? DateTime.now().difference(_scanStartedAt!).inSeconds
              : DateTime.now().difference(_lastReadingAt!).inSeconds;
        });
      });
    } catch (error) {
      _showMessage(_scanErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onScanResult(BleDevice device) {
    final hasTestService = device.services.any(
      (service) => service.toLowerCase() == BleTestScreen.serviceUuid,
    );
    if (!hasTestService || device.rssi == null || !mounted) return;
    setState(() {
      _latestRssi = device.rssi;
      _rssiWindow.add(device.rssi!);
      _lastReadingAt = DateTime.now();
      _elapsedSeconds = 0;
    });
  }

  void _markDistance(int metres) {
    final average = _rssiWindow.average;
    if (average == null) {
      _showMessage('Wait for a BLE reading before marking this distance.');
      return;
    }
    setState(() {
      _markedAverages[metres] = average;
      _message = 'Saved the $metres m average for this test.';
    });
  }

  Future<void> _stop() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    await _stopBle();
    if (mounted) {
      setState(() {
        _scanning = false;
        _advertising = false;
        _message = 'Stopped scanning and advertising.';
        _busy = false;
      });
    }
  }

  Future<void> _stopBle() async {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _scanStartedAt = null;
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    try {
      if (await UniversalBle.isScanning()) await UniversalBle.stopScan();
    } catch (_) {
      // Stop should still attempt to turn off advertising if scan stop fails.
    }
    try {
      await UniversalBlePeripheral.stopAdvertising();
    } catch (_) {
      // Advertising may already be off or unavailable on this phone.
    }
  }

  void _showMessage(String message) {
    if (mounted) setState(() => _message = message);
  }

  String _bluetoothMessage(AvailabilityState state) => switch (state) {
    AvailabilityState.poweredOff =>
      'Bluetooth is off. Turn it on, then try again.',
    AvailabilityState.unauthorized =>
      'Bluetooth permission denied. Allow Nearby devices, then try again.',
    AvailabilityState.unsupported =>
      'This phone does not support Bluetooth Low Energy.',
    _ => 'Bluetooth is not ready. Check it and try again.',
  };

  String _permissionMessage(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('denied') || text.contains('permission')) {
      return 'Bluetooth permission denied. Allow Nearby devices. Android 11 and earlier also need Location permission.';
    }
    return 'Could not request Bluetooth permission: $error';
  }

  String _advertisingMessage(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('advertise permission denied') ||
        text.contains('permission denied')) {
      return 'Advertising permission denied. Allow Nearby devices, then try again.';
    }
    if (text.contains('unsupported') || text.contains('not-supported')) {
      return 'This phone cannot advertise as a BLE device. Try another phone.';
    }
    return 'Could not start BLE advertising: $error';
  }

  String _scanErrorMessage(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('denied') || text.contains('permission')) {
      return 'Bluetooth permission denied. Allow Nearby devices. Android 11 and earlier also need Location permission.';
    }
    if (text.contains('bluetooth') && text.contains('off')) {
      return 'Bluetooth is off. Turn it on, then try again.';
    }
    return 'Could not scan for BLE devices: $error';
  }

  @override
  Widget build(BuildContext context) {
    final average = _rssiWindow.average;
    final signalLost = _scanning && _elapsedSeconds >= 4;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('BLE distance test')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Use two phones: advertise on one and scan on the other. Keep the phones at the marked distance.',
              style: TextStyle(color: Color(0xffbac8bd)),
            ),
            const SizedBox(height: 12),
            SelectableText(
              'Test service UUID: ${BleTestScreen.serviceUuid}',
              style: const TextStyle(color: Color(0xffbac8bd), fontSize: 12),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: _busy || _advertising ? null : _advertise,
                  icon: const Icon(Icons.bluetooth_searching),
                  label: Text(_advertising ? 'Advertising' : 'Advertise'),
                ),
                FilledButton.icon(
                  onPressed: _busy || _scanning ? null : _scan,
                  icon: const Icon(Icons.bluetooth),
                  label: Text(_scanning ? 'Scanning' : 'Scan'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _stop,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                ),
              ],
            ),
            if (_busy) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            if (_message != null) ...[
              const SizedBox(height: 12),
              Text(
                _message!,
                style: TextStyle(
                  color:
                      _message!.contains('denied') ||
                          _message!.contains('Could not') ||
                          _message!.contains('cannot') ||
                          _message!.contains('off') ||
                          _message!.contains('Unable')
                      ? colors.error
                      : const Color(0xffd2f36b),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _section(
              title: 'Live readings',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _metric('Latest raw RSSI', _formatRssi(_latestRssi)),
                  _metric('Average (last 10)', _formatAverage(average)),
                  _metric('Lowest (last 10)', _formatRssi(_rssiWindow.lowest)),
                  _metric(
                    'Highest (last 10)',
                    _formatRssi(_rssiWindow.highest),
                  ),
                  _metric(
                    'Seconds since last reading',
                    _scanning || _lastReadingAt != null
                        ? '$_elapsedSeconds s'
                        : '—',
                  ),
                  if (signalLost)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Signal lost',
                        style: TextStyle(
                          color: Color(0xffff8a80),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (_scanning && _lastReadingAt == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Waiting for a matching BLE device…',
                        style: TextStyle(color: Color(0xffbac8bd)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _section(
              title: 'Mark distance readings',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'At each distance, tap Mark to save the current average of the last 10 readings.',
                    style: TextStyle(color: Color(0xffbac8bd)),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final metres in BleTestScreen.testDistances)
                        OutlinedButton(
                          onPressed: () => _markDistance(metres),
                          child: Text('Mark $metres m'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (final metres in BleTestScreen.testDistances)
                    _metric(
                      '$metres m saved average',
                      _formatAverage(_markedAverages[metres]),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'RSSI is approximate and can change with phone position, walls, pockets and hardware. This screen does not read or show location.',
              style: TextStyle(color: Color(0xffbac8bd), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({required String title, required Widget child}) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xff1c2a22),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xff526459)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xfff5f2e8),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );

  Widget _metric(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: Color(0xffbac8bd))),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xfff5f2e8),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  String _formatRssi(int? value) => value == null ? '—' : '$value dBm';

  String _formatAverage(double? value) =>
      value == null ? '—' : '${value.toStringAsFixed(1)} dBm';
}
