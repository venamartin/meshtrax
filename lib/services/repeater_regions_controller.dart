import 'package:flutter/foundation.dart';

import '../helpers/region_helper.dart';
import '../models/repeater_regions.dart';
import 'repeater_command_service.dart';

enum RepeaterRegionsStatus { loading, ready, tooOld, noAnswer }

/// Why the last change didn't go through.
enum RepeaterRegionsProblem { noAnswer, hasChildren, refused }

/// Reads and changes a logged-in repeater's regions through its `region`
/// commands. [send] runs one CLI command and returns the reply, throwing
/// when the repeater doesn't answer.
class RepeaterRegionsController extends ChangeNotifier {
  RepeaterRegionsController(
    this._send, {
    Future<String> Function(String command)? sendOnce,
  }) : _sendOnce = sendOnce ?? _send;

  final Future<String> Function(String command) _send;

  /// [_send] with one try, for the question that only tells a repeater too
  /// old for this screen from a silent one.
  final Future<String> Function(String command) _sendOnce;

  RepeaterRegionsStatus status = RepeaterRegionsStatus.loading;
  RepeaterRegions regions = const RepeaterRegions(
    noRegionRepeats: true,
    regions: [],
  );

  /// The region the repeater's adverts use, and its replies when it can't
  /// tell the asker's (`region default`).
  String? ownRegion;

  /// [ownRegion] has been read; the list shows before it is.
  bool ownRegionRead = false;

  /// Reading [ownRegion] got no answer; [readOwnRegion] asks again.
  bool ownRegionLost = false;

  /// A change is on its way to the repeater.
  bool busy = false;

  /// Set when the last change failed; [refusal] holds the repeater's words.
  RepeaterRegionsProblem? problem;
  String? refusal;

