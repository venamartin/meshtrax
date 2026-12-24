import 'dart:math' as math;

import 'package:drift/drift.dart';

import 'db/database.dart';
import 'estimator.dart';

/// Sentinel repeater hash for "heard them with an empty path".
const String directHash = 'DIRECT';

enum EvidenceTier { inferred, proven, direct }

class IngressEntry {
  IngressEntry({
    required this.weight,
    required this.lastSeen,
    required this.tier,
  });

  double weight;
  int lastSeen; // arrival millis
  EvidenceTier tier;

  /// Arrival millis of the last proof in the SENDING direction: a
  /// delivered send through this hop, a trace, a Discover answer. Only
  /// hearing a repeater never sets it — hearing proves the other
  /// direction. Routes start and end at proven rows only.
  int? provenAt;
  bool get proven => provenAt != null;

  /// Measured first-hop SNR, both directions (Discover).
  double? uplinkSnr;
  double? downlinkSnr;

  /// Self rows only: hub-signature tracking (final vs penultimate).
  int finalCount = 0;
  int penultimateCount = 0;

  /// Every proof in the sending direction, all owners.
  int provenCount = 0;

  /// Last time this row was heard (not proven); null on rows from before
  /// the clocks were split, which fall back to [lastSeen].
  int? lastHeardAt;

  /// Self rows: failed tries started here since the last proof; any proof
  /// resets it. A contact's end: since it last showed, their packets that
  /// other repeaters heard first and it, while in use, heard on none of
  /// their copies, and tries of mine to it that got no ACK past their
  /// first repeater.
  int failedSinceProof = 0;

  /// Self rows: when the first of [failedSinceProof] came; null with none.
  /// Only a proof since then may take its place while it is in doubt
  /// ([InUse.settle]). A contact's end has none: the packets of theirs
  /// that put it in doubt are themselves the showings that move it. Memory
  /// only: after a restart, any proof since its last does.
  int? failedSince;

  /// Self rows: the record (dm-rules.md, "Its record"), the packets of mine
  /// started here that it carried, and those not heard passed on. A dB
  /// reading is one packet, split between the two.
  double carried = 0;
  double notHeard = 0;

  /// Its share of the record, from an even start. No clock decides it.
  double get share => (carried + 1) / (carried + notHeard + 2);

  /// A contact's row: how often it showed it is theirs, and when it last
  /// did (dm-rules.md, "Where a route may end"). A showing ends its doubt.
  int showings = 0;
  int? shownAt;

  /// A contact's row: its share of [all], all their showings, from an even
  /// start. No clock decides it.
  double endShare(int all) => (showings + 1) / (all + 2);

  /// The outgoing repeater in use, or a contact's end in use.
  bool inUse = false;

  /// Read from a database or checkpoint from before the record: its
  /// record, showings and use are read from what it holds the first time
  /// its owner is used ([EvidenceStore._settle]).
  bool fromBefore = false;

  /// The order its last proof or showing was filed in, kept with the row:
  /// of two in one millisecond, the one filed later came after. 0 on a row
  /// last proved or shown before the order was kept.
  int filed = 0;

  /// A contact's row: its place in their newest list, the repeaters their
  /// phone said it hears best, the best first; null when that list does not
  /// name it. [uplinkSnr] is the level it gave.
  int? listRank;
}

class Candidate {
  const Candidate(this.repeaterHash, this.weight, this.tier,
      {this.uplinkSnr,
      this.downlinkSnr,
      this.proven = false,
      this.heard = false,
      this.finalCount = 0,
      this.penultimateCount = 0,
      this.provenCount = 0,
      this.provenAt,
      this.lastSeen = 0,
      this.lastHeardAt,
      this.isSelf = false,
      this.failedSinceProof = 0,
      this.carried = 0,
      this.notHeard = 0,
      this.showings = 0,
      this.inUse = false,
      this.listed = false,
      this.share = 0.5});
  final String repeaterHash;
  final double weight;
  final EvidenceTier tier;

  /// One of my own doorsteps (a repeater that hears this radio), as
  /// opposed to a contact's.
  final bool isSelf;

  /// Self rows: failed direct sends from here since the last proof.
  final int failedSinceProof;

  /// Tallies behind the ranking, for display: times heard carrying the
  /// owner's packets, times seen second-to-last (my rows), times proven
  /// in the sending direction, and the arrival millis of the last proof
  /// and the last sighting (0 = never).
  final int finalCount;
  final int penultimateCount;
  final int provenCount;
  final int? provenAt;
  final int lastSeen;

  /// When this radio last heard it transmit; null when never.
  final int? lastHeardAt;

  /// Proven in the sending direction (see [IngressEntry.provenAt]).
  final bool proven;

  /// Heard carrying the owner's own packets (a contact's first hop, or
  /// the last hop before this radio). For a contact this is enough to
  /// end a route on: a repeater that hears a handheld reaches it. For
  /// my own end it is only a guess — I may hear a mountaintop that
  /// cannot hear me.
  final bool heard;

