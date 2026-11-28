import 'radio_settings.dart';

/// A repeater this phone takes along into TRAX mode ("Take on TRAX"), with
/// its own settings and firmware as it gave them.
class TraxTakenRepeater {
  final String key;
  final String name;
  final LoRaParams home;
  final String firmware;

  const TraxTakenRepeater({
    required this.key,
    required this.name,
    required this.home,
    required this.firmware,
  });

  Map<String, dynamic> toJson() => {
    'key': key,
    'name': name,
    'home': loRaToJson(home),
    'firmware': firmware,
  };

  static TraxTakenRepeater? fromJson(Object? json) {
    if (json is! Map) return null;
    final key = json['key'], name = json['name'];
    final home = loRaFromJson(json['home']);
    if (key is! String || name is! String || home == null) return null;
    return TraxTakenRepeater(
      key: key,
      name: name,
      home: home,
      firmware: json['firmware'] as String? ?? '',
    );
  }
}

/// Where a repeater on loan to TRAX mode is, as far as this phone knows.
enum TraxLoanState {
  /// Being asked to move, before this radio switches; or asked with no
  /// answer, so it may have moved: checked on TRAX next.
  moving,

  /// Heard on the TRAX frequency.
  withGroup,

  /// Asked, but not heard on the TRAX frequency: still at home, or out of
  /// reach.
  notHeard,

  /// Never asked: not reached, skipped, or nothing to log in with.
  stayedHome,

  /// Said OK to going home in a minute: checked at home next.
  goingHome,

  /// Not reached at Leave: its loan runs out by itself.
  returnsByItself,

  /// Heard at home again.
  home,

  /// Not heard at home after its loan ran out.
  notHeardHome,
}

/// Why a repeater stayed at home.
enum TraxStayedWhy { noAnswer, refused, noPassword, notInContacts, skipped }

/// A repeater on loan to TRAX mode: tempradio moves it and puts it back
/// on its own settings at the loan's end, even with every packet lost.
class TraxLoan {
  final String key;
  final String name;

  /// The radio on this phone that pulled it.
  final String radioKey;
  final LoRaParams trax;
  final LoRaParams home;
  final TraxLoanState state;
  final TraxStayedWhy? why;

  /// The loan's end as the repeater last said OK to it.
  final DateTime? until;

  /// The latest its loan may run to, counting a command it never answered.
  final DateTime? latest;
  final DateTime? heardAt;

  /// Home checks made since Leave.
  final int homeChecks;
  final bool notified;

  const TraxLoan({
    required this.key,
    required this.name,
    required this.radioKey,
    required this.trax,
    required this.home,
    required this.state,
    this.why,
    this.until,
    this.latest,
    this.heardAt,
    this.homeChecks = 0,
    this.notified = false,
  });

  /// On TRAX, or may be.
  bool get away =>
      state == TraxLoanState.moving ||
      state == TraxLoanState.withGroup ||
      state == TraxLoanState.notHeard;

  /// Left TRAX, not yet heard at home.
  bool get homeward =>
      state == TraxLoanState.goingHome ||
      state == TraxLoanState.returnsByItself ||
      state == TraxLoanState.notHeardHome;

  TraxLoan copyWith({
    TraxLoanState? state,
    TraxStayedWhy? Function()? why,
    DateTime? Function()? until,
    DateTime? Function()? latest,
    DateTime? heardAt,
    int? homeChecks,
    bool? notified,
  }) => TraxLoan(
    key: key,
    name: name,
    radioKey: radioKey,
    trax: trax,
    home: home,
    state: state ?? this.state,
    why: why == null ? this.why : why(),
    until: until == null ? this.until : until(),
    latest: latest == null ? this.latest : latest(),
    heardAt: heardAt ?? this.heardAt,
    homeChecks: homeChecks ?? this.homeChecks,
    notified: notified ?? this.notified,
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'name': name,
    'radio': radioKey,
    'trax': loRaToJson(trax),
    'home': loRaToJson(home),
    'state': state.name,
    'why': ?why?.name,
    'until': ?until?.millisecondsSinceEpoch,
    'latest': ?latest?.millisecondsSinceEpoch,
    'heard': ?heardAt?.millisecondsSinceEpoch,
    if (homeChecks > 0) 'home_checks': homeChecks,
    if (notified) 'notified': true,
  };

