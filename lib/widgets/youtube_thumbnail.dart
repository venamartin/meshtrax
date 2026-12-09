import 'package:material_ui/material_ui.dart';

import '../helpers/link_handler.dart';
import '../helpers/youtube_link.dart';

/// A YouTube link's thumbnail with a play mark, under the message text; a
/// tap opens the link as a tap on the link itself does. Nothing shows until
/// the picture is here, so with no internet the bubble stays as it was,
/// with the link in its text.
class YouTubeThumbnail extends StatelessWidget {
  const YouTubeThumbnail({super.key, required this.link});

  final YouTubeLink link;

  static const maxWidth = 320.0;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      link.thumbnailUrl,
      // hqdefault is 4:3 with bars above and below a wide video: covering
      // 16:9 cuts them off.
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
      frameBuilder: (context, picture, frame, _) => frame == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 6),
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
                            onTap: () =>
                                LinkHandler.handleLinkTap(context, link.url),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
