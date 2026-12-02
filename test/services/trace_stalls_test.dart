import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/timeout_helper.dart';
import 'package:meshtrax/services/trace_stalls.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('none seen: a busy channel\'s stall', () {
    expect(TraceStalls(prefs).allowanceMs, TimeoutHelper.cadCeilingMs);
  });

  test('a short stall keeps the busy channel\'s', () {
    TraceStalls(prefs).add(2753);
    expect(TraceStalls(prefs).allowanceMs, TimeoutHelper.cadCeilingMs);
  });

  test('fewer than ten: the slowest', () {
    final stalls = TraceStalls(prefs)
      ..add(900)
      ..add(9000)
      ..add(3000);
    expect(stalls.allowanceMs, 9000);
  });

  test('twenty: the two slowest are left out', () {
    final stalls = TraceStalls(prefs);
    for (var i = 1; i <= 20; i++) {
      stalls.add(i * 1000);
    }
    expect(stalls.allowanceMs, 18000);
  });

  test('keeps the last twenty, across restarts', () {
    final stalls = TraceStalls(prefs);
    for (var i = 1; i <= 25; i++) {
      stalls.add(i * 100);
    }
    expect(TraceStalls(prefs).stallsMs, [
      for (var i = 6; i <= 25; i++) i * 100,
    ]);
  });

  test('never over the cap; an answer faster than its legs is no stall', () {
    final stalls = TraceStalls(prefs)
      ..add(-300)
      ..add(55000);
    expect(stalls.stallsMs.first, 0);
    expect(stalls.allowanceMs, TimeoutHelper.maxTraceStallMs);
  });
}
