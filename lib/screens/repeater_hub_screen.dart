import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../connector/meshcore_connector.dart';
import '../services/app_settings_service.dart';
import '../services/storage_service.dart';
import '../widgets/repeater_login_dialog.dart';
import '../widgets/routing_dialog.dart';
import 'repeater_status_screen.dart';
import 'repeater_cli_screen.dart';
import 'repeater_regions_screen.dart';
import 'repeater_settings_screen.dart';
import 'room_users_screen.dart';
import '../services/server_login_service.dart';
import 'telemetry_screen.dart';
import 'neighbors_screen.dart';
import '../widgets/room_announcement_dialog.dart';

class RepeaterHubScreen extends StatefulWidget {
  final Contact repeater;
  final String password;
  final bool isAdmin;

  /// What the login's answer said it may do ([LoginRole]); null when it
  /// did not say.
  final int? role;

  /// The page opened before a login (Auto login): it logs in behind it with
  /// [password] and shows how that goes. A repeater keeps an admin login
  /// across restarts (firmware 1.9 and later) and a guest or read-only one
  /// until it restarts, so its tools work at once; the login shows it can
  /// be reached, puts this radio back on its list if it was dropped, and a
  /// flooded one teaches the radio a route.
  final bool checkLogin;

  const RepeaterHubScreen({
    super.key,
    required this.repeater,
    required this.password,
    required this.isAdmin,
    this.role,
    this.checkLogin = false,
  });

  /// Opens [repeater]'s page: at once, logging in behind it, when it logs
  /// in by itself and an earlier login gave its role; else after the login
  /// popup. [before] runs just before the page opens.
  static Future<void> open(
    BuildContext context,
    Contact repeater, {
    VoidCallback? before,
  }) async {
    final navigator = Navigator.of(context);
    final storage = StorageService();
    final key = repeater.publicKeyHex;
    final password = await storage.getRepeaterPassword(key);
    final auto = await storage.getRepeaterAutoLogin(key);
    final role = await storage.getRepeaterRole(key);
    void push(String password, bool isAdmin, int? role, {bool check = false}) {
      before?.call();
      navigator.push(
        MaterialPageRoute(
          builder: (_) => RepeaterHubScreen(
            repeater: repeater,
            password: password,
            isAdmin: isAdmin,
            role: role,
            checkLogin: check,
          ),
        ),
      );
    }

    if (password != null && auto && role != null) {
      push(password, role == LoginRole.admin, role, check: true);
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => RepeaterLoginDialog(repeater: repeater, onLogin: push),
    );
  }

  @override
  State<RepeaterHubScreen> createState() => _RepeaterHubScreenState();
}

class _RepeaterHubScreenState extends State<RepeaterHubScreen> {
  Contact get repeater => widget.repeater;
  late String password = widget.password;
  late bool isAdmin = widget.isAdmin;
  late int? role = widget.role;

  /// The login behind the page: its attempt while it runs; [_answered] null
  /// until it ends, then whether the repeater answered.
  int _attempt = 0;
  bool? _answered;

  /// Counts the logins: one overtaken by a later one is dropped.
  int _run = 0;

  @override
  void initState() {
    super.initState();
    if (widget.checkLogin) _check();
  }

  Future<void> _check() async {
    final connector = context.read<MeshCoreConnector>();
    final run = ++_run;
    _attempt = 1;
    _answered = null;
    final outcome = await ServerLoginService(connector).login(
      repeater,
      password,
      maxAttempts: RepeaterLoginDialog.maxAttempts,
      tag: 'RepeaterAutoLogin',
      onAttempt: (attempt) {
        if (mounted && run == _run) setState(() => _attempt = attempt);
      },
      cancelled: () => !mounted || run != _run,
    );
    if (!mounted || run != _run) return;
    if (outcome.success != true) {
      setState(() => _answered = false);
      return;
    }
    final given = await RepeaterLoginDialog.loggedIn(
      connector,
      repeater,
      outcome,
    );
    if (!mounted || run != _run) return;
    setState(() {
      _answered = true;
      role = given;
      isAdmin = given == LoginRole.admin;
    });
  }

  /// The login popup, to log in again or change Auto login.
  void _logIn() => showDialog<void>(
    context: context,
    builder: (_) => RepeaterLoginDialog(
      repeater: repeater,
      runAutoLogin: false,
      onLogin: (password, isAdmin, role) {
        if (!mounted) return;
        setState(() {
          _run++;
          _answered = true;
          this.password = password;
          this.isAdmin = isAdmin;
          this.role = role;
        });
      },
    ),
  );

