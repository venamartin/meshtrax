import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../helpers/utf8_length_limiter.dart';

/// A [TextField] that displays a live UTF-8 byte counter.
///
/// The counter appears below the field once the user starts typing and changes
/// colour as the limit is approached (orange at 70 %, error-red at 90 %).
///
/// All standard [TextField] behaviour (focus nodes, input actions, decoration
/// overrides, etc.) is forwarded so the widget can be dropped into any screen.
class ByteCountedTextField extends StatelessWidget {
  /// Maximum number of UTF-8 bytes allowed.
  final int maxBytes;

  /// Controller for the text field.
  final TextEditingController controller;

  /// Optional focus node forwarded to the inner [TextField].
  final FocusNode? focusNode;

  /// Hint text shown when the field is empty.
  final String? hintText;

  /// Keyboard action button (defaults to [TextInputAction.send]).
  final TextInputAction textInputAction;

  /// Called when the user submits via the keyboard action button.
  final ValueChanged<String>? onSubmitted;

  /// Additional [TextInputFormatter]s applied *before* the byte limiter.
  final List<TextInputFormatter> extraFormatters;

  /// Text capitalisation forwarded to the inner [TextField].
  final TextCapitalization textCapitalization;

  /// Optional full [InputDecoration] override.  When provided, [hintText] is
  /// ignored – set it inside the decoration instead.
  final InputDecoration? decoration;

  /// Ratio (0–1) at which the counter turns the warning colour (default 0.7).
  final double warningThreshold;

  /// Ratio (0–1) at which the counter turns the error colour (default 0.9).
  final double errorThreshold;

  /// Whether to hide the counter when the field is empty (default `true`).
  final bool hideCounterWhenEmpty;

  /// Optional encoder function to transform text before byte counting/limiting.
  /// If provided, byte limits and counters will use the encoded text length.
  final String Function(String)? encoder;

  /// Draws the line under the field in place of the counter: given the
  /// text as typed and the counter this field would show.
  final Widget Function(BuildContext context, String text, Widget counter)?
      counterBuilder;

  /// When given, a second limit beside [maxBytes]: a text may be typed
  /// while it passes either (owner, 2026-11-29: "Either limit, one
  /// rule"). A text that fits a MeshTrax DM goes as one; one that does
  /// not, and is within [maxBytes], goes as a standard message. For a text whose room is not a count of its typed bytes (a
  /// MeshTrax DM's is of its packed bytes; field, 2026-11-28: "said 39
  /// left but would not let me type anymore").
  final bool Function(String text)? fits;

  const ByteCountedTextField({
    super.key,
    required this.maxBytes,
    required this.controller,
    this.focusNode,
    this.hintText,
    this.textInputAction = TextInputAction.send,
    this.onSubmitted,
    this.extraFormatters = const [],
    this.textCapitalization = TextCapitalization.sentences,
    this.decoration,
    this.warningThreshold = 0.7,
    this.errorThreshold = 0.9,
    this.hideCounterWhenEmpty = true,
    this.encoder,
    this.counterBuilder,
    this.fits,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final effectiveText = encoder != null
            ? encoder!(value.text)
            : value.text;
        final usedBytes = utf8.encode(effectiveText).length;
        final ratio = maxBytes > 0 ? usedBytes / maxBytes : 0.0;
        final showCounter = !(hideCounterWhenEmpty && value.text.isEmpty);

        final counterColor = ratio > errorThreshold
            ? Theme.of(context).colorScheme.error
            : ratio > warningThreshold
            ? Colors.orange
            : Theme.of(context).colorScheme.onSurfaceVariant;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              maxLines: null,
              controller: controller,
              focusNode: focusNode,
              inputFormatters: [
                ...extraFormatters,
                if (fits != null)
                  _FitLimitingFormatter(
                    (text) =>
                        fits!(text) ||
                        utf8.encode(encoder?.call(text) ?? text).length <=
                            maxBytes,
                  )
                else
                  Utf8LengthLimitingTextInputFormatter(
                    maxBytes,
                    encoder: encoder,
                  ),
              ],
              textCapitalization: textCapitalization,
              decoration:
                  decoration ??
                  InputDecoration(
                    hintText: hintText,
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
              textInputAction: textInputAction,
              onSubmitted: onSubmitted,
            ),
            if (showCounter)
              Padding(
                padding: const EdgeInsets.only(top: 4, right: 4),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: () {
                    final counter = Text(
                      '$usedBytes / $maxBytes',
                      style: TextStyle(fontSize: 11, color: counterColor),
                    );
                    return counterBuilder?.call(context, value.text, counter) ??
                        counter;
                  }(),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Limits the text to what [accepted] takes, by the one rule of
/// [Utf8LengthLimitingTextInputFormatter]: a text that is taken stands, the
/// word being composed is left alone, and anything else is cut from the end
/// to the longest start that is taken.
class _FitLimitingFormatter extends TextInputFormatter {
  _FitLimitingFormatter(this.accepted);

  final bool Function(String text) accepted;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (accepted(newValue.text)) return newValue;
    // A text rewritten under an Android keyboard's composing region
    // flashes, doubles or throws the cursor (#115): cut once it ends.
    if (newValue.composing.isValid) return newValue;
    final runes = newValue.text.runes.toList();
    var low = 0, high = runes.length;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (accepted(String.fromCharCodes(runes.take(mid)))) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    final cut = String.fromCharCodes(runes.take(low));
    return TextEditingValue(
      text: cut,
      selection: TextSelection.collapsed(
        offset: newValue.selection.extentOffset.clamp(0, cut.length),
      ),
    );
  }
}
