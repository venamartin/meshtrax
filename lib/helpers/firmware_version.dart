/// Whether a radio's firmware version ("v1.19.0", "1.12.1-abc") is
/// [major].[minor] or later. An unknown version is not.
bool firmwareAtLeast(String? version, int major, int minor) {
  final m = RegExp(r'(\d+)\.(\d+)').firstMatch(version ?? '');
  if (m == null) return false;
  final a = int.parse(m.group(1)!);
  final b = int.parse(m.group(2)!);
  return a > major || (a == major && b >= minor);
}
