// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hide_and_seek/screens/ble_test_screen.dart';

void main() {
  testWidgets('BLE test screen shows controls and all distance marks', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: BleTestScreen()),
    );

    expect(find.text('BLE distance test'), findsOneWidget);
    expect(find.text('Advertise'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);
    expect(find.text('Mark 1 m'), findsOneWidget);
    expect(find.text('Mark 2 m'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    expect(find.text('Mark 3 m'), findsOneWidget);
    expect(find.text('Mark 5 m'), findsOneWidget);
    expect(find.text('Mark 10 m'), findsOneWidget);
    expect(
      find.textContaining('does not read or show location'),
      findsOneWidget,
    );
  });
}
