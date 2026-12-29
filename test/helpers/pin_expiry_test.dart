import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/pin_expiry.dart';
import 'package:meshtrax/models/app_settings.dart';

void main() {
  final now = DateTime.utc(2026, 2, 10, 12, 0);
  final hourAgo = now.subtract(const Duration(hours: 1));
  final yesterday = now.subtract(const Duration(days: 1));

  group('a pin without expires=', () {
    test('stays when pins aren\'t filtered, whatever its age', () {
      expect(PinExpiry.offMap(sentAt: yesterday, now: now), isFalse);
    });

    test('leaves when it arrived before the window', () {
      expect(
        PinExpiry.offMap(sentAt: yesterday, now: now, cutoff: hourAgo),
        isTrue,
      );
      expect(
        PinExpiry.offMap(
          sentAt: now.subtract(const Duration(minutes: 30)),
          now: now,
          cutoff: hourAgo,
        ),
        isFalse,
      );
    });

    test('counts its at=, not when it arrived', () {
      // Arrived just now about a camp yesterday.
      expect(
        PinExpiry.offMap(at: yesterday, sentAt: now, now: now, cutoff: hourAgo),
        isTrue,
      );
      // Arrived yesterday about a fair this evening.
      expect(
        PinExpiry.offMap(
          at: now.add(const Duration(hours: 6)),
          sentAt: yesterday,
          now: now,
          cutoff: hourAgo,
        ),
        isFalse,
      );
    });
  });

  group('a pin with expires=', () {
    test('leaves then, whatever the window says', () {
      final later = now.add(const Duration(hours: 3));
      expect(
        PinExpiry.offMap(
          expires: later,
          sentAt: yesterday,
          now: now,
          cutoff: hourAgo,
        ),
        isFalse,
      );
      expect(PinExpiry.offMap(expires: now, sentAt: now, now: now), isTrue);
      expect(PinExpiry.offMap(expires: hourAgo, sentAt: now, now: now), isTrue);
    });
  });

  group('the map\'s redraw for the next expiry', () {
    test('none ahead: no redraw', () {
      expect(PinExpiry.nextRedraw([], now), isNull);
      expect(PinExpiry.nextRedraw([null, hourAgo, now], now), isNull);
    });

    test('the soonest one ahead, a second past it', () {
      expect(
        PinExpiry.nextRedraw([
          now.add(const Duration(hours: 2)),
          null,
          hourAgo,
          now.add(const Duration(minutes: 10)),
        ], now),
        const Duration(minutes: 10, seconds: 1),
      );
    });

    test('at most a day at a time', () {
      expect(
        PinExpiry.nextRedraw([now.add(const Duration(days: 40))], now),
        PinExpiry.maxWait,
      );
    });
  });

  group('the Last Seen filter for pins (settings)', () {
    test('off by default, and for settings saved before it', () {
      expect(AppSettings().mapTimeFilterPins, isFalse);
      expect(AppSettings.fromJson({}).mapTimeFilterPins, isFalse);
    });

    test('kept when saved', () {
      final on = AppSettings(mapTimeFilterPins: true);
      expect(AppSettings.fromJson(on.toJson()).mapTimeFilterPins, isTrue);
      expect(on.copyWith(mapTimeFilterHours: 2).mapTimeFilterPins, isTrue);
    });

    test('no cutoff when pins aren\'t filtered, or for all time', () {
      expect(AppSettings(mapTimeFilterHours: 1).pinCutoff(now), isNull);
      expect(AppSettings(mapTimeFilterPins: true).pinCutoff(now), isNull);
    });

    test('the window\'s start when they are', () {
      expect(
        AppSettings(
          mapTimeFilterPins: true,
          mapTimeFilterHours: 1,
        ).pinCutoff(now),
        hourAgo,
      );
      expect(
        AppSettings(
          mapTimeFilterPins: true,
          mapTimeFilterHours: 0.25,
        ).pinCutoff(now),
        now.subtract(const Duration(minutes: 15)),
      );
    });
  });
}
