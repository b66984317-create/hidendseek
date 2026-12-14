import 'dart:collection';

class BleRssiWindow {
  static const int capacity = 10;

  final Queue<int> _readings = ListQueue<int>();

  List<int> get readings => List.unmodifiable(_readings);

  double? get average => _readings.isEmpty
      ? null
      : _readings.reduce((a, b) => a + b) / _readings.length;

  int? get lowest =>
      _readings.isEmpty ? null : _readings.reduce((a, b) => a < b ? a : b);

  int? get highest =>
      _readings.isEmpty ? null : _readings.reduce((a, b) => a > b ? a : b);

  void add(int rssi) {
    if (_readings.length == capacity) _readings.removeFirst();
    _readings.addLast(rssi);
  }

  void clear() => _readings.clear();
}
