import 'package:material_ui/material_ui.dart';

import '../connector/meshcore_protocol.dart';
import '../helpers/path_helper.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';

/// The box a repeater is added to a way by: its code or name typed, and
/// one of the nodes that fit tapped (owner, 2026-11-30: typing belongs in
/// the sheet, not a popup). Several codes may be pasted at once. In the
/// path trace sheet and the custom path sheet.
class RepeaterBox extends StatefulWidget {
  /// The radio's code width, in bytes.
  final int width;

  /// The nodes that may be on the way, to find by code or name.
  final List<Contact> Function() nodes;

  /// A repeater added: its code at [width], and the node when it is known
  /// which one that is.
  final void Function(String code, Contact? contact) onAdd;

  const RepeaterBox({
    super.key,
    required this.width,
    required this.nodes,
    required this.onAdd,
  });

  @override
  State<RepeaterBox> createState() => _RepeaterBoxState();
}

enum _Wrong { none, codeLength, noName }

class _RepeaterBoxState extends State<RepeaterBox> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  var _wrong = _Wrong.none;

  static final _hex = RegExp(r'^[0-9A-Fa-f ,]+$');

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  int get _chars => widget.width * 2;

  String get _typed => _text.text.trim();

  /// The codes typed, or null when the text is not whole codes.
  List<String>? get _codes {
    if (!_hex.hasMatch(_typed)) return null;
    final codes = <String>[];
    for (final token in _typed.split(RegExp('[ ,]+'))) {
      if (token.isEmpty) continue;
      if (token.length % _chars != 0) return null;
      for (var i = 0; i < token.length; i += _chars) {
        codes.add(token.substring(i, i + _chars).toUpperCase());
      }
    }
    return codes.isEmpty ? null : codes;
  }

  String _codeOf(Contact c) => PathHelper.hopHex(
    PathHelper.pubKeyPrefix(c.publicKey, stride: widget.width),
  );

  List<Contact> _withCode(String code) => [
    for (final c in widget.nodes())
      if (_codeOf(c) == code) c,
  ];

  /// The nodes the text fits: a code that begins so first, then a name
  /// that begins so, then one that has it anywhere.
  List<Contact> _found() {
    final want = _typed.toLowerCase();
    if (want.isEmpty || (_codes?.length ?? 0) > 1) return const [];
    final byCode = <Contact>[], byStart = <Contact>[], byPart = <Contact>[];
    for (final c in widget.nodes()) {
      final name = c.name.toLowerCase();
      if (_codeOf(c).toLowerCase().startsWith(want)) {
        byCode.add(c);
      } else if (name.startsWith(want)) {
        byStart.add(c);
      } else if (name.contains(want)) {
        byPart.add(c);
      }
    }
    int byName(Contact a, Contact b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return [
      ...byCode..sort(byName),
      ...byStart..sort(byName),
      ...byPart..sort(byName),
    ];
  }

  void _clear() {
    _text.clear();
    _focus.requestFocus();
    setState(() => _wrong = _Wrong.none);
  }

  void _addTyped() {
    if (_typed.isEmpty) return;
    if (_codes case final codes?) {
      for (final code in codes) {
        // Named when only one node has it; else the map names it as it
        // names a code Pathfinder heard.
        final having = _withCode(code);
        widget.onAdd(code, having.length == 1 ? having.single : null);
      }
      _clear();
      return;
    }
    final found = _found();
    if (found.length == 1) return _addContact(found.single);
    if (found.isEmpty) {
      setState(
        () =>
            _wrong = _hex.hasMatch(_typed) ? _Wrong.codeLength : _Wrong.noName,
      );
    }
  }

  void _addContact(Contact c) {
    widget.onAdd(_codeOf(c), c);
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final codes = _codes;
    final found = _found();
    final unknown =
        codes != null && codes.length == 1 && _withCode(codes.single).isEmpty
        ? codes.single
        : null;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _text,
            focusNode: _focus,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              isDense: true,
              border: const OutlineInputBorder(),
              labelText: l10n.repeaterBox_label,
              hintText: widget.width == 1 ? 'A2' : 'A277',
              errorText: switch (_wrong) {
                _Wrong.codeLength => l10n.repeaterBox_codeLength(_chars),
                _Wrong.noName => l10n.repeaterBox_noSuchName,
                _Wrong.none => null,
              },
              suffixIcon: IconButton(
                icon: const Icon(Icons.add),
                tooltip: l10n.common_add,
                onPressed: codes != null || found.length == 1
                    ? _addTyped
                    : null,
              ),
            ),
            onChanged: (_) => setState(() => _wrong = _Wrong.none),
            onSubmitted: (_) => _addTyped(),
          ),
          for (final c in found.take(4))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              // As the map draws it.
              leading: Icon(switch (c.type) {
                advTypeRoom => Icons.meeting_room,
                advTypeSensor => Icons.sensors,
                _ => Icons.router,
              }),
              title: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${c.name} '),
                    TextSpan(text: _codeOf(c), style: quiet),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.add_circle_outline),
              onTap: () => _addContact(c),
            ),
          if (unknown != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 12),
              child: Text(l10n.repeaterBox_codeUnknown(unknown), style: quiet),
            ),
        ],
      ),
    );
  }
}
