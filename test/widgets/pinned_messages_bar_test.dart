import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/structured_message.dart';
import 'package:meshtrax/helpers/weather_alerts.dart';
import 'package:meshtrax/widgets/pinned_messages_bar.dart';

void main() {
  final now = DateTime(2026, 10, 20, 12);
  const pos = '47.070123, 15.440123';

  PinCandidate c(
    String id,
    String text, {
    int minutesAgo = 0,
    int index = 0,
    bool server = false,
  }) =>
      PinCandidate(
        id: id,
        text: text,
        timestamp: now.subtract(Duration(minutes: minutesAgo)),
        index: index,
        serverAuthored: server,
      );

  List<PinnedEntry> compute(
    List<PinCandidate> candidates, {
    Set<String> dismissed = const {},
    bool isRoom = false,
  }) =>
      PinnedMessagesBar.compute(
        candidates: candidates,
        dismissed: dismissed,
        isRoom: isRoom,
        now: now,
      );

  test('Location never pins, plain text never pins', () {
    expect(compute([c('a', 'Location: $pos'), c('b', 'hello')]), isEmpty);
  });

  test('every SOS pins, newest first, until dismissed', () {
    final both = [
      c('old', 'SOS: first\n$pos', minutesAgo: 30),
      c('new', 'SOS: second\n$pos', minutesAgo: 5),
    ];
    expect(compute(both).map((p) => p.id), ['new', 'old']);
    expect(compute(both, dismissed: {'new'}).map((p) => p.id), ['old']);
  });

  test('an SOS pins by its latest repeat, with that time, until cancelled',
      () {
    final repeated = PinCandidate(
      id: 'repeated',
      text: 'SOS: first\n$pos',
      timestamp: now.subtract(const Duration(minutes: 30)),
      index: 3,
      sosUpdatedAt: now.subtract(const Duration(minutes: 1)),
    );
    final pins = compute([
      repeated,
      c('newer', 'SOS: second\n$pos', minutesAgo: 5),
    ]);
    expect(pins.map((p) => p.id), ['repeated', 'newer'],
        reason: 'the one still repeating is the live one');
    expect(pins.first.at, now.subtract(const Duration(minutes: 1)));
    expect(pins.last.at, now.subtract(const Duration(minutes: 5)));

    final cancelled = PinCandidate(
      id: 'cancelled',
      text: 'SOS: first\n$pos',
      timestamp: now,
      index: 0,
      sosCancelled: true,
    );
    expect(compute([cancelled]), isEmpty);
  });

  test('an SOS pins days on: it never runs out by itself', () {
    final sos = PinnedMessagesBar.compute(
      candidates: [c('sos', 'SOS: help\n$pos')],
      dismissed: const {},
      isRoom: false,
      now: now.add(const Duration(days: 3)),
    ).single;
    expect(PinnedMessagesBar.stillPinned(sos, now.add(const Duration(days: 3))),
        isTrue);
    expect(PinnedMessagesBar.nextChange([sos]), isNull);
  });

  test('every upcoming event pins, soonest first; past events do not', () {
    final pins = compute([
      c('past', 'Event: Done\n2026-10-19 10:00-11:00'),
      c('later', 'Event: Later\n2026-10-25 10:00', minutesAgo: 30),
      c('soon', 'Event: Soon\n2026-10-21 18:00', minutesAgo: 40),
    ]);
    expect(pins.map((p) => p.id), ['soon', 'later']);
  });

  test('an event still running pins; one without an end lasts an hour', () {
    expect(
      compute([c('a', 'Event: Now\n2026-10-20 11:30')]).map((p) => p.id),
      ['a'],
    );
    expect(compute([c('a', 'Event: Earlier\n2026-10-20 10:30')]), isEmpty);
    expect(
      compute([c('a', 'Event: Today\n2026-10-20')]).map((p) => p.id),
      ['a'],
    );
  });

  test('channel and DM notices pin until they expire or are dismissed', () {
    final pins = compute([
      c('old', 'Notice: hello', minutesAgo: 30),
      c('new', 'Notice: Net tonight\nexpires=2026-10-20 21:00', minutesAgo: 10),
      c('gone', 'Notice: Old\nexpires=2026-10-20 11:00', minutesAgo: 5),
    ]);
    expect(pins.map((p) => p.id), ['new', 'old']);
    expect(
      compute([c('n', 'Notice: hello')], dismissed: {'n'}),
      isEmpty,
    );
  });

  test('a channel stacks SOS, then events, then notices', () {
    final pins = compute([
      c('notice', 'Notice: Road closed', minutesAgo: 1),
      c('later', 'Event: Picnic\n2026-10-27 14:00', minutesAgo: 2),
      c('sos', 'SOS: need a ride\n$pos', minutesAgo: 50),
      c('soon', 'Event: Net check-in\n2026-10-26 09:00', minutesAgo: 3),
    ]);
    expect(pins.map((p) => p.id), ['sos', 'soon', 'later', 'notice']);
  });

  test('rooms pin the newest server-authored post, prefixed or not', () {
    final pins = compute(
      [
        c('member', 'Notice: from a member', minutesAgo: 1),
        c('s1', 'Repeater down', minutesAgo: 20, server: true),
        c('s2', 'Notice: Repeater back up', minutesAgo: 10, server: true),
      ],
      isRoom: true,
    );
    expect(pins.map((p) => p.id), ['s2']);
    expect((pins.single.message as NoticeMessage).headline, 'Repeater back up');
  });

  test('a room orders SOS, events, notices, then the announcement', () {
    final pins = compute(
      [
        c('a', 'Board meeting moved', server: true),
        c('n', 'Notice: Net\nexpires=2026-10-22', minutesAgo: 1, server: true),
        c('e', 'Event: Meetup\n2026-10-21 18:00'),
        c('s', 'SOS: help\n$pos'),
      ],
      isRoom: true,
    );
    expect(pins.map((p) => p.id), ['s', 'e', 'n', 'a']);
  });

  test("members' events in a room stack with the server's, by start", () {
    final pins = compute(
      [
        c('server', 'Event: Field day\n2026-10-25', minutesAgo: 1, server: true),
        c('m2', 'Event: Coffee\n2026-10-22 08:00', minutesAgo: 2),
        c('m1', 'Event: Meetup\n2026-10-21 18:00', minutesAgo: 3),
      ],
      isRoom: true,
    );
    expect(pins.map((p) => p.id), ['m1', 'm2', 'server']);
  });

  test('server notices with an expiry stack until they expire', () {
    final pins = compute(
      [
        c('n1', 'Notice: Road closed\nexpires=2026-10-22', minutesAgo: 30,
            server: true),
        c('n2', 'Notice: Net tonight\nexpires=2026-10-20 21:00', minutesAgo: 10,
            server: true),
        c('gone', 'Notice: Old\nexpires=2026-10-20 11:00', minutesAgo: 5,
            server: true),
        c('plain', 'Welcome to the room', minutesAgo: 20, server: true),
      ],
      isRoom: true,
    );
    expect(pins.map((p) => p.id), ['n2', 'n1', 'plain']);
  });

  test('only the newest plain announcement pins', () {
    final pins = compute(
      [
        c('a1', 'First news', minutesAgo: 30, server: true),
        c('a2', 'Notice: no expiry', minutesAgo: 20, server: true),
        c('a3', 'Latest news', minutesAgo: 10, server: true),
      ],
      isRoom: true,
    );
    expect(pins.map((p) => p.id), ['a3']);
    expect((pins.single.message as NoticeMessage).announcement, isTrue);
  });

  test('a server event takes one slot and stacks with others', () {
    final pins = compute(
      [
        c('e1', 'Event: Meetup\n2026-10-21 18:00', minutesAgo: 30,
            server: true),
        c('e2', 'Event: Field day\n2026-10-25', minutesAgo: 10, server: true),
        c('past', 'Event: Over\n2026-10-19 10:00', minutesAgo: 5,
            server: true),
      ],
      isRoom: true,
    );
    expect(pins.map((p) => p.id), ['e1', 'e2']);
    expect(pins.every((p) => p.message is EventMessage), isTrue);
  });

  test('at most five rows', () {
    final pins = compute(
      [
        for (var i = 0; i < 8; i++)
          c('n$i', 'Notice: item $i\nexpires=2026-10-30', minutesAgo: i,
              server: true),
      ],
      isRoom: true,
    );
    expect(pins.map((p) => p.id), ['n0', 'n1', 'n2', 'n3', 'n4']);
  });

  test('entries run out at their expiry or end', () {
    final pins = compute(
      [
        c('n', 'Notice: Net\nexpires=2026-10-20 15:00', server: true),
        c('e', 'Event: Meetup\n2026-10-20 13:00-14:00'),
      ],
      isRoom: true,
    );
    expect(PinnedMessagesBar.nextChange(pins), DateTime(2026, 10, 20, 14));
    final later = DateTime(2026, 10, 20, 14, 30);
    expect(
      pins.where((p) => PinnedMessagesBar.stillPinned(p, later)).map((p) => p.id),
      ['n'],
    );
    expect(
      pins.where((p) =>
          PinnedMessagesBar.stillPinned(p, DateTime(2026, 10, 20, 15))),
      isEmpty,
    );
  });

  test('a notice with a time alone pins until that time after it was sent',
      () {
    final pins = compute([
      c('today', 'Notice: Net\nexpires=18:30', minutesAgo: 60),
      // Sent at 10:00: 11:30 that morning, already past.
      c('gone', 'Notice: Coffee\nexpires=11:30', minutesAgo: 120),
    ]);
    expect(pins.map((p) => p.id), ['today']);
    expect(PinnedMessagesBar.nextChange(pins), DateTime(2026, 10, 20, 18, 30));
    expect(
      PinnedMessagesBar.stillPinned(pins.single, DateTime(2026, 10, 20, 18, 30)),
      isFalse,
    );
  });

  group('weather alerts', () {
    /// [candidates] with what their other copies make of them, as the
    /// screens pass them.
    List<PinnedEntry> pins(
      List<PinCandidate> candidates, {
      AlertChat chat = AlertChat.channel,
      Set<String> dismissed = const {},
      DateTime? at,
    }) {
      final states = WeatherAlerts.resolve(chat, [
        for (final c in candidates)
          AlertCopy(
            messageId: c.id,
            text: c.text,
            timestamp: c.timestamp,
            senderName: 'NWSBot',
            serverPost: c.serverAuthored,
          ),
      ]);
      return PinnedMessagesBar.compute(
        candidates: [
          for (final c in candidates)
            PinCandidate(
              id: c.id,
              text: c.text,
              timestamp: c.timestamp,
              index: c.index,
              serverAuthored: c.serverAuthored,
              alert: states[c.id],
            ),
        ],
        dismissed: dismissed,
        isRoom: chat == AlertChat.room,
        now: at ?? now,
      );
    }

    String alert(
      String level, {
      String act = 'new',
      String id = 'A1',
      String expires = '2026-10-20 15:00',
    }) =>
        '${level == 'W' ? 'Alert' : 'Notice'}: Storm $level\n'
        'expires=$expires\nwx=SV.$level\nid=$id\nact=$act';

    test('a warning sits above events; a watch pins with the notices', () {
      final result = pins([
        c('event', 'Event: Net\n2026-10-21 18:00', minutesAgo: 1),
        c('notice', 'Notice: Road closed', minutesAgo: 2),
        c('watch', alert('A', id: 'W1'), minutesAgo: 3),
        c('warning', alert('W', id: 'W2'), minutesAgo: 30),
        c('sos', 'SOS: help\n$pos', minutesAgo: 60),
      ]);
      expect(result.map((p) => p.id),
          ['sos', 'warning', 'event', 'notice', 'watch']);
      final warning = result[1];
      expect(warning.until, DateTime(2026, 10, 20, 15));
    });

    test('an Alert: without wx= pins as a warning, with an expiry', () {
      final result = pins([
        c('event', 'Event: Net\n2026-10-21 18:00', minutesAgo: 1),
        c('general', 'Alert: Boil water\nexpires=2026-10-21', minutesAgo: 5),
      ]);
      expect(result.map((p) => p.id), ['general', 'event']);
    });

    test('only the pinning copy pins', () {
      final result = pins([
        c('a', alert('W'), minutesAgo: 20),
        c('b', alert('W', act: 'upd'), minutesAgo: 10),
      ]);
      expect(result.map((p) => p.id), ['b']);
    });

    test('can and test copies never pin, plain notices included', () {
      expect(
        pins([
          c('can', alert('W', act: 'can', id: 'X1')),
          c('test', alert('W', act: 'test', id: 'X2')),
          c('ncan', 'Notice: Net\nid=N1\nact=can'),
          c('ntest', 'Notice: Net\nid=N2\nact=test'),
        ]),
        isEmpty,
      );
    });

    test('a channel cancel greys the warning but leaves it pinned', () {
      final result = pins([
        c('a', alert('W'), minutesAgo: 20),
        c('can', alert('W', act: 'can'), minutesAgo: 10),
      ]);
      expect(result.map((p) => p.id), ['a']);
    });

    test('a cancel in a DM unpins it', () {
      expect(
        pins([
          c('a', alert('W'), minutesAgo: 20),
          c('can', alert('W', act: 'can'), minutesAgo: 10),
        ], chat: AlertChat.direct),
        isEmpty,
      );
    });

    test('no expiry means no alert pin; a plain notice still pins', () {
      final result = pins([
        c('alert', 'Alert: battery low'),
        c('watch', 'Notice: Watch\nwx=WS.A'),
        c('plain', 'Notice: hello'),
      ]);
      expect(result.map((p) => p.id), ['plain']);
    });

    test('a weather report never pins', () {
      expect(pins([c('r', 'Weather: KOKC now\nt=14C\nexpires=2026-10-21')]),
          isEmpty);
    });

    test("in a room only the server's alerts pin, and none of these takes "
        'the announcement slot', () {
      final result = pins([
        c('plain', 'Welcome', minutesAgo: 30, server: true),
        c('report', 'Weather: KOKC now\nt=14C', minutesAgo: 3, server: true),
        c('noExpiry', 'Alert: Boil water', minutesAgo: 2, server: true),
        c('cancel', alert('W', act: 'can', id: 'Z9'), minutesAgo: 1,
            server: true),
        c('test', alert('W', act: 'test', id: 'Z8'), server: true),
        c('member', alert('W', id: 'M1'), minutesAgo: 4),
        c('server', alert('W', id: 'S1'), minutesAgo: 5, server: true),
      ], chat: AlertChat.room);
      expect(result.map((p) => p.id), ['server', 'plain']);
    });

    test('stillPinned and nextChange apply the 48-hour cap', () {
      final sent = now.subtract(const Duration(hours: 47));
      final candidate = PinCandidate(
        id: 'long',
        text: alert('W', expires: '2026-10-25 12:00'),
        timestamp: sent,
        index: 0,
      );
      final entry = pins([candidate]).single;
      final cap = sent.add(const Duration(hours: 48));
      expect(entry.until, cap);
      expect(PinnedMessagesBar.nextChange([entry]), cap);
      expect(PinnedMessagesBar.stillPinned(entry, cap), isFalse);
      expect(
        PinnedMessagesBar.stillPinned(
            entry, cap.subtract(const Duration(minutes: 1))),
        isTrue,
      );
      expect(pins([candidate], at: cap), isEmpty);
    });

    test('a dismissed alert stays dismissed after an update, and pins again '
        'when the level rises', () {
      final watch = c('watch', alert('A'), minutesAgo: 30);
      final same = c('same', alert('A', act: 'upd'), minutesAgo: 20);
      expect(pins([watch, same], dismissed: {'watch'}), isEmpty);
      final raised = c('raised', alert('W', act: 'upd'), minutesAgo: 10);
      expect(pins([watch, same, raised], dismissed: {'watch'}).map((p) => p.id),
          ['raised']);
    });
  });
}
