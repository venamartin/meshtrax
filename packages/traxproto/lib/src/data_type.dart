/// MeshTrax's one MeshCore group data type (`docs/number_allocations.md`,
/// meshcore-dev/MeshCore#3925). Every MeshTrax channel packet goes as it and
/// starts with the same 4 bytes:
///
/// ```
///   0    version << 4 | kind ([MeshTraxKind])
///   1-2  the first 2 bytes of the sender's public key
///   3    the kind's own 4 bits << 4; the low 4 bits are always 0
/// ```
///
/// MeshTrax 1.12.0 sent photos as 0x0170 in an older layout, and takes a
/// 0x0170 packet for one of its photos only when byte 3's low 4 bits aren't
/// 0. So 1.12.0 drops every packet of today's, and today's drops every one of
/// 1.12.0's ([MeshTraxKind.of] is 0 for it).
const int meshTraxDataType = 0x0170;

/// What a MeshTrax packet is: the low 4 bits of its first byte. 0 is never
/// sent. A reader ignores kinds it doesn't know.
abstract final class MeshTraxKind {
  /// TRAX: where a trip member is (packages/traxshare's TraxReport).
  static const int traxReport = 1;

  /// TRAX: a member's ask for the track pieces they're missing (TraxAsk).
  static const int traxAsk = 2;

  /// A packet of a photo (packages/traxpix, docs/technical/photos.md).
  static const int photo = 3;

  /// A request one node makes of another (docs/technical/channel-requests.md).
  static const int request = 4;

  /// A packet of a Trex, a line to follow (packages/traxtrex's packets.dart,
  /// docs/technical/trex-plan.md R5).
  static const int trex = 5;

  /// A packet of a voice note (packages/traxvoice,
  /// docs/technical/voice-plan.md).
  static const int voice = 6;

  /// The kind of the packet [data], or 0 when it isn't a MeshTrax packet:
  /// fewer than 4 bytes, or byte 3's low 4 bits set, as in MeshTrax 1.12.0's
  /// photos.
  static int of(List<int> data) =>
      data.length < 4 || data[3] & 0x0F != 0 ? 0 : data[0] & 0x0F;
}