  static TraxLoan? fromJson(Object? json) {
    if (json is! Map) return null;
    final key = json['key'], name = json['name'], radio = json['radio'];
    final trax = loRaFromJson(json['trax']), home = loRaFromJson(json['home']);
    final state = TraxLoanState.values
        .where((s) => s.name == json['state'])
        .firstOrNull;
    if (key is! String ||
        name is! String ||
        radio is! String ||
        trax == null ||
        home == null ||
        state == null) {
      return null;
    }
    return TraxLoan(
      key: key,
      name: name,
      radioKey: radio,
      trax: trax,
      home: home,
      state: state,
      why: TraxStayedWhy.values.where((w) => w.name == json['why']).firstOrNull,
      until: _time(json['until']),
      latest: _time(json['latest']),
      heardAt: _time(json['heard']),
      homeChecks: json['home_checks'] as int? ?? 0,
      notified: json['notified'] == true,
    );
  }

  static DateTime? _time(Object? ms) =>
      ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
}

Map<String, dynamic> loRaToJson(LoRaParams p) => {
  'freq_khz': p.freqKhz,
  'bw_hz': p.bwHz,
  'sf': p.sf,
  'cr': p.cr,
};

LoRaParams? loRaFromJson(Object? json) {
  if (json is! Map) return null;
  final f = json['freq_khz'], b = json['bw_hz'], s = json['sf'];
  final c = json['cr'];
  if (f is! int || b is! int || s is! int || c is! int) return null;
  return LoRaParams(freqKhz: f, bwHz: b, sf: s, cr: c);
}

/// Repeater CLI in TRAX terms: what MeshCore's repeater firmware takes and
/// says (CommonCLI.cpp, CommonRadioPrefs.cpp).
abstract final class TraxRepeaterCli {
  /// tempradio came in repeater firmware 1.7.4 (MeshCore 4689f9b4).
  static const minFirmware = (1, 7, 4);

  /// The firmware counts the loan in int milliseconds, which overflow past
  /// about 24.8 days; a week at most, and renewed.
  static const maxLoan = Duration(days: 7);

  /// How long after TRAX's end the repeaters stay, for a late Leave.
  static const afterEnd = Duration(hours: 2);

  /// The repeater moves this long after its OK (MyMesh.cpp
  /// applyTempRadioParams).
  static const switchDelay = Duration(seconds: 2);

  /// `tempradio 918.000,62.5,7,5,1440`.
  static String tempRadio(LoRaParams p, int minutes) =>
      'tempradio ${p.mhzText},${p.khzText},${p.sf},${p.cr},$minutes';

  /// "OK - temp params for 1440 mins".
  static bool isOk(String reply) => reply.trimLeft().startsWith('OK');

  /// "v1.18.0 (Build: 15 Oct 2026)" as (1, 18, 0).
  static (int, int, int)? version(String reply) {
    final m = RegExp(r'v?(\d+)\.(\d+)\.(\d+)').firstMatch(reply);
    if (m == null) return null;
    return (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  }

  static bool hasTempRadio((int, int, int) v) {
    final (a, b, c) = v;
    final (x, y, z) = minFirmware;
    return a != x ? a > x : (b != y ? b > y : c >= z);
  }

  /// "> 910.5250244,62.5,7,5" (older firmware without the "> ").
  static LoRaParams? radio(String reply) {
    final parts = reply.replaceFirst(RegExp(r'^\s*>\s*'), '').trim().split(',');
    if (parts.length != 4) return null;
    final f = double.tryParse(parts[0]), b = double.tryParse(parts[1]);
    final s = int.tryParse(parts[2]), c = int.tryParse(parts[3]);
    if (f == null || b == null || s == null || c == null) return null;
    final p = LoRaParams(
      freqKhz: (f * 1000).round(),
      bwHz: (b * 1000).round(),
      sf: s,
      cr: c,
    );
    return p.isValid ? p : null;
  }
}
