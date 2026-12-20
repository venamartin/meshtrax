import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../helpers/link_handler.dart';
import '../helpers/youtube_link.dart';
import '../l10n/l10n.dart';
import '../utils/app_logger.dart';

/// A YouTube link's picture with a play mark, and the video's short link
/// below it in smaller type ([YouTubeLink.label]): a tap on either opens the
/// link as written, as a tap on any link does. The pictures in
/// [YouTubeLink.pictureUrls] are tried in turn and the first YouTube has
/// shows: a Short's uploaded cover whole, or else the middle of its
/// thumbnail, in a box of the Short's own shape; any other video's whole
/// in a 16:9 box. Until the picture is here, and with no internet, the
/// short link shows alone at the message's own size.
class YouTubeThumbnail extends StatefulWidget {
  const YouTubeThumbnail({
    super.key,
    required this.link,
    required this.style,
    this.trailing = const [],
    this.textInset = 0,
    this.askFirst = false,
  });

  final YouTubeLink link;

  /// Load the picture on a tap, not at once ([PreviewTrust]).
  final bool askFirst;

  /// The message text's style.
  final TextStyle style;

  /// What ends the message's last line: its status and reaction marks.
  final List<Widget> trailing;

  /// Room either side of the link, in a bubble whose thin edge lets the
  /// picture reach almost to its sides.
  final double textInset;

  static const maxWidth = 320.0;

  /// A tall picture's box at its narrowest; it is as wide as its link when
  /// that is wider (a larger chat text size), so the link ends inside it,
  /// unless that would make it taller than [tallHeight].
  static const shortWidth = 192.0;

  /// The tallest a tall picture's box gets: the narrowest Short's at
  /// [shortWidth].
  static const tallHeight = shortWidth * 21 / 9;
  static const linkScale = 0.8;

  @override
  State<YouTubeThumbnail> createState() => _YouTubeThumbnailState();
}

class _YouTubeThumbnailState extends State<YouTubeThumbnail> {
  /// For each video, the first of its pictures YouTube may have this run:
  /// an index into [YouTubeLink.pictureUrls]. A row that comes back into
  /// view starts there, and doesn't ask again for a picture YouTube said
  /// (404) it hasn't.
  static final _found = <String, int>{};

  /// Each Short's own shape, width over height, from its first frame: a
  /// screen recording is narrower than 9:16, and a /shorts/ link to an
  /// ordinary video is wide.
  static final _shapes = <String, double>{};

  /// Videos whose picture the user tapped to load this run.
  static final _tapped = <String>{};

  YouTubeLink get _link => widget.link;
  String get _key => '${_link.videoId} ${_link.isShort}';
  bool get _waiting => widget.askFirst && !_tapped.contains(_key);

  int _step = 0;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  ImageInfo? _picture;
  ImageStream? _shapeStream;
  ImageStreamListener? _shapeListener;

  /// YouTube had no first frame, or there was no answer: 9:16.
  bool _shapeMissing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(YouTubeThumbnail old) {
    super.didUpdateWidget(old);
    if (old.link.videoId != _link.videoId ||
        old.link.isShort != _link.isShort) {
      _stop();
      _stopShape();
      _start();
    } else if (old.askFirst && !widget.askFirst) {
      _start();
    }
  }

  /// Asks for the picture, and a Short's shape, unless it waits for a tap.
  void _start() {
    if (_waiting) return;
    if (_stream == null && _picture == null) _load(_found[_key] ?? 0);
    _loadShape();
  }

  void _tapToLoad() {
    _tapped.add(_key);
    setState(_start);
  }

  @override
  void dispose() {
    _stop();
    _stopShape();
    super.dispose();
  }

  /// Asks for a Short's first frame, for its shape, unless it is known or
  /// already asked for.
  void _loadShape() {
    final id = _link.videoId;
    if (!_link.isShort || _shapes.containsKey(id) || _shapeStream != null) {
      return;
    }
    _shapeMissing = false;
    final listener = ImageStreamListener(
      (frame, _) {
        _shapes[id] = frame.image.width / frame.image.height;
        frame.dispose();
        _stopShape();
        if (mounted) setState(() {});
      },
      onError: (error, _) {
        appLogger.warn(
          '$id frame0.jpg: ${error.runtimeType} $error',
          tag: 'YouTube',
        );
        _stopShape();
        if (mounted) setState(() => _shapeMissing = true);
      },
    );
    _shapeListener = listener;
    _shapeStream = NetworkImage(
      _link.shapeUrl,
    ).resolve(createLocalImageConfiguration(context))..addListener(listener);
  }

  void _stopShape() {
    final listener = _shapeListener;
    if (listener != null) _shapeStream?.removeListener(listener);
    _shapeStream = null;
    _shapeListener = null;
  }

  void _stop() {
    final listener = _listener;
    if (listener != null) _stream?.removeListener(listener);
    _stream = null;
    _listener = null;
    _picture?.dispose();
    _picture = null;
  }

  /// Asks for picture [step], or for none when [step] is past the last.
  void _load(int step) {
    _step = step;
    final urls = _link.pictureUrls;
    if (step >= urls.length) return;
    final url = urls[step];
    // An uploaded cover can be 1080x1920: decoded no wider than the widest
    // box.
    final ImageProvider provider = url.endsWith('/sardefault.jpg')
        ? ResizeImage(
            NetworkImage(url),
            width:
                (YouTubeThumbnail.maxWidth *
                        MediaQuery.devicePixelRatioOf(context))
                    .round(),
          )
        : NetworkImage(url);
    final listener = ImageStreamListener(_loaded, onError: _failed);
    _listener = listener;
    _stream = provider.resolve(createLocalImageConfiguration(context))
      ..addListener(listener);
  }

