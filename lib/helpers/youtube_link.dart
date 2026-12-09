/// A YouTube video link in a message, shown with the video's thumbnail.
class YouTubeLink {
  const YouTubeLink(this.videoId, this.url, {this.otherText = ''});

  /// The 11-character video ID.
  final String videoId;

  /// The link as written, opened when the thumbnail is tapped.
  final String url;

  /// The message's text without the link: it shows above the thumbnail, and
  /// the link below it.
  final String otherText;

  /// YouTube's own still for the video: only the ID goes to YouTube.
  String get thumbnailUrl => 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';

  // The forms YouTube's Share button and browsers give: watch?v=, youtu.be,
  // shorts, live and embed, on www., m. or music. A link must start a word,
  // so notyoutube.com is no match.
  static final _pattern = RegExp(
    r'(?<![\w.@/-])(?:https?://|www\.)(?:(?:www|m|music)\.)?'
    r'(?:youtube\.com/(?:watch\?(?:[^\s#]*?&)??v=|shorts/|live/|embed/)'
    r'|youtu\.be/)'
    r'([A-Za-z0-9_-]{11})(?![A-Za-z0-9_-])',
    caseSensitive: false,
  );

  static final _token = RegExp(r'\S+');
  static final _trailing = RegExp(r'''[.,;:!?)\]}'"*>]+$''');
  static final _opening = RegExp(r'[(\[<*]+$');

  /// The first YouTube video link in [text], or null.
  static YouTubeLink? find(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    final token = _token.matchAsPrefix(text, match.start)!;
    var url = token.group(0)!.replaceFirst(_trailing, '');
    if (!url.toLowerCase().startsWith('http')) url = 'https://$url';
    final before = text.substring(0, match.start).replaceFirst(_opening, '');
    return YouTubeLink(
      match.group(1)!,
      url,
      otherText: _join(before, text.substring(token.end)),
    );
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