  /// Reads the region list first and shows it, then the repeater's own
  /// region. The name lists are asked only when the list was cut.
  Future<void> load() async {
    if (busy) return;
    // Nothing can be changed while it reads: the repeater takes one command
    // at a time.
    busy = true;
    problem = null;
    refusal = null;
    ownRegionRead = false;
    ownRegionLost = false;
    // A reload after a change keeps the list on screen.
    if (status != RepeaterRegionsStatus.ready) {
      status = RepeaterRegionsStatus.loading;
    }
    notifyListeners();
    try {
      if (!await _readRegions()) return;
      status = RepeaterRegionsStatus.ready;
      notifyListeners();
      await _readOwnRegion();
    } catch (_) {
      status = RepeaterRegionsStatus.noAnswer;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Asks only `region default` again, after it got no answer.
  Future<void> readOwnRegion() async {
    if (busy) return;
    busy = true;
    problem = null;
    refusal = null;
    ownRegionLost = false;
    notifyListeners();
    try {
      await _readOwnRegion();
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _readOwnRegion() async {
    try {
      ownRegion = RepeaterRegions.parseDefault(await _send('region default'));
      ownRegionRead = true;
    } catch (_) {
      // The list was read; only its own region stays unknown.
      ownRegionLost = true;
    }
  }

  /// After a change only the list is read again: none of them touches the
  /// repeater's own region but [setOwnRegion], whose reply names it.
  Future<void> _reload() async {
    try {
      await _readRegions();
    } catch (_) {
      status = RepeaterRegionsStatus.noAnswer;
    }
  }

  /// `region`, and the name lists only when its reply was cut. False when
  /// the repeater is too old for this screen.
  Future<bool> _readRegions() async {
    String tree;
    try {
      tree = await _send('region');
    } catch (_) {
      // Before v1.12 a repeater never answers `region` over the mesh.
      tree = '';
    }
    if (tree.trim().isEmpty || RepeaterCommandService.isRefusal(tree)) {
      final allowed = await _sendOnce('region list allowed');
      // The list is names joined by commas, and the first may start with
      // "err" or "unknown" ("errigal"); a name never holds a space, and each
      // refusal here does ("Err - ??", "Unknown command").
      if (allowed.trim().contains(' ') &&
          RepeaterCommandService.isRefusal(allowed)) {
        status = RepeaterRegionsStatus.tooOld;
        notifyListeners();
        return false;
      }
      throw StateError('no region list');
    }
    final cut = tree.length >= RepeaterRegions.cutLength;
    regions = RepeaterRegions.parse(
      tree: tree,
      allowed: cut ? await _send('region list allowed') : null,
      denied: cut ? await _send('region list denied') : null,
    );
    return true;
  }

  /// Repeat messages in [name], or with no region when [name] is null.
  Future<bool> setRepeats(String? name, bool on) => _change(
    ['region ${on ? 'allowf' : 'denyf'} ${name ?? '*'}'],
    reload: false,
    onDone: (_) {
      regions = RepeaterRegions(
        noRegionRepeats: name == null ? on : regions.noRegionRepeats,
        regions: [
          for (final r in regions.regions)
            r.name == name ? r.withRepeats(on) : r,
        ],
        mayBeIncomplete: regions.mayBeIncomplete,
      );
    },
  );

  /// Adds [names], repeating.
  Future<bool> add(List<String> names) => _change([
    for (final name in names) 'region put ${RegionHelper.normalize(name)}',
  ]);

  /// Removes [name]. The firmware refuses a region with others under it,
  /// and nesting changes nothing on the air, so those move to the top
  /// first. Moving turns repeating on, so one that was off is turned off
  /// again.
  Future<bool> remove(String name) => _change([
    for (final child in regions.regions)
      if (child.parent == name) ...[
        'region put ${child.name}',
        if (!child.repeats) 'region denyf ${child.name}',
      ],
    'region remove $name',
  ]);

  /// The repeater's own region; null for none. `region default` saves
  /// itself, turns repeating on for that region and makes it when it's new;
  /// its reply names the region.
  Future<bool> setOwnRegion(String? name) => _change(
    ['region default ${name ?? '<null>'}'],
    save: false,
    onDone: (reply) => ownRegion = RepeaterRegions.parseDefault(reply),
  );

  /// Runs [commands] in order, stopping at the first refusal, then
  /// `region save` when any of them went through, so a restart keeps them.
  Future<bool> _change(
    List<String> commands, {
    bool reload = true,
    bool save = true,
    void Function(String lastReply)? onDone,
  }) async {
    if (busy) return false;
    busy = true;
    problem = null;
    refusal = null;
    notifyListeners();
    try {
      var done = 0;
      var last = '';
      for (final command in commands) {
        var reply = last = await _send(command);
        // A remove whose first reply was lost ran; its retry finds nothing.
        if (command.startsWith('region remove ') &&
            reply.contains('not found')) {
          reply = 'OK';
        }
        // Before repeater 1.15 a put left the region not repeating, and its
        // reply was a bare "OK".
        if (command.startsWith('region put ') &&
            !RepeaterCommandService.isRefusal(reply) &&
            !reply.contains('flood allowed')) {
          reply = last = await _send(
            'region allowf ${command.substring('region put '.length)}',
          );
        }
        if (RepeaterCommandService.isRefusal(reply)) {
          problem = reply.contains('not empty')
              ? RepeaterRegionsProblem.hasChildren
              : RepeaterRegionsProblem.refused;
          refusal = reply.trim();
          break;
        }
        done++;
      }
      if (save && done > 0) {
        final saved = await _send('region save');
        if (problem == null && RepeaterCommandService.isRefusal(saved)) {
          problem = RepeaterRegionsProblem.refused;
          refusal = saved.trim();
        }
      }
      if (problem != null) return false;
      onDone?.call(last);
      return true;
    } catch (_) {
      problem = RepeaterRegionsProblem.noAnswer;
      return false;
    } finally {
      if (reload && problem != RepeaterRegionsProblem.noAnswer) {
        await _reload();
      }
      busy = false;
      notifyListeners();
    }
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
