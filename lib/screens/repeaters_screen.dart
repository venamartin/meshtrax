import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../models/map_focus.dart';
import '../services/storage_service.dart';
import '../services/ui_view_state_service.dart';
import '../widgets/contact_copy_tiles.dart';
import '../widgets/app_bar.dart';
import '../widgets/contact_tile.dart';
import '../widgets/list_filter_widget.dart';
import '../widgets/repeater_login_dialog.dart';
import '../helpers/path_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../utils/contact_search.dart';
import '../widgets/repeater_ping_dialog.dart';
import '../widgets/thing_sheet.dart';
import 'map_screen.dart';
import 'repeater_hub_screen.dart';
import 'telemetry_screen.dart';

class RepeatersScreen extends StatefulWidget {
  const RepeatersScreen({super.key});

  @override
  State<RepeatersScreen> createState() => _RepeatersScreenState();
}

class _RepeatersScreenState extends State<RepeatersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';
  ContactSortOption sortOption = ContactSortOption.lastSeen;
  ContactTypeFilter typeFilter = ContactTypeFilter.all;
  HeardWithin heardWithin = HeardWithin.anyTime;
  bool showUnreadOnly = false;

  @override
  void initState() {
    super.initState();
    final viewState = context.read<UiViewStateService>();
    sortOption = viewState.repeatersSortOption;
    typeFilter = viewState.repeatersTypeFilter;
    heardWithin = viewState.repeatersHeardWithin;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setSortOption(ContactSortOption value) {
    context.read<UiViewStateService>().setRepeatersSortOption(value);
    setState(() => sortOption = value);
  }

  void _setTypeFilter(ContactTypeFilter value) {
    context.read<UiViewStateService>().setRepeatersTypeFilter(value);
    setState(() => typeFilter = value);
  }

  void _setHeardWithin(HeardWithin value) {
    context.read<UiViewStateService>().setRepeatersHeardWithin(value);
    setState(() => heardWithin = value);
  }

  void _manageRepeater(BuildContext context, MeshCoreConnector connector, Contact contact) {
    showDialog(
      context: context,
      builder: (context) => RepeaterLoginDialog(
        repeater: contact,
        onLogin: (password, isAdmin, role) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RepeaterHubScreen(
                repeater: contact,
                password: password,
                isAdmin: isAdmin,
                role: role,
              ),
            ),
          );
        },
      ),
    );
  }

  /// The long-press menu: the repeater at its top, what can be done with
  /// it, and Delete last, after a divider in red. Telemetry shows when a
  /// password is saved, which happens only after a login that worked.
  Future<void> _showRepeaterOptions(
    BuildContext context,
    MeshCoreConnector connector,
    Contact contact,
  ) async {
    final l10n = context.l10n;
    final password = await StorageService().getRepeaterPassword(
      contact.publicKeyHex,
    );
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SheetHeader(
                  // As the map draws it.
                  color: Colors.green,
                  icon: Icons.router,
                  name: contact.name,
                  facts: [
                    PathHelper.hopHex(
                      PathHelper.pubKeyPrefix(contact.publicKey, stride: 2),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.radar),
                title: Text(l10n.contacts_ping),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showDialog<void>(
                    context: context,
                    builder: (_) => RepeaterPingDialog(
                      connector: connector,
                      repeater: contact,
                    ),
                  );
                },
              ),
              if (contact.hasLocation)
                ListTile(
                  leading: const Icon(Icons.map_outlined),
                  title: Text(l10n.contacts_showOnMap),
                  onTap: () => MapScreen.show(
                    context,
                    MapFocusNode(
                      contact.publicKeyHex,
                      LatLng(contact.latitude!, contact.longitude!),
                    ),
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.cell_tower),
                title: Text(l10n.contacts_manageRepeater),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _manageRepeater(context, connector, contact);
                },
              ),
              if (password != null)
                ListTile(
                  leading: const Icon(Icons.bar_chart_sharp),
                  title: Text(l10n.repeater_telemetry),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TelemetryScreen(
                          contact: contact,
                          loginPassword: password,
                        ),
                      ),
                    );
                  },
                ),
              ListTile(
                leading: Icon(
                  contact.isFavorite ? Icons.star : Icons.star_border,
                  color: Colors.amber[700],
                ),
                title: Text(
                  contact.isFavorite
                      ? l10n.listFilter_removeFromFavorites
                      : l10n.listFilter_addToFavorites,
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  // A repeater only heard has to be saved to become a favorite.
                  if (!contact.isActive &&
                      !await connector.importDiscoveredContact(contact)) {
                    if (context.mounted) {
                      showDismissibleSnackBar(
                        context,
                        content: Text(l10n.contacts_contactImportFailed),
                      );
                    }
                    return;
                  }
                  await connector.setContactFlags(
                    contact,
                    isFavorite: !contact.isFavorite,
                  );
                },
              ),
              ...contactCopyTiles(
                context,
                name: contact.name,
                keyHex: contact.publicKeyHex,
                type: contact.type,
                close: () => Navigator.pop(sheetContext),
              ),
              // The radio only keeps adverts of contacts it has saved.
              if (contact.isActive)
                ListTile(
                  leading: const Icon(Icons.connect_without_contact),
                  title: Text(l10n.contacts_ShareContactZeroHop),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final shared = await connector.shareContactZeroHop(
                      contact.publicKey,
                    );
                    if (!context.mounted) return;
                    showDismissibleSnackBar(
                      context,
                      content: Text(
                        shared
                            ? l10n.settings_advertisementSent
                            : l10n.contacts_shareByAdvertFailed,
                      ),
                    );
                  },
                ),
              if (!contact.isFavorite) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: Text(
                    l10n.contacts_deleteContact,
                    style: const TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _confirmDelete(context, connector, contact);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MeshCoreConnector>(
      builder: (context, connector, child) {
        final repeaters = connector.allContacts
            .where((c) => c.type == advTypeRepeater)
            .toList();

        final searchQueryLower = searchQuery.toLowerCase();
        final now = DateTime.now();

        final filtered = repeaters.where((c) {
          if (typeFilter == ContactTypeFilter.favorites && !c.isFavorite) {
            return false;
          }
          if (!heardWithin.keeps(connector.heardAt(c), now)) return false;
          if (searchQueryLower.isEmpty) return true;
          return c.name.toLowerCase().contains(searchQueryLower) ||
                 (connector.contactNote(c.publicKeyHex)?.namesContain(searchQueryLower) ?? false) ||
                 c.publicKeyHex.toLowerCase().contains(searchQueryLower);
        }).toList();
        
        int newestFirst(Contact a, Contact b) =>
            connector.heardAt(b).compareTo(connector.heardAt(a));
        if (sortOption == ContactSortOption.lastSeen) {
          filtered.sort(newestFirst);
        } else if (sortOption == ContactSortOption.hops) {
          // Fewest first; a repeater never heard advertising has no count
          // and goes last. Ties by most recently heard.
          filtered.sort((a, b) {
            final byHops = (a.inboundHopCount ?? 1 << 20).compareTo(
              b.inboundHopCount ?? 1 << 20,
            );
            return byHops != 0 ? byHops : newestFirst(a, b);
          });
        } else {
          filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        }

        return Scaffold(
          appBar: AppBar(
            title: AppBarTitle(
              context.l10n.repeaters_title,
              subtitle: false,
              indicators: false,
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: context.l10n.listFilter_searchHint,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => searchQuery = '');
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        onChanged: (val) => setState(() => searchQuery = val),
                      ),
                    ),
                    RepeaterContactsFilterMenu(
                      sortOption: sortOption,
                      typeFilter: typeFilter,
                      heardWithin: heardWithin,
                      onSortChanged: _setSortOption,
                      onTypeFilterChanged: _setTypeFilter,
                      onHeardWithinChanged: _setHeardWithin,
                    ),
                    PopupMenuButton(
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          child: Row(
                            children: [
                              const Icon(Icons.delete, color: Colors.red),
                              const SizedBox(width: 8),
                              Text(context.l10n.common_delete), // Or something like Delete Repeaters
                            ],
                          ),
                          onTap: () {
                            _deleteRepeaters(context, connector);
                          },
                        ),
                      ],
                      icon: const Icon(Icons.more_vert),
                    ),
                  ],
                ),
              ),
              // The filter and sort are kept between visits, so they stay in
              // view until cleared.
              if (typeFilter == ContactTypeFilter.favorites ||
                  sortOption != ContactSortOption.lastSeen ||
                  heardWithin != HeardWithin.anyTime)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      if (typeFilter == ContactTypeFilter.favorites)
                        InputChip(
                          avatar: const Icon(Icons.star, size: 18),
                          label: Text(context.l10n.listFilter_favorites),
                          deleteButtonTooltipMessage:
                              context.l10n.listFilter_all,
                          onDeleted: () =>
                              _setTypeFilter(ContactTypeFilter.all),
                        ),
                      if (sortOption != ContactSortOption.lastSeen)
                        InputChip(
                          avatar: Icon(
                            sortOption == ContactSortOption.hops
                                ? Icons.route
                                : Icons.sort_by_alpha,
                            size: 18,
                          ),
                          label: Text(
                            sortOption == ContactSortOption.hops
                                ? context.l10n.listFilter_hopsAway
                                : context.l10n.listFilter_az,
                          ),
                          deleteButtonTooltipMessage:
                              context.l10n.listFilter_lastHeard,
                          onDeleted: () =>
                              _setSortOption(ContactSortOption.lastSeen),
                        ),
                      if (heardWithin != HeardWithin.anyTime)
                        InputChip(
                          avatar: const Icon(Icons.history, size: 18),
                          label: Text(heardWithinLabel(context, heardWithin)),
                          deleteButtonTooltipMessage:
                              context.l10n.listFilter_heardAnyTime,
                          onDeleted: () =>
                              _setHeardWithin(HeardWithin.anyTime),
                        ),
                    ],
                  ),
                ),
              if (repeaters.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      filtered.length == repeaters.length
                          ? context.l10n.repeaters_count(repeaters.length)
                          : context.l10n.repeaters_countOf(
                              filtered.length,
                              repeaters.length,
                            ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          searchQuery.isEmpty &&
                                  typeFilter == ContactTypeFilter.all &&
                                  heardWithin == HeardWithin.anyTime
                              ? context.l10n.contacts_noContacts
                              : context.l10n.contacts_noMatchingContacts,
                        ),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final contact = filtered[index];
                          return ContactTile(
                            contact: contact,
                            lastSeen: connector.heardAt(contact),
                            unreadCount: connector.getUnreadCountForContact(contact),
                            isFavorite: contact.isFavorite,
                            isDiscovered: !contact.isActive,
                            realName:
                                connector.realNameFor(contact.publicKeyHex),
                            routeLabel: contact.inboundHopCount == null
                                ? null
                                : context.l10n.contacts_hopsAway(
                                    contact.inboundHopCount!,
                                  ),
                            onTap: () => _manageRepeater(context, connector, contact),
                            onLongPress: () => _showRepeaterOptions(context, connector, contact),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context,
    MeshCoreConnector connector,
    Contact contact,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.contacts_deleteContact),
        content: Text([
          context.l10n.contacts_removeConfirm(contact.name),
          if (connector.radioAutoAdds(contact.type))
            context.l10n.contacts_deleteComesBack,
        ].join('\n\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.common_cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              // During a download a saved repeater's row can look only heard.
              if ((contact.isActive || connector.isLoadingContacts) &&
                  !await connector.removeContact(contact)) {
                if (context.mounted) {
                  showDismissibleSnackBar(
                    context,
                    content: Text(
                      context.l10n.contacts_contactDeleteFailed(contact.name),
                    ),
                  );
                }
                return;
              }
              connector.removeDiscoveredContact(contact);
            },
            child: Text(
              context.l10n.common_delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// Asks how old (owner, 2026-12-16: "in multiples of 48 hrs") and
  /// deletes the repeaters last heard before that.
  Future<void> _deleteRepeaters(
    BuildContext context,
    MeshCoreConnector connector,
  ) async {
    final steps = await showDialog<int>(
      context: context,
      builder: (_) => const _DeleteRepeatersDialog(),
    );
    if (steps == null || !context.mounted) return;
    final maxAge = _DeleteRepeatersDialog.maxAge(steps);
    final count = connector.repeatersToRemove(maxAge: maxAge).length;
    unawaited(connector.removeRepeaters(maxAge: maxAge));
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.repeaters_deleted(count)),
    );
  }
}