  /// My own: the levels measured both ways (a Discover answer, a trace).
  /// A contact's: [uplinkSnr] is the level their phone last gave it, which
  /// rates it only while their newest list names it ([listed]).
  final double? uplinkSnr;
  final double? downlinkSnr;

  /// A contact's: named by their newest list. Never set on a row for a way
  /// back to this radio ([EvidenceStore.heardCandidatesFor]), which their
  /// list's level does not rate.
  final bool listed;

  /// My own: its record ([IngressEntry.carried]).
  final double carried;
  final double notHeard;

  /// A contact's: how often it showed it is theirs.
  final int showings;

  /// The outgoing repeater in use, or a contact's end in use.
  final bool inUse;

  /// My own: the share of its record; on a route back to this radio
  /// ([EvidenceStore.heardCandidatesFor]), how often it was heard lately.
  /// A contact's: its showings' share of all theirs, (showings + 1) / (all
  /// their showings + 2). The search rates it by this when their newest
  /// list does not name it (PathFinder's confidence).
  final double share;
}

/// "Who hears them" (contacts, keyed by their pubkey) and "who hears me"
/// (a radio's own rows, keyed by [ownRows]): each row's record or
/// showings, the one in use, their newest list, and a weight that tallies
/// sightings for display.
class EvidenceStore {
  EvidenceStore(this._db, this.config, {this.hashWidthBytes = 2});

  final PathGraphDatabase _db;
  PathGraphConfig config;
  final int hashWidthBytes;

  /// The owner of the connected radio's own rows ([ownRows]).
  String? self;

  /// The owner a radio's own rows are kept under: its key behind a mark no
  /// contact's key has. Two radios on one preset share one graph, and each
  /// may be the other's contact: its outgoing repeaters, its record and
  /// the one in use stay apart from its rows as a contact (dm-rules.md,
  /// "Where a route may start": "Each radio keeps track of its own
  /// outgoing repeaters").
  static String ownRows(String radioPubkey) => '$_ownMark$radioPubkey';
  static const _ownMark = 'radio:';

  /// Whether [owner]'s rows are a radio's own ([ownRows]).
  static bool isOwnRows(String owner) => owner.startsWith(_ownMark);

  /// [radioPubkey]'s radio is connected. Rows from before the update under
  /// its key, which then held a radio's own rows and its rows as another
  /// radio's contact alike, become its own rows, unless they were read as
  /// its rows as a contact first ([_settle]): a row is counted in one place
  /// only. On a phone with one radio, that radio connects before anything
  /// reads it as a contact.
  void adoptOwnRows(String radioPubkey) {
    if (!_unsettled.remove(radioPubkey)) return;
    final own = ownRows(radioPubkey);
    final rows = _byOwner.remove(radioPubkey) ?? const {};
    for (final MapEntry(key: hash, value: e) in rows.entries) {
      entries.remove((radioPubkey, hash));
      _deleted.add((radioPubkey, hash));
      if (entries.containsKey((own, hash))) continue;
      entries[(own, hash)] = e;
      (_byOwner[own] ??= {})[hash] = e;
      _dirty.add((own, hash));
    }
    if (rows.isNotEmpty) _unsettled.add(own);
  }

  /// (ownerPubkey, repeaterHash) → entry.
  final Map<(String, String), IngressEntry> entries = {};

  /// The same rows by owner, then repeater.
  final Map<String, Map<String, IngressEntry>> _byOwner = {};
  final Set<(String, String)> _dirty = {};
  final Set<(String, String)> _deleted = {};

  /// Contact mirror (isolation invariant: fed only by ingestContact).
  final Map<String, ({String name, int lastRefreshed})> knownContacts = {};
  final Set<String> _dirtyContacts = {};

  /// When a key-confirmed packet of a contact last reached me through a
  /// repeater. Memory only.
  final Map<String, int> _lastRelayed = {};

  /// Contacts heard with no repeater between us since the graph was opened,
  /// and not since shown out of range ([endDirect]). The time of a direct
  /// reception is saved and [_lastRelayed] is not, so after a restart the
  /// saved time alone said "still beside me" for half an hour (field,
  /// 2026-11-28: three first tries sent with no repeater to a radio 9 km
  /// away, two messages lost). Direct now waits to be heard again.
  final Set<String> _directThisRun = {};

  /// Arrival millis of the last time a repeater I had not had for a day
  /// heard me or was heard by me: the position-free sign that I moved (a
  /// radio at home meets nobody new). Memory only.
  int? lastNewSelfRowAt;

  /// Arrival millis of my doorsteps' proofs in the last hour, per hash,
  /// for the "rides with me" detector. Memory only.
  final Map<String, List<int>> _selfProofTimes = {};

  void _noteSelfRow(String selfPubkey, String repeaterHash, int arrival) {
    final e = entries[(selfPubkey, repeaterHash)];
    if (e == null || arrival - e.lastSeen > Duration.millisecondsPerDay) {
      lastNewSelfRowAt = arrival;
    }
  }

  /// Whether my doorstep [repeaterHash] proved it hears me in each of the
  /// last [slices] slices of [sliceMs].
  bool provenInEachSlice(String repeaterHash, int now,
      {required int sliceMs, required int slices}) {
    final times = _selfProofTimes[repeaterHash];
    if (times == null) return false;
    final filled = {
      for (final t in times)
        if (now - t < sliceMs * slices) (now - t) ~/ sliceMs,
    };
    return filled.length >= slices;
  }

