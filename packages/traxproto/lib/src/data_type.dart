/// MeshTrax's one MeshCore group data type (`docs/number_allocations.md`,
/// meshcore-dev/MeshCore#3925). Every MeshTrax channel packet goes as it,
/// and its first byte says what the packet is: the kind ([MeshTraxKind]) in
/// the low 4 bits, that kind's version in the high 4.
///
/// MeshTrax 1.12.0 sent photos as 0x0170 in an older layout, which starts
/// with the sender's key instead. Later releases don't read them, but one
/// whose first key byte happens to be a kind's first byte can be misread.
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

  /// The kind of the packet [data], 0 if it is empty.
  static int of(List<int> data) => data.isEmpty ? 0 : data[0] & 0x0F;
}
