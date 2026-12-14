import 'package:flutter_test/flutter_test.dart';
import 'package:hide_and_seek/ble/ble_rssi_window.dart';

void main() {
  test('RSSI window reports min, max and average for latest ten readings', () {
    final window = BleRssiWindow();
    for (final value in [-50, -60, -70]) {
      window.add(value);
    }

    expect(window.readings, [-50, -60, -70]);
    expect(window.average, -60);
    expect(window.lowest, -70);
    expect(window.highest, -50);

    for (var value = -71; value >= -78; value--) {
      window.add(value);
    }

    expect(window.readings, [-60, -70, -71, -72, -73, -74, -75, -76, -77, -78]);
    expect(window.average, closeTo(-72.6, 0.001));
    expect(window.lowest, -78);
    expect(window.highest, -60);
  });
}