  /// A try of mine started at [repeaterHash] failed: no ACK and no pass-on
  /// heard ([IngressEntry.failedSinceProof]).
  void recordFailed(String selfPubkey, String repeaterHash,
      {required int at}) {
    final e = _row(selfPubkey, repeaterHash);
    if (e == null) return;
    if (e.failedSinceProof == 0) e.failedSince = at;
    e.failedSinceProof++;
    _dirty.add((selfPubkey, repeaterHash));
  }

  /// [contactPubkey]'s end [repeaterHash] has missed [missed] packets of
  /// theirs, or tries of mine, since it last showed
  /// ([IngressEntry.failedSinceProof]).
  void setMissed(String contactPubkey, String repeaterHash, int missed) {
    final e = _row(contactPubkey, repeaterHash);
    if (e == null || e.failedSinceProof == missed) return;
    e.failedSinceProof = missed;
    _dirty.add((contactPubkey, repeaterHash));
  }

  /// A packet of mine started at [repeaterHash] enters its record: the
  /// part [carried] of it as carried, the rest as not heard passed on.
  void count(String selfPubkey, String repeaterHash, double carried) {
    final e = _row(selfPubkey, repeaterHash);
    if (e == null) return;
    e
      ..carried += carried
      ..notHeard += 1 - carried;
    _dirty.add((selfPubkey, repeaterHash));
  }

  /// The part of a packet a dB reading of [repeaterHash] hearing me counts
  /// as carried: in full at [PathGraphConfig.snrFullQualityDb] and up, in
  /// step with the level down to none at [PathGraphConfig.snrZeroQualityDb].
  /// A reading with no level counts in full.
  double carriedPart(double? snr) =>
      snr == null ? 1.0 : Estimator(config).snrQuality(snr);

  /// A packet of mine started at [repeaterHash], counted as not heard
  /// passed on, is taken back out of its record, and with [failedTry] its
  /// failed try too: it arrived after all, or its pass-on was heard late.
  void takeBack(String selfPubkey, String repeaterHash,
      {required bool failedTry}) {
    final e = _row(selfPubkey, repeaterHash);
    if (e == null) return;
    e.notHeard = math.max(0, e.notHeard - 1);
    if (failedTry) e.failedSinceProof = math.max(0, e.failedSinceProof - 1);
    if (e.failedSinceProof == 0) e.failedSince = null;
    _dirty.add((selfPubkey, repeaterHash));
  }

  /// [repeaterHash] showed it is [contactPubkey]'s: it heard a packet of
  /// theirs first, or a send of mine showed which copy they opened.
  void recordShowing(String contactPubkey, String repeaterHash, int arrival) {
    final e = _row(contactPubkey, repeaterHash);
    if (e == null) return;
    e
      ..showings += 1
      ..shownAt = arrival
      ..filed = ++_filed
      ..failedSinceProof = 0
      ..failedSince = null;
    _dirty.add((contactPubkey, repeaterHash));
  }

  /// Proofs and showings in the order they were filed; it goes on from the
  /// largest kept with the rows.
  int _filed = 0;

  /// By owner, the repeater in use: this radio's outgoing repeater in use,
  /// or a contact's end in use.
  final Map<String, String> _inUse = {};

  String? inUseOf(String owner) {
    _settle(owner);
    return _inUse[owner];
  }

  void setInUse(String owner, String? repeaterHash) {
    final was = inUseOf(owner);
    if (was == repeaterHash) return;
    if (was != null) {
      entries[(owner, was)]?.inUse = false;
      _dirty.add((owner, was));
    }
    final e = repeaterHash == null ? null : entries[(owner, repeaterHash)];
    if (e == null) {
      _inUse.remove(owner);
      return;
    }
    e.inUse = true;
    _inUse[owner] = repeaterHash!;
    _dirty.add((owner, repeaterHash));
  }

  /// [owner]'s rows by repeater, DIRECT left out.
  Map<String, IngressEntry> rowsOf(String owner) {
    _settle(owner);
    return {
      for (final MapEntry(key: hash, value: e)
          in (_byOwner[owner] ?? const {}).entries)
        if (hash != directHash) hash: e,
    };
  }

  IngressEntry? _row(String owner, String repeaterHash) {
    _settle(owner);
    return entries[(owner, repeaterHash)];
  }