  /// How the login behind the page goes, under the route.
  Widget _loginLine(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final answered = _answered;
    final (Widget icon, String text, Color color) = switch (answered) {
      null => (
        const SizedBox.square(
          dimension: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        l10n.repeater_loggingIn(_attempt, RepeaterLoginDialog.maxAttempts),
        scheme.onSurfaceVariant,
      ),
      true => (
        Icon(Icons.check_circle, size: 16, color: Colors.green[600]),
        l10n.repeater_loggedIn,
        scheme.onSurfaceVariant,
      ),
      false => (
        Icon(Icons.error_outline, size: 16, color: scheme.error),
        l10n.repeater_noAnswer,
        scheme.error,
      ),
    };
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        icon,
        const SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 14, color: color)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settingsService = context.watch<AppSettingsService>();
    final chemistry = settingsService.batteryChemistryForRepeater(
      repeater.publicKeyHex,
    );
    // As the radio holds it now: a login or Routing can change it.
    final live = context.select<MeshCoreConnector, Contact>(
      (c) => c.contacts.firstWhere(
        (x) => x.publicKeyHex == repeater.publicKeyHex,
        orElse: () => repeater,
      ),
    );
    final route = live.pathLabel;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAdmin)
              Text(
                repeater.type == advTypeRepeater
                    ? l10n.repeater_management
                    : l10n.room_management,
              ),
            if (!isAdmin)
              Text(
                repeater.type != advTypeRepeater
                    ? l10n.room_guest
                    : role == LoginRole.readOnly
                    ? l10n.repeater_readOnly
                    : l10n.repeater_guest,
              ),
            Text(
              repeater.name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          if (repeater.type == advTypeRepeater)
            IconButton(
              icon: const Icon(Icons.key),
              tooltip: l10n.login_login,
              onPressed: _logIn,
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Repeater info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: repeater.type == advTypeRepeater
                          ? Colors.orange
                          : Colors.purple,
                      child: Icon(
                        repeater.type == advTypeRepeater
                            ? Icons.cell_tower
                            : Icons.meeting_room,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      repeater.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      repeater.shortPubKeyHex,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      route,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    if (widget.checkLogin || _answered != null) ...[
                      const SizedBox(height: 6),
                      _loginLine(context),
                    ],
                    if (repeater.hasLocation) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${repeater.latitude?.toStringAsFixed(4)}, ${repeater.longitude?.toStringAsFixed(4)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () =>
                              RoutingDialog.show(context, contact: live),
                          icon: const Icon(RoutingIcon.icon),
                          label: Text(l10n.routing_title),
                        ),
                        if (_answered == false)
                          OutlinedButton.icon(
                            onPressed: () {
                              _check();
                              setState(() {});
                            },
                            icon: const Icon(Icons.refresh),
                            label: Text(l10n.common_retry),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (isAdmin)
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.battery_full),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.appSettings_batteryChemistry,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: chemistry,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: UnderlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (value) {
                          if (value == null) return;
                          settingsService.setBatteryChemistryForRepeater(
                            repeater.publicKeyHex,
                            value,
                          );
                        },
                        items: [
                          DropdownMenuItem(
                            value: 'nmc',
                            child: Text(l10n.appSettings_batteryNmc),
                          ),
                          DropdownMenuItem(
                            value: 'lifepo4',
                            child: Text(l10n.appSettings_batteryLifepo4),
                          ),
                          DropdownMenuItem(
                            value: 'lipo',
                            child: Text(l10n.appSettings_batteryLipo),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Text(
              isAdmin
                  ? l10n.repeater_managementTools
                  : l10n.repeater_guestTools,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Status button
            _buildManagementCard(
              context,
              icon: Icons.analytics,
              title: l10n.repeater_status,
              subtitle: l10n.repeater_statusSubtitle,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RepeaterStatusScreen(
                      repeater: repeater,
                      password: password,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            // Telemetry button
            _buildManagementCard(
              context,
              icon: Icons.bar_chart_sharp,
              title: l10n.repeater_telemetry,
              subtitle: l10n.repeater_telemetrySubtitle,
              color: Colors.teal,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TelemetryScreen(contact: repeater),
                  ),
                );
              },
            ),
            if (isAdmin) const SizedBox(height: 12),
            // CLI button
            if (isAdmin)
              _buildManagementCard(
                context,
                icon: Icons.terminal,
                title: l10n.repeater_cli,
                subtitle: l10n.repeater_cliSubtitle,
                color: Colors.green,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RepeaterCliScreen(
                        repeater: repeater,
                        password: password,
                      ),
                    ),
                  );
                },
              ),
            // Rooms don't answer the neighbors request, and their member
            // management goes through the access list instead.
            if (repeater.type != advTypeRoom) ...[
              const SizedBox(height: 12),
              _buildManagementCard(
                context,
                icon: Icons.group,
                title: l10n.repeater_neighbors,
                subtitle: l10n.repeater_neighborsSubtitle,
                color: Colors.orange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NeighborsScreen(
                          repeater: repeater, password: password),
                    ),
                  );
                },
              ),
            ],
            if (isAdmin && repeater.type == advTypeRoom) ...[
              const SizedBox(height: 12),
              _buildManagementCard(
                context,
                icon: Icons.campaign,
                title: l10n.room_postAnnouncement,
                subtitle: l10n.room_postAnnouncementSubtitle,
                color: Colors.purple,
                onTap: () => showDialog(
                  context: context,
                  builder: (context) =>
                      RoomAnnouncementDialog(room: repeater),
                ),
              ),
              const SizedBox(height: 12),
              _buildManagementCard(
                context,
                icon: Icons.manage_accounts,
                title: l10n.room_users,
                subtitle: l10n.room_usersSubtitle,
                color: Colors.indigo,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RoomUsersScreen(
                        room: repeater,
                        password: password,
                      ),
                    ),
                  );
                },
              ),
            ],
            if (isAdmin && repeater.type == advTypeRepeater) ...[
              const SizedBox(height: 12),
              _buildManagementCard(
                context,
                icon: Icons.hexagon_outlined,
                title: l10n.regions_title,
                subtitle: l10n.repeaterRegions_subtitle,
                color: Colors.cyan,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          RepeaterRegionsScreen(repeater: repeater),
                    ),
                  );
                },
              ),
            ],
            if (isAdmin) const SizedBox(height: 12),
            // Settings button
            if (isAdmin)
              _buildManagementCard(
                context,
                icon: Icons.settings,
                title: l10n.repeater_settings,
                subtitle: l10n.repeater_settingsSubtitle,
                color: Colors.deepOrange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RepeaterSettingsScreen(
                        repeater: repeater,
                        password: password,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}
