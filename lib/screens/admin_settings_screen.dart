import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});
  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  // Platform settings
  int _platformFee = 10;
  final _appNameCtrl = TextEditingController(text: 'ParkEase');
  final _supportPhoneCtrl = TextEditingController(text: '1800-420-7275');

  // System toggles
  bool _maintenanceMode = false;
  bool _newRegistrations = true;
  bool _autoApprove = false;
  bool _notifications = true;

  // Gate settings per lot (lotId -> settings)
  final Map<String, Map<String, bool>> _gateSettings = {};
  final Set<String> _expandedGates = {};

  // Quick notify
  final _notifTitleCtrl = TextEditingController();
  final _notifMsgCtrl = TextEditingController();
  String _notifTarget = 'All drivers';
  String _notifType = 'info';

  @override
  void dispose() {
    _appNameCtrl.dispose(); _supportPhoneCtrl.dispose();
    _notifTitleCtrl.dispose(); _notifMsgCtrl.dispose();
    super.dispose();
  }

  void _initGateSettings(AppState state) {
    for (final lot in state.lots) {
      if (!_gateSettings.containsKey(lot.id)) {
        _gateSettings[lot.id] = {
          'autoOpen': true,
          'qrEntry': lot.entryMethod == 'QR code scan',
          'boomBarrier': lot.entryMethod == 'Boom barrier',
          'overnight': true,
        };
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    _initGateSettings(state);

    return Scaffold(
      appBar: AppBar(title: const Text('System Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [

        // ── Platform info ──
        const SectionHeader(text: 'Platform'),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('App name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
          const SizedBox(height: 5),
          TextField(controller: _appNameCtrl),
          const SizedBox(height: 12),
          const Text('Support phone', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
          const SizedBox(height: 5),
          TextField(controller: _supportPhoneCtrl, keyboardType: TextInputType.phone),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () => showAppToast(context, 'Settings saved!'),
            child: const Text('Save platform info'),
          ),
        ])),
        const SizedBox(height: 16),

        // ── Platform fee ──
        const SectionHeader(text: 'Platform fee (your income)'),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Deducted from lot owner earnings on every booking automatically.',
            style: TextStyle(fontSize: 12, color: AppColors.text2)),
          const SizedBox(height: 14),
          Row(children: [
            Container(
              width: 80,
              child: TextField(
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: '$_platformFee',
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onChanged: (v) => setState(() => _platformFee = int.tryParse(v) ?? _platformFee),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.primary),
              ),
            ),
            const Text('%', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.text2)),
            const SizedBox(width: 12),
            Expanded(child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Per booking example', style: TextStyle(fontSize: 11, color: AppColors.text3)),
                const SizedBox(height: 4),
                RichText(text: TextSpan(style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text1),
                  children: [
                    const TextSpan(text: '₹100 → You earn '),
                    TextSpan(text: '₹$_platformFee', style: const TextStyle(color: AppColors.primary)),
                    const TextSpan(text: ', Lot owner gets '),
                    TextSpan(text: '₹${100 - _platformFee}', style: const TextStyle(color: AppColors.success)),
                  ],
                )),
              ]),
            )),
          ]),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(8)),
            child: const Text('✓ This deduction happens automatically on every booking.',
              style: TextStyle(fontSize: 12, color: AppColors.success)),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              if (_platformFee < 0 || _platformFee > 50) {
                showAppToast(context, 'Fee must be between 0 and 50%'); return;
              }
              showDialog(context: context, builder: (_) => AlertDialog(
                title: const Text('Update platform fee?'),
                content: Text('Change to $_platformFee%? Applies to all future bookings.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  TextButton(onPressed: () { Navigator.pop(context); showAppToast(context, 'Platform fee updated to $_platformFee%!'); },
                    child: const Text('Update')),
                ],
              ));
            },
            child: const Text('Save platform fee'),
          ),
        ])),
        const SizedBox(height: 16),

        // ── Gate settings ──
        const SectionHeader(text: 'Gate settings'),
        AppCard(child: Column(children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text('Tap a lot to configure its gate and entry settings.',
              style: TextStyle(fontSize: 12, color: AppColors.text2)),
          ),
          ...state.lots.map((lot) {
            final g = _gateSettings[lot.id]!;
            final isExpanded = _expandedGates.contains(lot.id);
            final activeCount = g.values.where((v) => v).length;
            return Column(children: [
              const Divider(color: AppColors.border, height: 1),
              InkWell(
                onTap: () => setState(() => isExpanded ? _expandedGates.remove(lot.id) : _expandedGates.add(lot.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(children: [
                    const Icon(Icons.sensor_door_outlined, size: 16, color: AppColors.text2),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(lot.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      Text('$activeCount of 4 settings active', style: const TextStyle(fontSize: 11, color: AppColors.text2)),
                    ])),
                    lot.active ? AppBadge.success('Active') : AppBadge.warning('Inactive'),
                    const SizedBox(width: 8),
                    Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 18, color: AppColors.text3),
                  ]),
                ),
              ),
              if (isExpanded) ...[
                _gateTile(lot.id, 'autoOpen', '🔓 Auto-open on booking'),
                _gateTile(lot.id, 'qrEntry', '📱 QR code entry'),
                _gateTile(lot.id, 'boomBarrier', '🚧 Boom barrier'),
                _gateTile(lot.id, 'overnight', '🌙 Overnight parking'),
                const SizedBox(height: 8),
              ],
            ]);
          }),
        ])),
        const SizedBox(height: 16),

        // ── Access controls ──
        const SectionHeader(text: 'Access controls'),
        AppCard(child: Column(children: [
          _systemToggle('Maintenance mode', 'Disable app for all users', _maintenanceMode,
            (v) => _confirmToggle('Enable maintenance mode?', 'All drivers will see a maintenance screen.',
              () => setState(() => _maintenanceMode = v))),
          const Divider(color: AppColors.border, height: 1),
          _systemToggle('New registrations', 'Allow new driver sign-ups', _newRegistrations,
            (v) => _confirmToggle('Disable new registrations?', 'New drivers cannot create accounts.',
              () => setState(() => _newRegistrations = v))),
          const Divider(color: AppColors.border, height: 1),
          _systemToggle('Auto-approve lot owners', 'Skip manual approval for new owners', _autoApprove,
            (v) => _confirmToggle('Enable auto-approval?', 'New lot owners will be approved without review.',
              () => setState(() => _autoApprove = v))),
        ])),
        const SizedBox(height: 16),

        // ── Quick notification ──
        const SectionHeader(text: 'Notifications broadcast'),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Send a notification to users right now', style: TextStyle(fontSize: 12, color: AppColors.text2)),
          const SizedBox(height: 12),
          const Text('Message title', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
          const SizedBox(height: 5),
          TextField(controller: _notifTitleCtrl, decoration: const InputDecoration(hintText: 'e.g. Lot A closed Sunday')),
          const SizedBox(height: 10),
          const Text('Message', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
          const SizedBox(height: 5),
          TextField(controller: _notifMsgCtrl, maxLines: 2, decoration: const InputDecoration(hintText: 'Enter message…')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Send to', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
              const SizedBox(height: 5),
              DropdownButtonFormField<String>(
                value: _notifTarget, decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                items: ['All drivers', 'Active booking holders', 'Lot owners', 'Everyone'].map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (v) => setState(() => _notifTarget = v!),
              ),
            ])),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
              const SizedBox(height: 5),
              DropdownButtonFormField<String>(
                value: _notifType, decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                items: [
                  DropdownMenuItem(value: 'info', child: const Text('ℹ️ Info', style: TextStyle(fontSize: 12))),
                  DropdownMenuItem(value: 'warn', child: const Text('⚠️ Warning', style: TextStyle(fontSize: 12))),
                  DropdownMenuItem(value: 'promo', child: const Text('🎁 Promo', style: TextStyle(fontSize: 12))),
                  DropdownMenuItem(value: 'urgent', child: const Text('🚨 Urgent', style: TextStyle(fontSize: 12))),
                ],
                onChanged: (v) => setState(() => _notifType = v!),
              ),
            ])),
          ]),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () {
              if (_notifTitleCtrl.text.trim().isEmpty || _notifMsgCtrl.text.trim().isEmpty) {
                showAppToast(context, 'Enter title and message'); return;
              }
              showAppToast(context, 'Notification sent to $_notifTarget!');
              _notifTitleCtrl.clear(); _notifMsgCtrl.clear();
            },
            icon: const Icon(Icons.send, size: 16),
            label: const Text('Send notification'),
          ),
        ])),
        const SizedBox(height: 16),

        // ── Danger zone ──
        const SectionHeader(text: 'Danger zone'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.danger, width: 1.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Destructive actions', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.danger)),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: OutlinedButton(
              onPressed: () => _confirmDanger('Clear all booking history? This cannot be undone.',
                () { state.clearBookingHistory(); showAppToast(context, 'History cleared'); }),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger),
                backgroundColor: AppColors.dangerLight, minimumSize: const Size(0, 42)),
              child: const Text('Clear booking history'),
            )),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: OutlinedButton(
              onPressed: () => _confirmDanger('Reset all slot maps? All slot statuses will be cleared.',
                () => showAppToast(context, 'Slot maps reset')),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger),
                backgroundColor: AppColors.dangerLight, minimumSize: const Size(0, 42)),
              child: const Text('Reset all slot maps'),
            )),
          ]),
        ),
        const SizedBox(height: 16),

        // ── Account ──
        const SectionHeader(text: 'Account'),
        AppCard(child: Column(children: [
          InfoRow(label: 'Logged in as', value: Text(state.user?.name ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          InfoRow(label: 'Role', value: AppBadge.primary('Super Admin'), isLast: true),
        ])),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => _confirmDanger('Log out of admin panel?', () => state.logout()),
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
          child: const Text('Log out'),
        ),
        const SizedBox(height: 32),
      ]),
    );
  }

  Widget _gateTile(String lotId, String key, String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Row(children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
        Switch(
          value: _gateSettings[lotId]![key]!,
          onChanged: (v) => setState(() => _gateSettings[lotId]![key] = v),
          activeColor: AppColors.primary,
        ),
      ]),
    );
  }

  Widget _systemToggle(String label, String sub, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.text2)),
        ])),
        Switch(value: value, onChanged: onChanged, activeColor: AppColors.primary),
      ]),
    );
  }

  void _confirmToggle(String title, String msg, VoidCallback onConfirm) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(msg),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () { Navigator.pop(context); onConfirm(); }, child: const Text('Confirm')),
      ],
    ));
  }

  void _confirmDanger(String msg, VoidCallback onConfirm) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Are you sure?'),
      content: Text(msg),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: () { Navigator.pop(context); onConfirm(); },
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: const Text('Confirm'),
        ),
      ],
    ));
  }
}