  void _loaded(ImageInfo picture, bool _) {
    if (!mounted) {
      picture.dispose();
      return;
    }
    _found[_key] = _step;
    setState(() {
      _picture?.dispose();
      _picture = picture;
    });
  }

  /// When YouTube answers with an error, the next picture is asked for. A
  /// 404 (it hasn't that picture) is remembered, unless it was the last
  /// one: a video that has none yet, as just after its upload, is asked
  /// again when it next comes into view. Any other answer (a rate limit, a
  /// server error) isn't remembered. With no answer at all (no internet)
  /// the link shows alone, and the row asks again when it next comes into
  /// view.
  void _failed(Object error, StackTrace? _) {
    final next = _step + 1;
    appLogger.warn(
      '${_link.videoId} ${_link.pictureUrls[_step].split('/').last}: '
      '${error.runtimeType} $error',
      tag: 'YouTube',
    );
    _stop();
    if (!mounted) return;
    if (error is NetworkImageLoadException) {
      if (error.statusCode == 404 && next < _link.pictureUrls.length) {
        _found[_key] = next;
      }
      _load(next);
    } else {
      _step = _link.pictureUrls.length;
    }
    setState(() {});
  }

  TextStyle _smallStyle() => widget.style.copyWith(
    fontSize: (widget.style.fontSize ?? 14) * YouTubeThumbnail.linkScale,
  );

  /// How wide the short link is drawn under the picture.
  double _linkWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: _link.label,
        // As the line is drawn: the app's text style under the link's.
        style: DefaultTextStyle.of(context).style
            .merge(_smallStyle().copyWith(fontWeight: FontWeight.w600)),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  void _open(BuildContext context) =>
      LinkHandler.handleLinkTap(context, _link.url);

  Widget _linkLine(BuildContext context, TextStyle style) => Padding(
    padding: EdgeInsets.symmetric(horizontal: widget.textInset),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: GestureDetector(
            onTap: () => _open(context),
            child: Text(
              _link.label,
              style: style.copyWith(
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor:
                    style.color ?? DefaultTextStyle.of(context).style.color,
              ),
            ),
          ),
        ),
        ...widget.trailing,
      ],
    ),
  );

  /// Flat, above the link: what a tap loads.
  Widget _waitingForTap(BuildContext context) {
    final color = (widget.style.color ?? DefaultTextStyle.of(context).style.color)
        ?.withValues(alpha: 0.7);
    return Padding(
      padding: EdgeInsets.only(top: _link.otherText.isEmpty ? 0 : 6),
      child: GestureDetector(
        onTap: _tapToLoad,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            color: color?.withValues(alpha: 0.08),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.smart_display_outlined, color: color),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    context.l10n.chat_tapToLoadPreview,
                    style: TextStyle(fontSize: 13, color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The link alone at the message's size, while the picture loads or when
    // there is none.
    final alone = Padding(
      padding: EdgeInsets.symmetric(vertical: widget.textInset / 2),
      child: _linkLine(context, widget.style),
    );
    if (_waiting) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [_waitingForTap(context), alone],
      );
    }
    final picture = _picture;
    if (picture == null) return alone;
    final w = picture.image.width, h = picture.image.height;
    // An uploaded cover comes in its own shape. The other pictures are
    // wide, a Short's cover (a frame of it) in their middle.
    final shape = h > w
        ? w / h
        : _link.isShort
        ? _shapes[_link.videoId] ?? (_shapeMissing ? 9 / 16 : null)
        : 16 / 9;
    if (shape == null) return alone;
    final tall = shape <= 1;
    final cut = tall && h <= w;
    // No taller than 9:21, past the narrowest phone screen recordings.
    final aspect = tall ? shape.clamp(9 / 21, 1.0) : 16 / 9;
    final width = tall
        ? min(
            (_linkWidth(context) + 2 * widget.textInset + 4).clamp(
              YouTubeThumbnail.shortWidth,
              YouTubeThumbnail.maxWidth,
            ),
            YouTubeThumbnail.tallHeight * aspect,
          )
        : YouTubeThumbnail.maxWidth;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: _link.otherText.isEmpty ? 0 : 6,
            bottom: 4,
          ),
          // Its own width, not the picture's: in a bubble as wide as its
          // picture a small still would make it narrower.
          child: SizedBox(
            width: width,
            child: AspectRatio(
              aspectRatio: aspect,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // A Short's cover cut from a wide picture is its middle,
                    // in the Short's shape, shown as wide as the box: the
                    // blurred sides fall outside it, with 1% more off each
                    // edge, as the small first frame's shape can be a pixel
                    // out. Any other picture covers its box, which cuts
                    // hqdefault's bars above and below a wide video.
                    RawImage(
                      image: picture.image,
                      scale: cut ? h * aspect / width / 1.02 : picture.scale,
                      fit: cut ? BoxFit.none : BoxFit.cover,
                    ),
                    // A Short's title sits in its middle: its play mark is
                    // smaller, low down.
                    Align(
                      alignment: tall
                          ? const Alignment(0, 0.68)
                          : Alignment.center,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(tall ? 4 : 6),
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: tall ? 26 : 36,
                          ),
                        ),
                      ),
                    ),
                    Material(
                      type: MaterialType.transparency,
                      child: InkWell(onTap: () => _open(context)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _linkLine(context, _smallStyle()),
      ],
    );
  }
}
