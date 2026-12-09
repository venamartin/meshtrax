import 'package:material_ui/material_ui.dart';

import '../helpers/link_handler.dart';
import '../helpers/youtube_link.dart';
import 'message_text.dart';

/// A YouTube link's thumbnail with a play mark, and the link below it in
/// smaller type: a tap on either opens the link as a tap on any link does.
/// Until the picture is here, and with no internet, the link shows alone at
/// the message's own size.
class YouTubeThumbnail extends StatelessWidget {
  const YouTubeThumbnail({
    super.key,
    required this.link,
    required this.style,
    this.onTap,
    this.trailing = const [],
  });

  final YouTubeLink link;

  /// The message text's style.
  final TextStyle style;

  /// The bubble's tap, for a click on the link on desktop.
  final VoidCallback? onTap;

  /// What ends the message's last line: its status and reaction marks.
  final List<Widget> trailing;

  static const maxWidth = 320.0;
  static const linkScale = 0.8;

  Widget _linkLine(TextStyle style) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Flexible(
        child: MessageText(onTap: onTap, text: link.url, style: style),
      ),
      ...trailing,
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Image.network(
      link.thumbnailUrl,
      // hqdefault is 4:3 with bars above and below a wide video: covering
      // 16:9 cuts them off.
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _linkLine(style),
      frameBuilder: (context, picture, frame, _) => frame == null
          ? _linkLine(style)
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
                    constraints: const BoxConstraints(maxWidth: maxWidth),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            picture,
                            Center(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  shape: BoxShape.circle,
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 36,
                                  ),
                                ),
                              ),
                            ),
                            Material(
                              type: MaterialType.transparency,
                              child: InkWell(
                                onTap: () => LinkHandler.handleLinkTap(
                                  context,
                                  link.url,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _linkLine(
                  style.copyWith(fontSize: (style.fontSize ?? 14) * linkScale),
                ),
              ],
            ),
    );
  }
}