  /// The first time [owner]'s rows are used, reads the record, the
  /// showings and the one in use of its rows from before them out of what
  /// the rows hold (dm-rules.md, "At the update, and on a new radio"). A
  /// radio's own ([ownRows], [adoptOwnRows]): each proof counted is one
  /// packet, read as a dB reading at the row's level, and the failures since
  /// its last proof are not heard; the one that proved itself last is in
  /// use, so no record is compared with one built elsewhere. A contact's:
  /// each time it was counted first on a packet of theirs is a showing, and
  /// the one that showed last is in use. Nothing a row held is dropped: no
  /// newest list of theirs is known then ([IngressEntry.listRank]), so a
  /// level an older build blended from their lists rates nothing, and a row
  /// that never showed ends no route ([PathGraph]'s ends), until their next
  /// list names it.
  void _settle(String owner) {
    if (!_unsettled.remove(owner)) return;
    final isSelf = isOwnRows(owner);
    for (final MapEntry(key: hash, value: e)
        in (_byOwner[owner] ?? const {}).entries) {
      if (!e.fromBefore) continue;
      e.fromBefore = false;
      _dirty.add((owner, hash));
      if (hash == directHash) continue;
      if (isSelf) {
        final part = carriedPart(e.uplinkSnr);
        e
          ..carried = e.provenCount * part
          ..notHeard = e.provenCount * (1 - part) + e.failedSinceProof;
      } else {
        e
          ..showings = e.finalCount
          ..shownAt = e.finalCount > 0 ? e.lastHeardAt ?? e.lastSeen : null
          ..failedSinceProof = 0;
      }
    }
    if (!_inUse.containsKey(owner)) {
      setInUse(owner, _last(owner, isSelf ? (e) => e.provenAt : _shownAt));
    }
  }

  static int? _shownAt(IngressEntry e) => e.shownAt;

  /// [owner]'s row that proved itself last by [at] (a radio's: its last
  /// proof; a contact's: its last showing), of equal times the one filed
  /// later; null when none has.
  String? _last(String owner, int? Function(IngressEntry e) at) {
    String? last;
    IngressEntry? lastRow;
    for (final MapEntry(key: hash, value: e)
        in (_byOwner[owner] ?? const {}).entries) {
      final t = at(e);
      if (hash == directHash || t == null) continue;
      if (lastRow == null ||
          t > at(lastRow)! ||
          (t == at(lastRow) && e.filed > lastRow.filed)) {
        last = hash;
        lastRow = e;
      }
    }
    return last;
  }

  /// Owners with rows from before the record ([IngressEntry.fromBefore]).
  final Set<String> _unsettled = {};

  IngressEntry _upsert(String owner, String hash, EvidenceTier tier,
      double increment, int arrival) {
    _settle(owner);
    final key = (owner, hash);
    final entry = entries.putIfAbsent(key, () {
      final e = IngressEntry(weight: 0, lastSeen: arrival, tier: tier);
      (_byOwner[owner] ??= {})[hash] = e;
      return e;
    });
    entry.weight += increment;
    entry.lastSeen = arrival;
    // Tier only upgrades (proven never demoted back to inferred by a tally).
    if (tier.index > entry.tier.index) entry.tier = tier;
    _dirty.add(key);
    return entry;
  }

  /// Contact ingress guess: path[0] of traffic they originated proves
  /// that repeater heard THEM — the reverse of what a send needs — so it
  /// is a candidate for Discover ranking and the UI, never a route end.
  void recordIngress(String contactPubkey, String repeaterHash,
      {required bool pubkeyConfirmed, required int arrival}) {
    // finalCount on a contact row counts "was their first hop" — proof,
    // in the return direction, that this repeater hears them.
    _upsert(contactPubkey, repeaterHash, EvidenceTier.inferred,
            pubkeyConfirmed ? 3.0 : 1.0, arrival)
      ..finalCount += 1
      ..lastHeardAt = arrival;
  }

  /// Doorsteps proven for the RETURN direction: repeaters that were
  /// heard carrying the owner's own packets (a contact's first hop, or
  /// the last hop before this radio). A guess for sending, proof for
  /// receiving. Mine are incoming repeaters here, rated by how often this
  /// radio heard them lately, not by their record: hearing rates an
  /// incoming repeater, never an outgoing one (dm-rules.md, "What decides
  /// nothing").
  List<Candidate> heardCandidatesFor(String owner, int now,
      {required bool isSelf}) {
    final rows = rowsOf(owner);
    final showings = rows.values.fold(0, (n, e) => n + e.showings);
    final out = <Candidate>[];
    for (final MapEntry(key: hash, value: e) in rows.entries) {
      if (e.finalCount == 0) continue;
      final w = isSelf ? _heardLately(e, now) : e.weight;
      if (w > 0.05) {
        out.add(Candidate(hash, w, e.tier,
            uplinkSnr: e.uplinkSnr,
            downlinkSnr: e.downlinkSnr,
            proven: true,
            heard: true,
            finalCount: e.finalCount,
            penultimateCount: e.penultimateCount,
            provenCount: e.provenCount,
            provenAt: e.provenAt,
            lastSeen: e.lastHeardAt ?? e.lastSeen,
            isSelf: isSelf,
            // The level their list gave rates how well they hear it, the
            // other way: their packets reaching it is the proof here.
            share: isSelf ? w / (w + 2) : e.endShare(showings)));
      }
    }
    out.sort((a, b) => b.weight.compareTo(a.weight));
    return out;
  }

