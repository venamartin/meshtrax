/// A YouTube video link in a message, shown with the video's thumbnail.
class YouTubeLink {
  const YouTubeLink(this.videoId, this.url);

  /// The 11-character video ID.
  final String videoId;

  /// The link as written, opened when the thumbnail is tapped.
  final String url;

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

  /// The first YouTube video link in [text], or null.
  static YouTubeLink? find(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    var url = _token.matchAsPrefix(text, match.start)!.group(0)!;
    url = url.replaceFirst(_trailing, '');
    if (!url.toLowerCase().startsWith('http')) url = 'https://$url';
    return YouTubeLink(match.group(1)!, url);
  }
}
