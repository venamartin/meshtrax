import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/link_handler.dart';
import '../helpers/youtube_link.dart';

/// A YouTube link's picture with a play mark, and the video's short link
/// below it in smaller type ([YouTubeLink.label]): a tap on either opens the
/// link as written, as a tap on any link does. The pictures in
/// [YouTubeLink.pictureUrls] are tried in turn and the first YouTube has
/// shows: one at least as tall as it is wide (a Short's) in a 3:4 box, a
/// wider one in a 16:9 box. Until the picture is here, and with no
/// internet, the short link shows alone at the message's own size.
class YouTubeThumbnail extends StatefulWidget {
  const YouTubeThumbnail({
    super.key,
    required this.link,
    required this.style,
    this.trailing = const [],
    this.textInset = 0,
  });

  final YouTubeLink link;

  /// The message text's style.
  final TextStyle style;

  /// What ends the message's last line: its status and reaction marks.
  final List<Widget> trailing;

  /// Room either side of the link, in a bubble whose thin edge lets the
  /// picture reach almost to its sides.
  final double textInset;

  static const maxWidth = 320.0;

  /// A tall picture's box at its narrowest; it is as wide as its link when
  /// that is wider (a larger chat text size), so the link ends inside it.
  static const shortWidth = 192.0;
  static const linkScale = 0.8;

  /// Whether a picture ([rgba] pixels, [width] wide) is one flat colour:
  /// fewer than 1 in 100 of its pixels (every fourth, across and down) are
  /// more than 24 away from its usual colour in red, green or blue. Of 281
  /// first frames of Shorts, the blank ones had at most 0.3 in 100 such
  /// pixels and the faintest real picture, a pale logo on white, 2.7.
  @visibleForTesting
  static bool isBlank(ByteData rgba, int width) {
    final height = rgba.lengthInBytes ~/ (4 * width);
    final spots = [
      for (var y = 0; y < height; y += 4)
        for (var x = 0; x < width; x += 4) (y * width + x) * 4,
    ];
    // The middle value of one channel over the spots.
    int usual(int channel) {
      final counts = List.filled(256, 0);
      for (final i in spots) {
        counts[rgba.getUint8(i + channel)]++;
      }
      var seen = 0;
      for (var value = 0; value < 255; value++) {
        seen += counts[value];
        if (seen * 2 > spots.length) return value;
      }
      return 255;
    }

    final colour = [usual(0), usual(1), usual(2)];
    final off = spots.where(
      (i) =>
          [0, 1, 2].any((c) => (rgba.getUint8(i + c) - colour[c]).abs() > 24),
    );
    return off.length * 100 < spots.length;
  }

  @override
  State<YouTubeThumbnail> createState() => _YouTubeThumbnailState();
}

class _YouTubeThumbnailState extends State<YouTubeThumbnail> {
  /// For each video, the first of its pictures YouTube may have this run:
  /// an index into [YouTubeLink.pictureUrls]. A row that comes back into
  /// view starts there, and doesn't ask again for pictures YouTube said
  /// (404) it hasn't, or past a first frame that was blank.
  static final _found = <String, int>{};

  /// The videos whose first frame was found not blank: it shows at once
  /// when its row comes back into view.
  static final _framesSeen = <String>{};

  YouTubeLink get _link => widget.link;
  String get _key => '${_link.videoId} ${_link.isShort}';

  int _step = 0;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  ImageInfo? _picture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_stream == null && _picture == null) _load(_found[_key] ?? 0);
  }

  @override
  void didUpdateWidget(YouTubeThumbnail old) {
    super.didUpdateWidget(old);
    if (old.link.videoId != _link.videoId ||
        old.link.isShort != _link.isShort) {
      _stop();
      _load(_found[_key] ?? 0);
    }
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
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
    // A tall still can be 1080 wide: decoded no wider than the widest box.
    final ImageProvider provider = ResizeImage.resizeIfNeeded(
      step < urls.length - 1
          ? (YouTubeThumbnail.maxWidth * MediaQuery.devicePixelRatioOf(context))
                .round()
          : null,
      null,
      NetworkImage(urls[step]),
    );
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
    if (_link.pictureUrls[_step].endsWith('/frame0.jpg') &&
        !_framesSeen.contains(_key)) {
      _checkFrame(picture);
    } else {
      _show(picture);
    }
  }

  void _show(ImageInfo picture) {
    _found[_key] = _step;
    setState(() {
      _picture?.dispose();
      _picture = picture;
    });
  }

  /// Some older Shorts start on a black or one-colour frame, which in a
  /// tall box looks like no picture at all: the next picture (the wide
  /// one) is asked for instead.
  Future<void> _checkFrame(ImageInfo picture) async {
    final listener = _listener;
    final pixels = await picture.image.toByteData().catchError((_) => null);
    // Not ==: a listener of this row's next picture equals this one.
    if (!mounted || !identical(_listener, listener)) {
      picture.dispose();
      return;
    }
    if (pixels == null ||
        !YouTubeThumbnail.isBlank(pixels, picture.image.width)) {
      _framesSeen.add(_key);
      _show(picture);
      return;
    }
    picture.dispose();
    final next = _step + 1;
    _stop();
    _load(next);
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

  @override
  Widget build(BuildContext context) {
    final picture = _picture;
    if (picture == null) {
      // The link alone at the message's size, while the picture loads or
      // when there is none.
      return Padding(
        padding: EdgeInsets.symmetric(vertical: widget.textInset / 2),
        child: _linkLine(context, widget.style),
      );
    }
    final tall = picture.image.height >= picture.image.width;
    final width = tall
        ? (_linkWidth(context) + 2 * widget.textInset + 4).clamp(
            YouTubeThumbnail.shortWidth,
            YouTubeThumbnail.maxWidth,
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
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: AspectRatio(
              aspectRatio: tall ? 3 / 4 : 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // hqdefault is 4:3 with bars above and below a wide
                    // video, and a tall still is 9:16 or squarer: covering
                    // cuts each to its box.
                    RawImage(
                      image: picture.image,
                      scale: picture.scale,
                      fit: BoxFit.cover,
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
