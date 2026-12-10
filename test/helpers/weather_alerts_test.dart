import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/weather_alerts.dart';

// One test per row of the table in docs/technical/weather-plan.md ("2.
// Updates and cancels"), as dm-rules.md does, then the cases around it.
void main() {
  final t0 = DateTime(2026, 11, 18, 16);
  DateTime at(int minutes) => t0.add(Duration(minutes: minutes));

  String warning({
    String act = 'new',
    String id = 'K7Q2',
    String expires = '2026-11-18 16:45',
    String level = 'W',
  }) =>
      'Alert: Tornado Warning\nexpires=$expires\nwx=TO.$level\nid=$id\n'
      'act=$act';

  AlertCopy copy(
    String messageId,
    String text, {
    int minutes = 0,
    bool outgoing = false,
    String? name = 'NWSBot',
    bool server = true,
  }) => AlertCopy(
    messageId: messageId,
    text: text,
    timestamp: at(minutes),
    isOutgoing: outgoing,
    senderName: name,
    serverPost: server,
  );

  Map<String, AlertState> resolve(AlertChat chat, List<AlertCopy> copies) =>
      WeatherAlerts.resolve(chat, copies);

  for (final chat in [AlertChat.direct, AlertChat.room]) {
    group('${chat.name}: every copy counts', () {
      test(
        'new / upd: the newest pins; older copies read Updated and grey',
        () {
          final s = resolve(chat, [
            copy('a', warning(), minutes: 0),
            copy('b', warning(act: 'upd'), minutes: 10),
          ]);
          expect(s['b']!.pins, isTrue);
          expect(s['b']!.done, isFalse);
          expect(s['a']!.pins, isFalse);
          expect(s['a']!.updatedAt, at(10));
          expect(s['a']!.done, isTrue);
        },
      );

      test('can: every copy reads Cancelled and greys; nothing pins', () {
        final s = resolve(chat, [
          copy('a', warning(), minutes: 0),
          copy('b', warning(act: 'upd'), minutes: 5),
          copy('c', warning(act: 'can'), minutes: 12),
        ]);
        for (final id in ['a', 'b', 'c']) {
          expect(s[id]!.pins, isFalse, reason: id);
          expect(s[id]!.cancelledAt, at(12), reason: id);
          expect(s[id]!.done, isTrue, reason: id);
        }
      });

      test("test: its own card reads Test and greys; it doesn't touch the "
          'others', () {
        final s = resolve(chat, [
          copy('a', warning(), minutes: 0),
          copy('t', warning(act: 'test'), minutes: 10),
        ]);
        expect(s['t']!.test, isTrue);
        expect(s['t']!.done, isTrue);
        expect(s['t']!.pins, isFalse);
        expect(s['a']!.pins, isTrue);
        expect(s['a']!.updatedAt, isNull);
        expect(s['a']!.done, isFalse);
      });
    });
  }

  test('room member: a plain card that never pins; its act is ignored', () {
    final s = resolve(AlertChat.room, [
      copy('server', warning(), minutes: 0),
      copy('m1', warning(act: 'can'), minutes: 5, server: false),
      copy('m2', warning(act: 'test', id: 'X1'), minutes: 6, server: false),
      copy('m3', warning(id: 'X2'), minutes: 7, server: false),
    ]);
    expect(s['server']!.pins, isTrue, reason: "a member can't cancel it");
    expect(s['server']!.cancelledAt, isNull);
    for (final id in ['m1', 'm2', 'm3']) {
      expect(s[id]!.pins, isFalse, reason: id);
      expect(s[id]!.test, isFalse, reason: id);
      expect(s[id]!.done, isFalse, reason: id);
      expect(s[id]!.cancelledAt, isNull, reason: id);
    }
  });

  group('channel, same name', () {
    test('an upd that keeps or raises counts as in a DM', () {
      final s = resolve(AlertChat.channel, [
        copy('a', warning(level: 'A'), minutes: 0),
        copy('b', warning(act: 'upd', level: 'W'), minutes: 5),
        copy(
          'c',
          warning(act: 'upd', expires: '2026-11-18 17:30'),
          minutes: 10,
        ),
      ]);
      expect(s['c']!.pins, isTrue);
      expect(s['c']!.done, isFalse);
      expect(s['c']!.unverifiedFrom, isNull);
      expect(s['a']!.updatedAt, at(10));
      expect(s['b']!.updatedAt, at(10));
      expect(s['a']!.done && s['b']!.done, isTrue);
    });

    test(
      'an upd that ends it sooner: the copy before keeps pinning, marked',
      () {
        final s = resolve(AlertChat.channel, [
          copy('a', warning(), minutes: 0),
          copy(
            'b',
            warning(act: 'upd', expires: '2026-11-18 16:20'),
            minutes: 5,
          ),
        ]);
        expect(s['a']!.pins, isTrue);
        expect(s['a']!.until, DateTime(2026, 11, 18, 16, 45));
        expect(
          s['a']!.done,
          isFalse,
          reason: 'still in force: full colour, marked as doubted',
        );
        expect(s['a']!.unverifiedFrom, 'NWSBot');
        expect(s['a']!.unverifiedCancel, isFalse);
        expect(s['b']!.pins, isFalse);
        expect(s['b']!.done, isTrue);
      },
    );

    test('an upd that lowers the level is handled the same way', () {
      final s = resolve(AlertChat.channel, [
        copy('a', warning(), minutes: 0),
        copy('b', warning(act: 'upd', level: 'A'), minutes: 5),
      ]);
      expect(s['a']!.pins, isTrue);
      expect(s['a']!.unverifiedFrom, 'NWSBot');
      expect(s['b']!.pins, isFalse);
    });

    test('a can: the alert keeps pinning till its end, "Cancel from, not '
        'verified"', () {
      final s = resolve(AlertChat.channel, [
        copy('a', warning(), minutes: 0),
        copy('c', warning(act: 'can'), minutes: 5),
      ]);
      expect(s['a']!.pins, isTrue);
      expect(s['a']!.done, isFalse, reason: 'still in force');
      expect(s['a']!.unverifiedFrom, 'NWSBot');
      expect(s['a']!.unverifiedCancel, isTrue);
      expect(s['a']!.cancelledAt, isNull);
      expect(s['c']!.pins, isFalse);
      expect(s['c']!.done, isTrue);
    });

    test('a test: its own card only', () {
      final s = resolve(AlertChat.channel, [
        copy('a', warning(), minutes: 0),
        copy('t', warning(act: 'test'), minutes: 5),
      ]);
      expect(s['t']!.test, isTrue);
      expect(s['t']!.pins, isFalse);
      expect(s['a']!.pins, isTrue);
      expect(s['a']!.unverifiedFrom, isNull);
    });

    test('another name is another alert', () {
      final s = resolve(AlertChat.channel, [
        copy('a', warning(), minutes: 0),
        copy('c', warning(act: 'can'), minutes: 5, name: 'Spoofer'),
      ]);
      expect(s['a']!.pins, isTrue);
      expect(s['a']!.done, isFalse);
      expect(s['a']!.unverifiedFrom, isNull);
    });
  });

  for (final chat in AlertChat.values) {
    test(
      '${chat.name}: a can with no original loaded greys and never pins',
      () {
        final s = resolve(chat, [copy('c', warning(act: 'can'), minutes: 5)]);
        expect(s['c']!.pins, isFalse);
        expect(s['c']!.done, isTrue);
      },
    );
  }

  test('a cancel stored older than its original still ends it', () {
    final s = resolve(AlertChat.direct, [
      copy('c', warning(act: 'can'), minutes: 0),
      copy('a', warning(), minutes: 3),
    ]);
    expect(s['a']!.pins, isFalse);
    expect(s['a']!.cancelledAt, at(0));
  });

  test("an update after a cancel doesn't bring it back", () {
    final s = resolve(AlertChat.direct, [
      copy('a', warning(), minutes: 0),
      copy('c', warning(act: 'can'), minutes: 5),
      copy('u', warning(act: 'upd', expires: '2026-11-18 18:00'), minutes: 10),
    ]);
    expect(s['u']!.pins, isFalse);
    expect(s['u']!.cancelledAt, at(5));
  });

  test('copies more than 48 hours apart are different alerts; an alert '
      'pins 48 hours at most', () {
    final s = resolve(AlertChat.direct, [
      copy('a', warning(expires: '2026-11-25 12:00'), minutes: 0),
      copy('c', warning(act: 'can'), minutes: 49 * 60),
    ]);
    expect(s['a']!.pins, isTrue);
    expect(s['a']!.cancelledAt, isNull);
    expect(s['a']!.until, at(48 * 60));
    expect(s['c']!.done, isTrue);
  });

  test('without id= each alert stands alone; without expiry it never ends '
      'on time', () {
    final s = resolve(AlertChat.direct, [
      copy('a', 'Alert: Storm\nexpires=2026-11-18 17:00\nwx=SV.W'),
      copy('b', 'Alert: Storm\nexpires=2026-11-18 17:00\nwx=SV.W', minutes: 1),
      copy('c', 'Alert: battery low', minutes: 2),
    ]);
    expect(s['a']!.pins, isTrue);
    expect(s['b']!.pins, isTrue);
    expect(s['c']!.until, isNull, reason: 'no expiry: the bar never pins it');
  });

  test('a plain notice with id= updates too, without the 48-hour cap', () {
    final s = resolve(AlertChat.direct, [
      copy('a', 'Notice: Net\nexpires=2026-11-25\nid=N1'),
      copy(
        'b',
        'Notice: Net moved\nexpires=2026-11-25\nid=N1\nact=upd',
        minutes: 1,
      ),
      copy('p', 'Notice: no id', minutes: 2),
    ]);
    expect(s['b']!.pins, isTrue);
    expect(s['b']!.until, DateTime(2026, 11, 26));
    expect(s['a']!.updatedAt, at(1));
    expect(s.containsKey('p'), isFalse);
  });

  test('ties in time go to the later arrival', () {
    final s = resolve(AlertChat.direct, [
      copy('a', warning(), minutes: 0),
      copy('b', warning(act: 'upd'), minutes: 0),
    ]);
    expect(s['b']!.pins, isTrue);
    expect(s['a']!.updatedAt, at(0));
  });

  test('my copies and theirs are different senders in a DM', () {
    final s = resolve(AlertChat.direct, [
      copy('mine', warning(), minutes: 0, outgoing: true),
      copy('theirs', warning(act: 'can'), minutes: 1),
    ]);
    expect(s['mine']!.pins, isTrue);
  });

  test('a newer report with the same id replaces the older; reports go '
      'stale', () {
    final s = resolve(AlertChat.channel, [
      copy('r1', 'Weather: KOKC now\nt=14C\nid=OBS', minutes: 0),
      copy('r2', 'Weather: KOKC now\nt=15C\nid=OBS', minutes: 60),
      copy('r3', 'Weather: Tonight\n2026-11-18\nlo=7C', minutes: 61),
    ]);
    expect(s['r1']!.updatedAt, at(60));
    expect(s['r1']!.done, isTrue);
    expect(s['r2']!.done, isFalse);
    expect(s['r2']!.until, at(60 + 180));
    expect(s['r2']!.greyAt(at(60 + 179)), isFalse);
    expect(s['r2']!.greyAt(at(60 + 180)), isTrue);
    expect(s['r3']!.until, DateTime(2026, 11, 19));
    expect([s['r1'], s['r2'], s['r3']].any((x) => x!.pins), isFalse);
  });

  test('a dismissal covers the alert up to its level', () {
    final s = resolve(AlertChat.direct, [
      copy('watch', warning(level: 'A'), minutes: 0),
      copy('same', warning(act: 'upd', level: 'A'), minutes: 5),
      copy('raised', warning(act: 'upd', level: 'W'), minutes: 10),
    ]);
    expect(s['same']!.dismissedIn({'watch'}), isTrue);
    expect(s['raised']!.dismissedIn({'watch'}), isFalse);
    expect(s['raised']!.dismissedIn({'watch', 'raised'}), isTrue);
  });

  group('fixes from review', () {
    test('a cancel ends an alert for 48 hours, not for as long as the id is '
        'reused', () {
      final s = resolve(AlertChat.direct, [
        copy('a', warning(expires: '2026-11-22 16:00'), minutes: 0),
        copy(
          'c',
          warning(act: 'can', expires: '2026-11-22 16:00'),
          minutes: 60,
        ),
        copy('n', warning(expires: '2026-11-22 16:00'), minutes: 40 * 60),
        copy(
          'u',
          warning(act: 'upd', expires: '2026-11-22 16:00'),
          minutes: 80 * 60,
        ),
      ]);
      expect(
        s['n']!.cancelledAt,
        isNotNull,
        reason: 'within 48 h of the first',
      );
      expect(s['u']!.cancelledAt, isNull, reason: 'a new alert by then');
      expect(s['u']!.pins, isTrue);
    });

    test('in a channel, a weaker update followed by one that keeps the alert '
        'leaves the newest live and unmarked', () {
      final s = resolve(AlertChat.channel, [
        copy('a', warning(expires: '2026-11-18 18:00'), minutes: 0),
        copy(
          'b',
          warning(act: 'upd', expires: '2026-11-18 16:30'),
          minutes: 10,
        ),
        copy(
          'c',
          warning(act: 'upd', expires: '2026-11-18 19:00'),
          minutes: 20,
        ),
      ]);
      expect(s['c']!.pins, isTrue);
      expect(s['c']!.unverifiedFrom, isNull);
      expect(s['c']!.done, isFalse);
      expect(s['b']!.done, isTrue);
    });

    test('my own cancel in a channel counts in full', () {
      final s = resolve(AlertChat.channel, [
        copy('a', warning(), minutes: 0, outgoing: true, name: 'Me'),
        copy('c', warning(act: 'can'), minutes: 5, outgoing: true, name: 'Me'),
      ]);
      expect(s['a']!.pins, isFalse);
      expect(s['a']!.cancelledAt, at(5));
      expect(s['a']!.unverifiedFrom, isNull);
    });

    test('a plain notice that cancels, with no id=, greys and never pins', () {
      final s = resolve(AlertChat.direct, [
        copy('c', 'Notice: Net cancelled\nact=can', minutes: 0),
      ]);
      expect(s['c']!.pins, isFalse);
      expect(s['c']!.done, isTrue);
    });
  });
}