  /// Proven contact ingress: the last hop of a send that was delivered
  /// (ACKed) or of a path-discovery out_path — a repeater that reached
  /// them, in the direction that matters, or one their phone says it hears.
  IngressEntry recordProvenIngress(
          String contactPubkey, String repeaterHash, int arrival) =>
      _upsert(contactPubkey, repeaterHash, EvidenceTier.proven, 3.0, arrival)
        ..provenAt = arrival
        ..provenCount += 1;

  /// [contactPubkey]'s phone said it hears [repeaterHash], at [snr] dB when
  /// it gave a level: their newest word on it, which no older one blends
  /// into (dm-rules.md, "Where a route may end": "at the level it said").
  void recordTheyHear(String contactPubkey, String repeaterHash, int arrival,
          double? snr) =>
      recordProvenIngress(contactPubkey, repeaterHash, arrival).uplinkSnr = snr;

  /// [contactPubkey]'s newest list, [codes], the best first: it replaces
  /// the one before. Each code it names is theirs, as their phone saying
  /// it hears it makes it, and is seen now; a row is made for it if none
  /// was. Its proof is counted once, by [recordTheyHear]. A row it does not
  /// name leaves the list: the level an older list gave it rates nothing,
  /// and one that never showed ends no route (dm-rules.md, "Where a route
  /// may end").
  void setTheirList(String contactPubkey, List<String> codes, int arrival) {
    for (final code in codes) {
      _upsert(contactPubkey, code, EvidenceTier.proven, 0, arrival).provenAt =
          arrival;
    }
    for (final MapEntry(key: hash, value: e) in rowsOf(contactPubkey).entries) {
      final rank = codes.indexOf(hash);
      e.listRank = rank < 0 ? null : rank;
      _dirty.add((contactPubkey, hash));
    }
  }

