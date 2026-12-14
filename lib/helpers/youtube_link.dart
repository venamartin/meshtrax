/// A YouTube video link in a message, shown with the video's thumbnail.
class YouTubeLink {
  const YouTubeLink(
    this.videoId,
    this.url, {
    this.otherText = '',
    this.isShort = false,
    this.start,
  });

  /// The 11-character video ID.
  final String videoId;

  /// The link as written, opened when the thumbnail is tapped.
  final String url;

  /// The message's text without the link: it shows above the thumbnail, and
  /// the link below it.
  final String otherText;

  /// A `/shorts/` link: a tall video, shown with a tall picture.
  final bool isShort;

  /// Where the link starts the video (`t=` or `start=`); null from the top.
  final Duration? start;

  /// The video's thumbnail, 4:3 and 480 wide: only the ID goes to YouTube.
  /// Every video has it.
  String get thumbnailUrl => 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';

  /// Where the picture may be, best first. A Short's maker can upload a
  /// cover: `sardefault` is that cover in its own shape, and only Shorts
  /// with one have it. Then the video's thumbnail, the one its maker chose
  /// (or YouTube's, where they chose none): 1280x720, which videos uploaded
  /// below HD haven't, then [thumbnailUrl]. A Short's tall thumbnail is in
  /// the middle of each, on a blurred copy of itself.
  List<String> get pictureUrls => [
    if (isShort) 'https://i.ytimg.com/vi/$videoId/sardefault.jpg',
    'https://i.ytimg.com/vi/$videoId/maxresdefault.jpg',
    thumbnailUrl,
  ];

  /// The video's first frame, small (about 10 KB) and in the video's own
  /// shape: a Short's tall thumbnail, a frame of the video, is cut from
  /// the middle of the wide pictures in this shape.
  String get shapeUrl => 'https://i.ytimg.com/vi/$videoId/frame0.jpg';

  /// What shows under the picture: the video alone, however it was shared
  /// (`www.`, `m.`, a playlist, a share tag), with its start time. A tap
  /// opens [url] as written.
  String get label {
    final at = start;
    final video = isShort ? 'youtube.com/shorts/$videoId' : 'youtu.be/$videoId';
    return at == null ? video : '$video · ${_clock(at)}';
  }

  static String _clock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60), s = two(d.inSeconds.remainder(60));
    return d.inHours > 0 ? '${d.inHours}:${two(m)}:$s' : '$m:$s';
  }

  // The forms YouTube's Share button and browsers give: watch?v=, youtu.be,
  // shorts, live and embed, on www., m. or music. A link must start a word,
  // so notyoutube.com is no match. `videoseries` and `live_stream` are
  // embed pages, not videos.
  static final _pattern = RegExp(
    r'(?<![\w.@/-])(?:https?://|www\.)(?:(?:www|m|music)\.)?'
    r'(?:youtube\.com/(?:watch\?(?:[^\s#]*?&)??v=|(shorts)/|live/|embed/)'
    r'|youtu\.be/)'
    r'(?!(?:videoseries|live_stream)(?![A-Za-z0-9_-]))'
    r'([A-Za-z0-9_-]{11})(?![A-Za-z0-9_-])',
    caseSensitive: false,
  );

  static final _token = RegExp(r'\S+');
  static final _trailing = RegExp(r'''[.,;:!?)\]}'"*>]+$''');
  static final _opening = RegExp(r'[(\[<*]+$');
  // 42, 42s, 1m30s, 1h2m3s; seven digits at most, so it can't overflow.
  static final _time = RegExp(
    r'^(?:(\d{1,7})h)?(?:(\d{1,7})m)?(?:(\d{1,7})s?)?$',
  );

  /// The first YouTube video link in [text], or null.
  static YouTubeLink? find(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    final token = _token.matchAsPrefix(text, match.start)!;
    var url = token.group(0)!.replaceFirst(_trailing, '');
    if (!url.toLowerCase().startsWith('http')) url = 'https://$url';
    final before = text.substring(0, match.start).replaceFirst(_opening, '');
    return YouTubeLink(
      match.group(2)!,
      url,
      otherText: _join(before, text.substring(token.end)),
      isShort: match.group(1) != null,
      start: _start(url),
    );
  }

  /// The start time, or null: from the top, or when the link's query can't
  /// be read (a `%` code that isn't UTF-8, as when a message cuts a link
  /// mid-letter) or says something no video has.
  static Duration? _start(String url) {
    final Map<String, String>? q;
    try {
      q = Uri.tryParse(url)?.queryParameters;
    } on FormatException {
      return null;
    }
    final m = _time.firstMatch(q?['t'] ?? q?['start'] ?? '');
    if (m == null) return null;
    int n(int g) => int.tryParse(m.group(g) ?? '') ?? 0;
    final d = Duration(hours: n(1), minutes: n(2), seconds: n(3));
    return d == Duration.zero || d >= const Duration(days: 1) ? null : d;
  }

  /// The text on either side of the link, as one: a line break where the
  /// link stood on a line of its own, a space where it stood in a sentence.
  static String _join(String before, String after) {
    final head = before.trimRight();
    final tail = after.trimLeft();
    if (head.isEmpty || tail.isEmpty) return head + tail;
    final gap =
        before.substring(head.length) +
        after.substring(0, after.length - tail.length);
    return '$head${gap.contains('\n') ? '\n' : ' '}$tail';
  }
}
