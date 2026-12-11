import 'package:material_ui/material_ui.dart';

import '../helpers/link_handler.dart';
import '../helpers/youtube_link.dart';

/// A YouTube link's picture with a play mark, and the video's short link
/// below it in smaller type ([YouTubeLink.label]): a tap on either opens the
/// link as written, as a tap on any link does. A Short gets a tall 3:4
/// picture: its cover, a frame from it where it has no cover, or the wide
/// one where YouTube has neither. Until the
/// picture is here, and with no internet, the short link shows alone at the
/// message's own size.
class YouTubeThumbnail extends StatelessWidget {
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

  /// A Short's picture at its narrowest; it is as wide as its link when
  /// that is wider (a larger chat text size), so the link ends inside it.
  static const shortWidth = 192.0;
  static const linkScale = 0.8;

  TextStyle _smallStyle() =>
      style.copyWith(fontSize: (style.fontSize ?? 14) * linkScale);

  /// How wide the short link is drawn under the picture.
  double _linkWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: link.label,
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
      LinkHandler.handleLinkTap(context, link.url);

  Widget _linkLine(BuildContext context, TextStyle style) => Padding(
    padding: EdgeInsets.symmetric(horizontal: textInset),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: GestureDetector(
            onTap: () => _open(context),
            child: Text(
              link.label,
              style: style.copyWith(
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor:
                    style.color ?? DefaultTextStyle.of(context).style.color,
              ),
            ),
          ),
        ),
        ...trailing,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wide = _picture(
      context,
      link.thumbnailUrl,
      tall: false,
      orElse: _alone(context),
    );
    if (!link.isShort) return wide;
    return _picture(
      context,
      link.tallThumbnailUrl,
      tall: true,
      orElse: _picture(context, link.tallFrameUrl, tall: true, orElse: wide),
    );
  }

  /// The link alone at the message's size, while the picture loads or
  /// when there is none.
  Widget _alone(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: textInset / 2),
    child: _linkLine(context, style),
  );

  /// The picture from [url] with its play mark and the link below, the
  /// link alone while it loads, and [orElse] when it can't be had.
  Widget _picture(
    BuildContext context,
    String url, {
    required bool tall,
    required Widget orElse,
  }) {
    final width = tall
        ? (_linkWidth(context) + 2 * textInset + 4).clamp(shortWidth, maxWidth)
        : maxWidth;
    return Image.network(
      url,
      // hqdefault is 4:3 with bars above and below a wide video, and a
      // Short's own picture is 9:16: covering cuts each to its box.
      fit: BoxFit.cover,
      // A Short's picture is 1080 wide: decoded no larger than it can show.
      cacheWidth: tall
          ? (maxWidth * MediaQuery.devicePixelRatioOf(context)).round()
          : null,
      errorBuilder: (_, _, _) => orElse,
      frameBuilder: (context, picture, frame, _) => frame == null
          ? _alone(context)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: link.otherText.isEmpty ? 0 : 6,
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
                            picture,
                            // A Short's title sits in its middle: its play
                            // mark is smaller, low down.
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
            ),
    );
  }
}