  /// [contactPubkey]'s newest list, the best first.
  List<String> theirList(String contactPubkey) {
    final listed = [
      for (final MapEntry(key: hash, value: e) in rowsOf(contactPubkey).entries)
        if (e.listRank case final rank?) (rank, hash)
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, hash) in listed) hash];
  }

  /// EWMA so repeat measurements refine rather than overwrite.
  static double _blend(double? old, double fresh) =>
      old == null ? fresh : old * 0.6 + fresh * 0.4;

  /// Self last-hop prior: final hop of a received path (inferred tier).
  /// [downlinkSnr] is the level I heard that hop at — the reverse of what
  /// a send needs. A row already proven gains no weight from being heard:
  /// its weight tallies proofs that it hears ME, which hearing it cannot
  /// show.
  void recordLastHop(String selfPubkey, String repeaterHash, int arrival,
      {double? downlinkSnr}) {
    final proven = entries[(selfPubkey, repeaterHash)]?.proven ?? false;
    _noteSelfRow(selfPubkey, repeaterHash, arrival);
    final e = _upsert(selfPubkey, repeaterHash, EvidenceTier.inferred,
        proven ? 0.0 : 1.0, arrival);
    _capSelf(e);
    e
      ..finalCount += 1
      ..lastHeardAt = arrival;
    if (downlinkSnr != null) e.downlinkSnr = _blend(e.downlinkSnr, downlinkSnr);
  }

  /// Hub-signature counter: repeater seen second-to-last.
  void recordPenultimate(String selfPubkey, String repeaterHash) {
    final entry = entries[(selfPubkey, repeaterHash)];
    if (entry != null) {
      entry.penultimateCount++;
      _dirty.add((selfPubkey, repeaterHash));
    }
  }

  /// Direct reception of a contact (empty path). Hearing them proves
  /// they reach me; [proven] is a delivered empty-path send, which
  /// proves I reach them.
  void recordDirect(String contactPubkey, int arrival, {bool proven = false}) {
    _directThisRun.add(contactPubkey);
    final e =
        _upsert(contactPubkey, directHash, EvidenceTier.direct, 3.0, arrival);
    if (proven) {
      e.provenAt = arrival;
      e.provenCount++;
    }
  }

  /// Proven egress upgrade (an echo, a delivered send or a trace through
  /// this first hop). A trace also measures the link: [uplinkSnr] is how
  /// the hop heard ME, [downlinkSnr] how I heard it. It leaves every other
  /// row alone: a flood goes to every repeater, so one that did not echo it
  /// has not shown that it missed it (dm-rules.md, "Its record").
  void recordProvenEgress(String selfPubkey, String repeaterHash, int arrival,
      {double? uplinkSnr, double? downlinkSnr}) {
    final e = _proveSelf(selfPubkey, repeaterHash, 3.0, arrival);
    if (uplinkSnr != null) e.uplinkSnr = _blend(e.uplinkSnr, uplinkSnr);
    if (downlinkSnr != null) e.downlinkSnr = _blend(e.downlinkSnr, downlinkSnr);
  }

  /// A proof that this hop hears me. The first proof starts from the
  /// proof weight: the hearing tally on an unproven row measures how
  /// well I hear it, which says nothing about how well it hears me.
  IngressEntry _proveSelf(
      String selfPubkey, String repeaterHash, double weight, int arrival) {
    final firstProof = entries[(selfPubkey, repeaterHash)]?.provenAt == null;
    _noteSelfRow(selfPubkey, repeaterHash, arrival);
    (_selfProofTimes[repeaterHash] ??= [])
      ..add(arrival)
      ..removeWhere((t) => arrival - t > Duration.millisecondsPerHour);
    final e =
        _upsert(selfPubkey, repeaterHash, EvidenceTier.proven, weight, arrival)
          ..provenAt = arrival
          ..provenCount += 1
          ..failedSinceProof = 0
          ..failedSince = null
          ..filed = ++_filed;
    if (firstProof) e.weight = weight;
    _capSelf(e);
    return e;
  }

  void _capSelf(IngressEntry e) {
    if (e.weight > config.selfWeightCap) e.weight = config.selfWeightCap;
  }

  /// Discover results: each answer proves its repeater, and its level is
  /// one packet of its record. An empty probe is no information.
  void applyDiscover(
      String selfPubkey,
      List<({String hash, double? snr, double? rxSnr})> responses,
      int arrival) {
    for (final r in responses) {
      // Its weight, a tally: 3 at full quality, 1 at zero.
      final quality =
          r.snr == null ? 0.5 : Estimator(config).snrQuality(r.snr!);
      // It answered: it heard us, and its level is one packet of its record.
      final entry =
          _proveSelf(selfPubkey, r.hash, 1.0 + 2.0 * quality, arrival);
      count(selfPubkey, r.hash, carriedPart(r.snr));
      // Keep the measured dB, both directions — a Discover exchange is
      // the best-measured link we ever get (fresh, bidirectional, and
      // it's the first hop).
      if (r.snr != null) entry.uplinkSnr = _blend(entry.uplinkSnr, r.snr!);
      if (r.rxSnr != null) {
        entry.downlinkSnr = _blend(entry.downlinkSnr, r.rxSnr!);
      }
    }
  }

  /// How well a row of mine stands as one this radio hears lately, for a
  /// route back to it ([heardCandidatesFor]): how often I heard it, fading
  /// since I last did, slower once it proved it hears me
  /// ([PathGraphConfig.egressHalfLifeMinutes]).
  double _heardLately(IngressEntry e, int now) {
    final halfLifeMs = config.egressHalfLifeMinutes *
        (e.tier == EvidenceTier.inferred ? 1 : config.egressProvenDecayFactor) *
        60 *
        1000;
    final heard = math.min(e.finalCount.toDouble(), config.selfWeightCap);
    final dt = now - (e.lastHeardAt ?? e.lastSeen);
    return dt <= 0 ? heard : heard * math.pow(0.5, dt / halfLifeMs);
  }

  /// Every row of an owner, heaviest first: no clock takes one out or
  /// lowers it, only the 30-day clean-up deletes it (dm-rules.md, "Its
  /// record"; field, 2026-12-12: a repeater heard at +12 dB 47 times an
  /// hour, last proven 26 hours before, had faded out of this list). The
  /// weight is a tally for display; a self row only heard is demoted when
  /// it is heard second-to-last far more often than last (a hub).
  List<Candidate> candidatesFor(String owner, {required bool isSelf}) {
    _settle(owner);
    final rows = (_byOwner[owner] ?? const <String, IngressEntry>{}).entries;
    final showings = rows.fold(0, (n, row) => n + row.value.showings);
    final out = <Candidate>[];
    for (final MapEntry(key: hash, value: e) in rows) {
      // Rows saved before the cap existed are capped on read.
      var w = isSelf ? math.min(e.weight, config.selfWeightCap) : e.weight;
      if (isSelf && e.tier == EvidenceTier.inferred) {
        final appearances = e.finalCount + e.penultimateCount;
        if (appearances > 0) {
          w *= (e.finalCount / appearances); // hub signature demotion
        }
      }
      out.add(Candidate(hash, w, e.tier,
          uplinkSnr: e.uplinkSnr,
          downlinkSnr: e.downlinkSnr,
          proven: e.proven,
          heard: e.finalCount > 0,
          finalCount: e.finalCount,
          penultimateCount: e.penultimateCount,
          provenCount: e.provenCount,
          provenAt: e.provenAt,
          lastSeen: e.lastSeen,
          lastHeardAt: e.lastHeardAt,
          isSelf: isSelf,
          failedSinceProof: e.failedSinceProof,
          carried: e.carried,
          notHeard: e.notHeard,
          showings: e.showings,
          inUse: e.inUse,
          listed: e.listRank != null,
          share: isSelf ? e.share : e.endShare(showings)));
    }
    out.sort((a, b) => b.weight.compareTo(a.weight));
    return out;
  }

  /// Fresh direct-reception evidence for this contact? With
  /// [provenOnly], only when an empty-path send to them was delivered.
  /// A packet of theirs that came only through a repeater after it ends
  /// direct at once (see [PathGraphConfig.directFreshMinutes]).
  /// Arrival millis of the last direct (no-hop) packet from them, 0 if none.
  int directSeenAt(String contactPubkey) =>
      entries[(contactPubkey, directHash)]?.lastSeen ?? 0;

  bool hasFreshDirect(String contactPubkey, int now,
      {bool provenOnly = false}) {
    final e = entries[(contactPubkey, directHash)];
    if (e == null || !_directThisRun.contains(contactPubkey)) return false;
    if (provenOnly && !e.proven) return false;
    if (now - e.lastSeen > config.directFreshMinutes * 60 * 1000) return false;
    final relayed = _lastRelayed[contactPubkey];
    return relayed == null ||
        relayed - e.lastSeen <= config.relayedCopyGraceSeconds * 1000;
  }

  void recordRelayedSighting(String contactPubkey, int arrival) =>
      _lastRelayed[contactPubkey] = arrival;

  /// A send to them with no repeater got no answer: they are not in range
  /// until heard directly again.
  void endDirect(String contactPubkey) => _directThisRun.remove(contactPubkey);

  /// Retention removal. The row leaves memory now and the database on
  /// the next flush. When it was in use, a contact's end in use becomes
  /// the one that showed last, as at the update; a radio is left with
  /// none, and asks with a Discover (dm-rules.md, "At the update, and on a
  /// new radio").
  void removeEntry((String, String) key) {
    final (owner, hash) = key;
    final e = entries.remove(key);
    if (e == null) return;
    _byOwner[owner]?.remove(hash);
    if (_byOwner[owner]?.isEmpty ?? false) _byOwner.remove(owner);
    _dirty.remove(key);
    _deleted.add(key);
    if (!e.inUse) return;
    _inUse.remove(owner);
    if (!isOwnRows(owner)) setInUse(owner, _last(owner, _shownAt));
  }

  void ingestContact(String pubkey, String name, int arrival) {
    // The app re-feeds its whole contact list on every change; only a new
    // contact or a new name needs writing.
    if (knownContacts[pubkey]?.name == name) return;
    knownContacts[pubkey] = (name: name, lastRefreshed: arrival);
    _dirtyContacts.add(pubkey);
  }

  /// Unique-name lookup for channel attribution (null if 0 or 2+ match).
  /// Case and surrounding whitespace are ignored, as the app's own
  /// channel-sender matching does.
  String? contactByUniqueName(String name) {
    final wanted = name.trim().toLowerCase();
    if (wanted.isEmpty) return null;
    String? found;
    for (final entry in knownContacts.entries) {
      if (entry.value.name.trim().toLowerCase() == wanted) {
        if (found != null) return null;
        found = entry.key;
      }
    }
    return found;
  }

  /// Session restore: drop everything, in memory and on disk.
  Future<void> clear() async {
    entries.clear();
    _byOwner.clear();
    knownContacts.clear();
    _dirty.clear();
    _deleted.clear();
    _dirtyContacts.clear();
    _directThisRun.clear();
    _selfProofTimes.clear();
    _inUse.clear();
    _unsettled.clear();
    lastNewSelfRowAt = null;
    await _db.delete(_db.contactIngress).go();
    await _db.delete(_db.knownContacts).go();
  }

  /// Session restore: [ingress] and [contacts] in place of what was
  /// cleared.
  void restore(Map<(String, String), IngressEntry> ingress,
      Map<String, ({String name, int lastRefreshed})> contacts) {
    entries.addAll(ingress);
    knownContacts.addAll(contacts);
    _index();
  }

  void markAllDirty() {
    _dirty.addAll(entries.keys);
    _dirtyContacts.addAll(knownContacts.keys);
  }

  /// Folds ingress rows keyed by a wider-than-bucket repeater hash into
  /// their bucket (same healing rule as the graph store; DIRECT is the
  /// one legitimate non-hash key). Owners are folded to lowercase too:
  /// adverts once filed contacts under an uppercase key nothing queried.
  void normalizeKeys() {
    final hexWidth = hashWidthBytes * 2;
    bool wide(String hash) => hash.length > hexWidth && hash != directHash;
    for (final key in entries.keys
        .where((k) => wide(k.$2) || k.$1 != k.$1.toLowerCase())
        .toList()) {
      final ghost = entries.remove(key)!;
      _deleted.add(key);
      final bucket = (
        key.$1.toLowerCase(),
        wide(key.$2) ? key.$2.substring(0, hexWidth) : key.$2
      );
      final target = entries[bucket];
      if (target == null) {
        entries[bucket] = ghost;
      } else {
        target
          ..weight += ghost.weight
          ..finalCount += ghost.finalCount
          ..penultimateCount += ghost.penultimateCount
          ..provenCount += ghost.provenCount
          ..uplinkSnr ??= ghost.uplinkSnr
          ..downlinkSnr ??= ghost.downlinkSnr;
        if ((ghost.provenAt ?? 0) > (target.provenAt ?? 0)) {
          target.provenAt = ghost.provenAt;
        }
        if ((ghost.lastHeardAt ?? 0) > (target.lastHeardAt ?? 0)) {
          target.lastHeardAt = ghost.lastHeardAt;
        }
        target.failedSinceProof =
            math.max(target.failedSinceProof, ghost.failedSinceProof);
        if (ghost.lastSeen > target.lastSeen) target.lastSeen = ghost.lastSeen;
        if (ghost.tier.index > target.tier.index) target.tier = ghost.tier;
        target
          ..carried += ghost.carried
          ..notHeard += ghost.notHeard
          ..showings += ghost.showings
          ..inUse = target.inUse || ghost.inUse
          ..fromBefore = target.fromBefore || ghost.fromBefore
          ..filed = math.max(target.filed, ghost.filed)
          ..listRank ??= ghost.listRank;
        if ((ghost.shownAt ?? 0) > (target.shownAt ?? 0)) {
          target.shownAt = ghost.shownAt;
        }
      }
      _dirty.add(bucket);
    }
    _index();
    for (final pk in knownContacts.keys
        .where((k) => k != k.toLowerCase())
        .toList()) {
      final ghost = knownContacts.remove(pk)!;
      final lower = pk.toLowerCase();
      final kept = knownContacts[lower];
      if (kept == null || ghost.lastRefreshed > kept.lastRefreshed) {
        knownContacts[lower] = ghost;
      }
      _dirtyContacts
        ..add(pk)
        ..add(lower);
    }
  }

  Future<void> load() async {
    for (final row in await _db.select(_db.contactIngress).get()) {
      entries[(row.ownerPubkey, row.repeaterHash)] = IngressEntry(
        weight: row.weight,
        lastSeen: row.lastSeen,
        tier: EvidenceTier.values.byName(row.evidence),
      )
        ..provenAt = row.provenAt
        ..uplinkSnr = row.uplinkSnr
        ..downlinkSnr = row.downlinkSnr
        ..finalCount = row.finalCount
        ..penultimateCount = row.penultimateCount
        ..provenCount = row.provenCount
        ..lastHeardAt = row.lastHeardAt
        ..failedSinceProof = row.failedSinceProof
        ..carried = row.carried
        ..notHeard = row.notHeard
        ..showings = row.showings
        ..shownAt = row.shownAt
        ..inUse = row.inUse ?? false
        ..fromBefore = row.inUse == null
        ..filed = row.filed
        ..listRank = row.listRank;
    }
    _index();
    for (final row in await _db.select(_db.knownContacts).get()) {
      knownContacts[row.contactPubkey] =
          (name: row.name, lastRefreshed: row.lastRefreshed);
    }
  }

  /// [_byOwner], [_inUse], [_unsettled] and the filing order from the rows,
  /// after they were loaded, restored or folded.
  void _index() {
    _byOwner.clear();
    _inUse.clear();
    _unsettled.clear();
    for (final MapEntry(key: (owner, hash), value: e) in entries.entries) {
      (_byOwner[owner] ??= {})[hash] = e;
      if (e.inUse) _inUse[owner] = hash;
      if (e.fromBefore) _unsettled.add(owner);
      _filed = math.max(_filed, e.filed);
    }
  }

  Future<void> flush() async {
    if (_dirty.isEmpty && _dirtyContacts.isEmpty && _deleted.isEmpty) return;
    final dirty = _dirty.toList();
    final dirtyContacts = _dirtyContacts.toList();
    final deleted = _deleted.toList();
    _dirty.clear();
    _dirtyContacts.clear();
    _deleted.clear();

    await _db.batch((batch) {
      // Deletes first: a row removed by a sweep and re-recorded before
      // the flush must end up inserted, not dropped.
      for (final key in deleted) {
        batch.deleteWhere(
            _db.contactIngress,
            (t) =>
                t.ownerPubkey.equals(key.$1) & t.repeaterHash.equals(key.$2));
      }
      for (final key in dirty) {
        final e = entries[key];
        if (e == null) continue;
        batch.insert(
          _db.contactIngress,
          ContactIngressCompanion.insert(
            ownerPubkey: key.$1,
            repeaterHash: key.$2,
            weight: e.weight,
            lastSeen: e.lastSeen,
            evidence: e.tier.name,
            provenAt: Value(e.provenAt),
            uplinkSnr: Value(e.uplinkSnr),
            downlinkSnr: Value(e.downlinkSnr),
            finalCount: Value(e.finalCount),
            penultimateCount: Value(e.penultimateCount),
            provenCount: Value(e.provenCount),
            lastHeardAt: Value(e.lastHeardAt),
            failedSinceProof: Value(e.failedSinceProof),
            carried: Value(e.carried),
            notHeard: Value(e.notHeard),
            showings: Value(e.showings),
            shownAt: Value(e.shownAt),
            inUse: Value(e.fromBefore ? null : e.inUse),
            filed: Value(e.filed),
            listRank: Value(e.listRank),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
      for (final pk in dirtyContacts) {
        final c = knownContacts[pk];
        if (c == null) {
          // Folded into its lowercase key by normalizeKeys.
          batch.deleteWhere(
              _db.knownContacts, (t) => t.contactPubkey.equals(pk));
          continue;
        }
        batch.insert(
          _db.knownContacts,
          KnownContactsCompanion.insert(
            contactPubkey: pk,
            name: c.name,
            lastRefreshed: c.lastRefreshed,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    }).onError<Object>((e, stack) {
      // Saved at the next flush.
      _dirty.addAll(dirty);
      _dirtyContacts.addAll(dirtyContacts);
      _deleted.addAll(deleted);
      Error.throwWithStackTrace(e, stack);
    });
  }
}
