import '../connector/meshcore_protocol.dart'
    show hex2Uint8List, payloadTypeADVERT;
import '../services/path_graph/frame_adapter.dart'
    show parseAdvert, parseRawPacket;
import 'region_helper.dart';

class ChannelQrData {
  final String name;
  final String pskHex;

  /// The channel's region (`region_scope`), when the code has a usable one.
  final String? region;

  ChannelQrData({required this.name, required this.pskHex, this.region});
}

class ContactQrData {
  final String name;
  final String pubKeyHex;
  final int type;
  final double? latitude;
  final double? longitude;

  ContactQrData({
    required this.name,
    required this.pubKeyHex,
    required this.type,
    this.latitude,
    this.longitude,
  });
}

class MeshCoreQr {
  static const String _scheme = 'meshcore://';
  static const String _channelPrefix = 'meshcore://channel/add';
  static const String _contactPrefix = 'meshcore://contact/add';

  /// Encode a channel to meshcore format; [region] adds `region_scope`.
  static String encodeChannel(String name, String pskHex, {String? region}) {
    final encodedName = Uri.encodeComponent(name);
    final scope = region == null
        ? ''
        : '&region_scope=${Uri.encodeComponent(region)}';
    return '$_channelPrefix?name=$encodedName&secret=$pskHex$scope';
  }

  /// Encode a contact to meshcore format
  static String encodeContact(String name, String pubKeyHex, int type) {
    final encodedName = Uri.encodeComponent(name);
    return '$_contactPrefix?name=$encodedName&public_key=$pubKeyHex&type=$type';
  }

  /// Check if data is a valid channel QR
  static bool isChannelQr(String data) => parseChannelQr(data) != null;

  /// Parse a channel QR. A code with a malformed % escape is not one.
  static ChannelQrData? parseChannelQr(String data) {
    if (!data.startsWith(_channelPrefix)) return null;
    final Map<String, String> query;
    try {
      query = Uri.tryParse(data)?.queryParameters ?? const {};
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
    final name = query['name'];
    final secret = query['secret'];
    // 32 hex digits: any other secret would show as a channel to join and
    // then fail to.
    if (name == null ||
        secret == null ||
        !RegExp(r'^[0-9a-fA-F]{32}$').hasMatch(secret)) {
      return null;
    }
    final scope = query['region_scope'];
    final region = scope == null ? null : RegionHelper.normalize(scope);
    return ChannelQrData(
      name: name,
      pskHex: secret,
      region: region != null && RegionHelper.check(region) == null
          ? region
          : null,
    );
  }

  /// Check if data is a valid contact QR. A malformed % escape is not one.
  static bool isContactQr(String data) {
    if (!data.startsWith(_contactPrefix)) return false;
    try {
      final pubKey = Uri.tryParse(data)?.queryParameters['public_key'];
      return pubKey != null && pubKey.length == 64;
    } on FormatException {
      return false;
    } on ArgumentError {
      return false;
    }
  }

  /// Parse a contact QR
  static ContactQrData? parseContactQr(String data) {
    if (!data.startsWith(_contactPrefix)) return null;
    return parseContactParams(data);
  }

  /// Name, key and type from any link carrying `public_key=`
  /// (meshcore://contact/add, letsmesh.net). Read with regexes, not
  /// Uri.queryParameters, which throws on some emoji names.
  static ContactQrData? parseContactParams(String data) {
    final key = RegExp(r'[?&]public_key=([0-9a-fA-F]{64})').firstMatch(data);
    if (key == null) return null;
    var name = '';
    try {
      final match = RegExp(r'[?&]name=([^&]+)').firstMatch(data);
      if (match != null) name = Uri.decodeComponent(match.group(1)!);
    } catch (_) {
      // Undecodable name: keep the contact, without a name.
    }
    // Types 1 to 4 (companion, repeater, room, sensor), as in a contact
    // as text; any other is a companion.
    final type = int.tryParse(
      RegExp(r'[?&]type=(\d+)').firstMatch(data)?.group(1) ?? '',
    );
    return ContactQrData(
      name: name,
      pubKeyHex: key.group(1)!,
      type: type != null && type >= 1 && type <= 4 ? type : 1,
    );
  }

  /// A contact as text, `<public key hex:type:name>`, the way some apps
  /// post one in chat. Upper- or lowercase hex; types 1 to 4 (companion,
  /// repeater, room, sensor), anything else is ordinary text.
  static ContactQrData? parseContactText(String data) {
    final m = _contactText.firstMatch(data.trim());
    if (m == null) return null;
    final name = m.group(3)!.trim();
    if (name.isEmpty) return null;
    return ContactQrData(
      name: name,
      pubKeyHex: m.group(1)!.toLowerCase(),
      type: int.parse(m.group(2)!),
    );
  }

  /// The `<public key:type:name>` line the official app shares a contact
  /// as; [parseContactText] reads it back.
  static String encodeContactText(String name, String pubKeyHex, int type) {
    final clean = name.replaceAll(RegExp(r'[<>\r\n]'), '').trim();
    final key = pubKeyHex.toLowerCase();
    return '<$key:$type:${clean.isEmpty ? key.substring(0, 8) : clean}>';
  }

  static final _contactText = RegExp(r'^<([0-9a-fA-F]{64}):([1-4]):(.+)>$');

  /// A `<public key:type:name>` inside longer text; [parseContactText]
  /// reads the match.
  static final contactTextIn = RegExp(r'<[0-9a-fA-F]{64}:[1-4]:[^<>\r\n]+>');

  /// A contact card: `meshcore://` and the hex of a raw advert packet, as
  /// the firmware's `card` command and CMD_EXPORT_CONTACT give it. The
  /// signature is not checked, so a card is trusted as far as a
  /// contact/add link.
  static ContactQrData? parseAdvertCard(String data) {
    final text = data.trim();
    if (!text.toLowerCase().startsWith(_scheme)) return null;
    final hex = text.substring(_scheme.length).replaceAll(RegExp(r'\s'), '');
    if (hex.isEmpty ||
        hex.length.isOdd ||
        !RegExp(r'^[0-9a-fA-F]+$').hasMatch(hex)) {
      return null;
    }
    final packet = parseRawPacket(hex2Uint8List(hex));
    if (packet == null || packet.payloadType != payloadTypeADVERT) return null;
    final advert = parseAdvert(packet.payload);
    if (advert == null) return null;
    return ContactQrData(
      name: advert.name ?? '',
      pubKeyHex: advert.pubkeyHex,
      type: advert.type,
      latitude: advert.lat,
      longitude: advert.lon,
    );
  }
}
