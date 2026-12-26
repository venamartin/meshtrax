import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/channel_store.dart';
import 'package:meshtrax/storage/contact_discovery_store.dart';
import 'package:meshtrax/storage/contact_store.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The mirror stores (saved contacts, cached channel slots) reflect radio
// state, so whole-list replacement is the correct write. The discovery store
// is NOT a mirror — nothing can regenerate it — so its contract is
// upsert-per-key plus targeted deletes, and no write may erase rows the
// caller didn't name. These tests pin roundtrip fidelity (including the
// route width), node-scope isolation, those write semantics, and the channel
// store's one-time legacy prefs import.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Contact contact(int seed, {String? name}) {
    return Contact(
      publicKey: Uint8List.fromList(List.filled(32, seed)),
      name: name ?? 'Contact $seed',
      type: 1,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 1,
      lastSeen: DateTime.fromMillisecondsSinceEpoch(1753000000000 + seed),
    );
  }

  // A 2-hop route at 2-byte width: A277 → BEEF. Read at 1 byte, the same
  // bytes looked like four hops — the cache once dropped the width.
  Contact routed(int seed) => contact(seed).copyWith(
        pathLength: 2,
        path: Uint8List.fromList([0xA2, 0x77, 0xBE, 0xEF]),
        pathHashSize: 2,
        inboundPath: Uint8List.fromList([0x10, 0x00]),
        inboundHopCount: 1,
        inboundPathHashSize: 2,
        pathOverride: 2,
        pathOverrideBytes: Uint8List.fromList([0xA2, 0x77]),
        pathOverrideHashSize: 1,
      );

  // Rewrites cached rows the way the app wrote them before the width was
  // persisted.
  Future<void> stripWidth(String table) => AppDatabase.instance.customStatement(
        "UPDATE $table SET payload = json_remove(payload, '\$.pathHashSize')",
      );

  Channel channel(int index, {String? name}) {
    return Channel(
      index: index,
      name: name ?? 'Channel $index',
      psk: Uint8List.fromList(List.filled(16, index + 1)),
    );
  }

  String channelBlob(List<Channel> channels) {
    return jsonEncode([
      for (final ch in channels)
        {
          'index': ch.index,
          'name': ch.name,
          'psk': base64Encode(ch.psk),
          'unreadCount': ch.unreadCount,
        },
    ]);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  group('ContactStore', () {
    late ContactStore store;

    setUp(() {
      store = ContactStore();
      store.setPublicKeyHex = 'deadbeef00cafe';
    });

    test('roundtrips saved contacts', () async {
      await store.saveContacts([contact(1), contact(2)]);

      final loaded = await store.loadContacts();

      expect(loaded, hasLength(2));
      final byName = {for (final c in loaded) c.name: c};
      expect(byName['Contact 1']!.publicKeyHex, contact(1).publicKeyHex);
      expect(byName['Contact 1']!.lastSeen, contact(1).lastSeen);
    });

    test('save replaces the whole list (radio-mirror semantics)', () async {
      await store.saveContacts([contact(1), contact(2)]);
      await store.saveContacts([contact(2, name: 'Renamed')]);

      final loaded = await store.loadContacts();

      expect(loaded, hasLength(1));
      expect(loaded.single.name, 'Renamed');
    });

    test('contacts are isolated per node scope', () async {
      await store.saveContacts([contact(1)]);

      final other = ContactStore();
      other.setPublicKeyHex = 'feedface00beef';

      expect(await other.loadContacts(), isEmpty);
      expect(await store.loadContacts(), hasLength(1));
    });

    test('does nothing without a node scope', () async {
      final unscoped = ContactStore();
      await unscoped.saveContacts([contact(1)]);
      expect(await unscoped.loadContacts(), isEmpty);
    });

    test('keeps a short contact list per node scope', () async {
      await store.saveShortList((shortBy: 2, missing: {'aa11', 'bb22'}));

      final other = ContactStore();
      other.setPublicKeyHex = 'feedface00beef';
      expect(other.loadShortList(), isNull);

      final kept = store.loadShortList();
      expect(kept?.shortBy, 2);
      expect(kept?.missing, {'aa11', 'bb22'});

      await store.saveShortList(null);
      expect(store.loadShortList(), isNull);
    });

    test('an empty cache drops the sync cursor, a populated one keeps it',
        () async {
      await store.saveSyncCursor(1234);
      await store.saveContacts([contact(1)]);
      await store.loadContacts();
      expect(store.loadSyncCursor(), 1234);

      await store.saveContacts([]);
      await store.loadContacts();
      expect(store.loadSyncCursor(), 0);
    });

    test('keeps the route width, so a 2-byte route stays 2 hops', () async {
      await store.saveContacts([routed(1)]);

      final loaded = (await store.loadContacts()).single;

      expect(loaded.pathHashSize, 2);
      expect(loaded.pathLength, 2);
      expect(loaded.displayPathString, 'A277,BEEF');
      expect(loaded.inboundPathHashSize, 2);
      expect(loaded.pathOverrideHashSize, 1);
      expect(loaded.pathLabel, '2 hops (forced)');
    });

    test('skips a row saved without a width', () async {
      await store.saveContacts([contact(1), routed(2)]);
      await stripWidth('contact_rows');

      expect(await store.loadContacts(), isEmpty);
    });

    test('the v7 upgrade keeps rows and clears only their routes', () async {
      // Rows as the app wrote them before any width was persisted.
      await store.saveContacts([contact(1), routed(2)]);
      await AppDatabase.instance.customStatement(
        "UPDATE contact_rows SET payload = json_remove(payload, "
        "'\$.pathHashSize', '\$.inboundPathHashSize', '\$.pathOverrideHashSize')",
      );

      await AppDatabase.clearCachedRoutesV7(AppDatabase.instance);

      final byName = {for (final c in await store.loadContacts()) c.name: c};
      expect(byName.keys, containsAll(['Contact 1', 'Contact 2']));
      final c2 = byName['Contact 2']!;
      expect(c2.pathLength, -1);
      expect(c2.path, isEmpty);
      expect(c2.inboundPath, isEmpty);
      expect(c2.inboundHopCount, isNull);
      expect(c2.pathOverride, 2);
      expect(c2.pathOverrideBytes, [0xA2, 0x77]);
      expect(c2.pathOverrideHashSize, isNull);
      expect(c2.lastMessageAt, routed(2).lastMessageAt);
    });
  });

  group('ContactDiscoveryStore', () {
    late ContactDiscoveryStore store;

    setUp(() {
      store = ContactDiscoveryStore();
    });

    test('roundtrips discovered contacts', () async {
      await store.upsertContacts([contact(4), contact(5)]);

      final loaded = await store.loadContacts();

      expect(loaded.map((c) => c.name), containsAll(['Contact 4', 'Contact 5']));
    });

    test('discovery results are shared across store instances', () async {
      await store.upsertContacts([contact(4)]);

      expect(await ContactDiscoveryStore().loadContacts(), hasLength(1));
    });

    test('upsert updates named rows and touches nothing else', () async {
      await store.upsertContacts([contact(4), contact(5)]);
      await store.upsertContacts([contact(5, name: 'Renamed')]);

      final byKey = {
        for (final c in await store.loadContacts()) c.publicKeyHex: c,
      };
      expect(byKey, hasLength(2));
      expect(byKey[contact(4).publicKeyHex]!.name, 'Contact 4');
      expect(byKey[contact(5).publicKeyHex]!.name, 'Renamed');
    });

    // Regression: an empty in-memory list (disconnect wipe racing the cache
    // load) once translated into DELETE-everything. Persisting nothing must
    // mean writing nothing.
    test('upserting an empty list erases nothing', () async {
      await store.upsertContacts([contact(4), contact(5)]);
      await store.upsertContacts([]);

      expect(await store.loadContacts(), hasLength(2));
    });

    test('remove deletes only the named keys', () async {
      await store.upsertContacts([contact(4), contact(5), contact(6)]);
      await store.removeContacts([contact(5).publicKeyHex]);
      await store.removeContacts([]);

      final loaded = await store.loadContacts();
      expect(loaded.map((c) => c.name), containsAll(['Contact 4', 'Contact 6']));
      expect(loaded, hasLength(2));
    });

    test('keeps the route width, so a 2-byte route stays 2 hops', () async {
      await store.upsertContacts([routed(6)]);

      final loaded = (await store.loadContacts()).single;

      expect(loaded.pathHashSize, 2);
      expect(loaded.pathLength, 2);
      expect(loaded.displayPathString, 'A277,BEEF');
    });

    test('skips a row saved without a width', () async {
      await store.upsertContacts([routed(6)]);
      await stripWidth('discovered_contact_rows');

      expect(await store.loadContacts(), isEmpty);
    });
  });

  group('ChannelStore', () {
    late ChannelStore store;

    setUp(() {
      store = ChannelStore();
      store.setPublicKeyHex = 'deadbeef00cafe';
    });

    test('roundtrips channels ordered by slot index', () async {
      await store.saveChannels([channel(3), channel(0), channel(1)]);

      final loaded = await store.loadChannels();

      expect(loaded.map((c) => c.index), [0, 1, 3]);
      expect(loaded.first.psk, channel(0).psk);
    });

    test('save replaces the whole slot table', () async {
      await store.saveChannels([channel(0), channel(1)]);
      await store.saveChannels([channel(1, name: 'Renamed')]);

      final loaded = await store.loadChannels();

      expect(loaded, hasLength(1));
      expect(loaded.single.name, 'Renamed');
    });

    test('channels are isolated per node scope', () async {
      await store.saveChannels([channel(0)]);

      final other = ChannelStore();
      other.setPublicKeyHex = 'feedface00beef';

      expect(await other.loadChannels(), isEmpty);
    });

    test('does nothing without a node scope', () async {
      final unscoped = ChannelStore();
      await unscoped.saveChannels([channel(0)]);
      expect(await unscoped.loadChannels(), isEmpty);
    });

    test('imports legacy scoped blob once and removes the key', () async {
      final prefs = PrefsManager.instance;
      await prefs.setString(store.keyFor, channelBlob([channel(0), channel(2)]));

      final loaded = await store.loadChannels();

      expect(loaded.map((c) => c.index), [0, 2]);
      expect(prefs.getString(store.keyFor), isNull);
      expect(await store.loadChannels(), hasLength(2));
    });

    test('imports legacy unscoped blob when scoped key is absent', () async {
      final prefs = PrefsManager.instance;
      await prefs.setString('channels', channelBlob([channel(1)]));

      final loaded = await store.loadChannels();

      expect(loaded.single.index, 1);
      expect(prefs.getString('channels'), isNull);
    });

    test('legacy blob never overwrites existing rows', () async {
      await store.saveChannels([channel(0, name: 'Live')]);
      final prefs = PrefsManager.instance;
      await prefs.setString(store.keyFor, channelBlob([channel(0, name: 'Stale')]));

      final loaded = await store.loadChannels();

      expect(loaded.single.name, 'Live');
      expect(prefs.getString(store.keyFor), isNull);
    });
  });
}
