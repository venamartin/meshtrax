import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

class GifMessage extends StatefulWidget {
  final String url;
  final Color backgroundColor;
  final Color fallbackTextColor;
  final double maxSize;

  /// Load on a tap, not at once ([PreviewTrust]).
  final bool askFirst;

  const GifMessage({
    super.key,
    required this.url,
    required this.backgroundColor,
    required this.fallbackTextColor,
    this.maxSize = 200,
    this.askFirst = false,
  });

  @override
  State<GifMessage> createState() => _GifMessageState();
}

class _GifMessageState extends State<GifMessage> {
  /// GIFs the user tapped to load this run: one coming back into view, or
  /// sent again, shows at once (it is in the image cache by then).
  static final _tapped = <String>{};

  ImageStream? _imageStream;
  ImageStreamListener? _listener;
  ui.Image? _image;
  Object? _error;
  bool _isLoading = true;
  bool _isPaused = false;

  bool get _waiting => widget.askFirst && !_tapped.contains(widget.url);

  @override
  void initState() {
    super.initState();
    if (!_waiting) _resolveImage();
  }

  @override
  void didUpdateWidget(covariant GifMessage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _unsubscribe();
      _imageStream = null;
      _image = null;
      _error = null;
      _isLoading = true;
      _isPaused = false;
      if (!_waiting) _resolveImage();
    } else if (_imageStream == null && !_waiting) {
      _resolveImage();
    }
  }

  void _load() {
    _tapped.add(widget.url);
    _resolveImage();
  }

  @override
  void dispose() {
    _unsubscribe();
    super.dispose();
  }

  void _resolveImage() {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final provider = NetworkImage(widget.url);
    final stream = provider.resolve(ImageConfiguration.empty);
    _imageStream = stream;
    _listener = ImageStreamListener(
      (imageInfo, _) {
        if (_isPaused) {
          return;
        }
        setState(() {
          _image = imageInfo.image;
          _isLoading = false;
        });
      },
      onError: (error, _) {
        setState(() {
          _error = error;
          _isLoading = false;
        });
      },
    );
    stream.addListener(_listener!);
  }

  void _retryLoad() {
    _unsubscribe();
    _image = null;
    _isPaused = false;
    _resolveImage();
  }

  void _unsubscribe() {
    if (_imageStream != null && _listener != null) {
      _imageStream!.removeListener(_listener!);
    }
  }

  void _togglePause() {
    if (_error != null) {
      _retryLoad();
      return;
    }
    if (_image == null) {
      if (!_isLoading) {
        _retryLoad();
      }
      return;
    }
    setState(() {
      _isPaused = !_isPaused;
    });
    if (_listener == null || _imageStream == null) {
      return;
    }
    if (_isPaused) {
      _imageStream!.removeListener(_listener!);
    } else {
      _imageStream!.addListener(_listener!);
    }
  }

  /// Flat, the size of its words: what a tap loads.
  Widget _tapToLoad(BuildContext context) {
    final small = widget.maxSize < 120;
    return GestureDetector(
      onTap: _load,
      child: Container(
        color: widget.fallbackTextColor.withValues(alpha: 0.08),
        padding: small
            ? const EdgeInsets.symmetric(horizontal: 6, vertical: 4)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.gif_box_outlined,
              size: small ? 16 : 24,
              color: widget.fallbackTextColor,
            ),
            SizedBox(width: small ? 4 : 8),
            Flexible(
              child: Text(
                context.l10n.chat_tapToLoadGif,
                style: TextStyle(
                  fontSize: small ? 11 : 13,
                  color: widget.fallbackTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_waiting) return _tapToLoad(context);
    // Calculate display size based on image aspect ratio
    // Use 4:3 placeholder aspect ratio during loading to minimize layout shifts
    double displayWidth = widget.maxSize;
    double displayHeight = widget.maxSize * 0.75;

    if (_image != null) {
      final imageWidth = _image!.width.toDouble();
      final imageHeight = _image!.height.toDouble();
      final aspectRatio = imageWidth / imageHeight;

      // Fit within maxSize, calculating dimensions from aspect ratio
      if (aspectRatio >= 1) {
        // Wider than tall: constrain by width
        displayWidth = widget.maxSize;
        displayHeight = displayWidth / aspectRatio;
      } else {
        // Taller than wide: constrain by height
        displayHeight = widget.maxSize;
        displayWidth = displayHeight * aspectRatio;
      }
    }

    Widget content;

    if (_error != null) {
      content = Center(
        child: Text(
          "Can't load GIF\nTap to retry",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: widget.fallbackTextColor),
        ),
      );
    } else if (_isLoading && _image == null) {
      content = const Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    } else if (_image == null) {
      content = Center(
        child: Text(
          'Tap to load GIF',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: widget.fallbackTextColor),
        ),
      );
    } else {
      content = RawImage(
        image: _image,
        fit: BoxFit.contain,
        width: displayWidth,
        height: displayHeight,
      );
    }

    return GestureDetector(
      onTap: _togglePause,
      child: Container(
        color: widget.backgroundColor,
        width: displayWidth,
        height: displayHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            content,
            if (_isPaused && _image != null)
              Container(
                color: Colors.black.withValues(alpha: 0.2),
                child: const Center(
                  child: Icon(Icons.pause, color: Colors.white70, size: 28),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
