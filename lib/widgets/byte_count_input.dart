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

  /// When given, the limit on what may be typed in place of [maxBytes]:
  /// an edit that makes the text longer is taken while the new text fits,
  /// and a paste is cut to what does. A text already past it (the way of
  /// sending changed with it typed) has the [maxBytes] limit. For a text whose room is not a count of its typed bytes (a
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
                    fits!,
                    Utf8LengthLimitingTextInputFormatter(
                      maxBytes,
                      encoder: encoder,
                    ),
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

/// Limits the text to what [fits], the way [Utf8LengthLimitingTextInputFormatter]
/// limits it to a count of bytes, which is [standard] here.
class _FitLimitingFormatter extends TextInputFormatter {
  _FitLimitingFormatter(this.fits, this.standard);

  final bool Function(String text) fits;
  final TextInputFormatter standard;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (fits(newValue.text)) return newValue;
    // The word being composed is left alone and cut once it ends: a text
    // rewritten under an Android keyboard's composing region flashes,
    // doubles or throws the cursor (#115).
    if (newValue.composing.isValid) return newValue;
    // What stood before the word just composed, when one was: whether the
    // text was past the room already is asked of that, not of the word.
    final composed = oldValue.composing;
    final before = composed.isValid && composed.end <= oldValue.text.length
        ? oldValue.text.replaceRange(composed.start, composed.end, '')
        : oldValue.text;
    // The text was already too long for this way of sending (the way
    // changed with it typed): it goes as a standard message, so that is
    // its limit. Refusing every further letter froze the box.
    if (!fits(before)) return standard.formatEditUpdate(oldValue, newValue);
    // Made no longer and still too long, with no word just composed: the
    // user is cutting it down.
    if (!composed.isValid &&
        newValue.text.length <= oldValue.text.length) {
      // Within the standard limit all the same: a text replaced by one no
      // longer but of more bytes escaped both (fourth review).
      return standard.formatEditUpdate(oldValue, newValue);
    }
    // A paste too long, or a word composed past the room and now ended:
    // as much as fits, cut from the end.
    final runes = newValue.text.runes.toList();
    bool fitsFirst(int count) =>
        fits(String.fromCharCodes(runes.take(count)));
    var low = 0, high = runes.length;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (fitsFirst(mid)) {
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