/// The age for Delete in 48-hour steps, the default advert interval being
/// 47 hours: one step a missed advert. Pops the steps picked.
class _DeleteRepeatersDialog extends StatefulWidget {
  const _DeleteRepeatersDialog();

  /// Step 0 is any age.
  static Duration? maxAge(int steps) =>
      steps == 0 ? null : Duration(hours: 48 * steps);

  @override
  State<_DeleteRepeatersDialog> createState() => _DeleteRepeatersDialogState();
}

class _DeleteRepeatersDialogState extends State<_DeleteRepeatersDialog> {
  static const _maxSteps = 15;

  int _steps = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final repeaters = [
      for (final c in connector.allContacts)
        if (c.type == advTypeRepeater) c,
    ];
    final count = connector
        .repeatersToRemove(maxAge: _DeleteRepeatersDialog.maxAge(_steps))
        .length;
    final age = _steps == 0
        ? l10n.repeaters_anyAge
        : l10n.repeaters_age(48 * _steps, 2 * _steps);
    final colorScheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.repeaters_deleteTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.repeaters_olderThan)),
              Text(age),
            ],
          ),
          Slider(
            value: _steps.toDouble(),
            max: _maxSteps.toDouble(),
            divisions: _maxSteps,
            label: age,
            onChanged: (v) => setState(() => _steps = v.round()),
          ),
          Text(l10n.repeaters_countOf(count, repeaters.length)),
          if (repeaters.any((c) => c.isFavorite))
            Text(
              l10n.repeaters_favoritesKept,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: count == 0 ? null : () => Navigator.pop(context, _steps),
          child: Text(l10n.common_delete),
        ),
      ],
    );
  }
}
