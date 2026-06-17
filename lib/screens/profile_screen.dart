import 'profile_extras.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          TextButton(
            onPressed: () { state.logout(); },
            child: const Text('Sign out', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Avatar
        Center(child: Column(children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primary,
            child: Text(user.initials, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 12),
          Text(user.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(user.phone, style: const TextStyle(fontSize: 14, color: AppColors.text2)),
          const SizedBox(height: 20),
        ])),

        // Stats
        Row(children: [
          Expanded(child: MetricCard(value: '${state.historyBookings.where((b) => b.status == "completed").length}', label: 'Parkings', valueColor: AppColors.primary)),
          const SizedBox(width: 12),
          Expanded(child: MetricCard(value: '₹${state.completedRevenue}', label: 'Spent', valueColor: AppColors.success)),
          const SizedBox(width: 12),
          Expanded(child: MetricCard(value: '₹${state.walletBalance}', label: 'Wallet', valueColor: AppColors.warning)),
        ]),
        const SizedBox(height: 20),

        // Account info
        SectionHeader(
          text: 'Account',
          action: TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())),
            child: const Text('Edit', style: TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
        ),
        AppCard(child: Column(children: [
          InfoRow(label: 'Name', value: Text(user.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          InfoRow(label: 'Phone', value: Text(user.phone, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          InfoRow(label: 'Email', value: Text(user.email.isEmpty ? '—' : user.email, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)), isLast: true),
        ])),
        const SizedBox(height: 20),

        // Vehicles
        const SectionHeader(text: 'My Vehicles'),
        AppCard(child: Column(children: [
          ...user.vehicles.asMap().entries.map((e) => InfoRow(
            label: 'Vehicle ${e.key + 1}',
            value: LicensePlate(text: e.value),
            isLast: e.key == user.vehicles.length - 1,
          )),
          if (user.vehicles.isEmpty)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('No vehicles added', style: TextStyle(color: AppColors.text2, fontSize: 13)),
            ),
        ])),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddVehicleScreen())),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Add vehicle'),
        ),
        const SizedBox(height: 20),

        // Preferences
        const SectionHeader(text: 'Preferences'),
        AppCard(child: Column(children: [
          _ToggleRow(
            label: 'Push notifications',
            sub: 'Booking alerts & reminders',
            value: state.notifOn,
            onChanged: (v) => state.notifOn = v,
          ),
          const Divider(color: AppColors.border, height: 1),
          _ToggleRow(
            label: 'Auto-pay on exit',
            sub: 'Charge saved payment method',
            value: state.autoPayOn,
            onChanged: (v) => state.autoPayOn = v,
          ),
        ])),
        const SizedBox(height: 20),

        // Menu items
        const SectionHeader(text: 'More'),
        AppCard(
          child: Column(children: [
            _MenuItem(icon: Icons.receipt_long_outlined, label: 'Booking history', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionHistoryScreen()))),
            const Divider(color: AppColors.border, height: 1),
            _MenuItem(icon: Icons.account_balance_wallet_outlined, label: 'ParkEase Wallet', sub: '₹${state.walletBalance}', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionHistoryScreen()))),
            const Divider(color: AppColors.border, height: 1),
            _MenuItem(icon: Icons.help_outline, label: 'Help & Support', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen()))),
            const Divider(color: AppColors.border, height: 1),
            _MenuItem(icon: Icons.privacy_tip_outlined, label: 'Privacy policy', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()))),
          ]),
        ),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () => state.logout(),
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
          child: const Text('Sign out'),
        ),
        const SizedBox(height: 32),
      ]),
    );
  }
}

class _ToggleRow extends StatefulWidget {
  final String label;
  final String sub;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({required this.label, required this.sub, required this.value, required this.onChanged});
  @override
  State<_ToggleRow> createState() => _ToggleRowState();
}

class _ToggleRowState extends State<_ToggleRow> {
  late bool _val;
  @override
  void initState() { super.initState(); _val = widget.value; }

  @override
  void didUpdateWidget(_ToggleRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) setState(() => _val = widget.value);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          Text(widget.sub, style: const TextStyle(fontSize: 11, color: AppColors.text2)),
        ])),
        Switch(value: _val, onChanged: (v) { setState(() => _val = v); widget.onChanged(v); }, activeColor: AppColors.primary),
      ]),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sub;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(children: [
          Icon(icon, size: 18, color: AppColors.text2),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
          if (sub != null) Text(sub!, style: const TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 16, color: AppColors.text3),
        ]),
      ),
    );
  }
}
