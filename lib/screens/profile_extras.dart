import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

// ── Edit Profile Screen ──
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().user!;
    _nameCtrl = TextEditingController(text: user.name);
    _phoneCtrl = TextEditingController(text: user.phone);
    _emailCtrl = TextEditingController(text: user.email);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const SizedBox(height: 16),
        _label('Full name'),
        TextField(controller: _nameCtrl),
        const SizedBox(height: 12),
        _label('Phone number'),
        TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone),
        const SizedBox(height: 12),
        _label('Email'),
        TextField(
            controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            if (_nameCtrl.text.trim().isEmpty ||
                _phoneCtrl.text.trim().isEmpty) {
              showAppToast(context, 'Name and phone are required');
              return;
            }
            context.read<AppState>().updateProfile(
                  name: _nameCtrl.text.trim(),
                  phone: _phoneCtrl.text.trim(),
                  email: _emailCtrl.text.trim(),
                );
            showAppToast(context, 'Profile updated!');
            Navigator.pop(context);
          },
          child: const Text('Save changes'),
        ),
      ]),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.text2)),
      );
}

// ── Add Vehicle Screen ──
class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});
  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _plateCtrl = TextEditingController();
  String _vehicleType = 'Car';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Vehicle')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Vehicle type',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text2)),
          const SizedBox(height: 8),
          Wrap(
              spacing: 8,
              children: ['Car', 'Motorcycle', 'Auto', 'Van', 'Truck'].map((t) {
                final sel = _vehicleType == t;
                return GestureDetector(
                  onTap: () => setState(() => _vehicleType = t),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primaryLight : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: sel ? AppColors.primary : AppColors.border),
                    ),
                    child: Text(t,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel ? AppColors.primary : AppColors.text2)),
                  ),
                );
              }).toList()),
          const SizedBox(height: 16),
          const Text('License plate *',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text2)),
          const SizedBox(height: 5),
          TextField(
            controller: _plateCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              hintText: 'KL 05 CM 7890',
              hintStyle: TextStyle(fontFamily: 'monospace'),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (_plateCtrl.text.trim().isEmpty) {
                showAppToast(context, 'Enter license plate number');
                return;
              }
              final plate = _plateCtrl.text.trim().toUpperCase();
              context.read<AppState>().addVehicle(plate);
              showAppToast(context, '$plate added!');
              Navigator.pop(context);
            },
            child: const Text('Add vehicle'),
          ),
        ]),
      ),
    );
  }
}

// ── Transaction History Screen ──
class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final completed =
        state.historyBookings.where((b) => b.status == 'completed').toList();
    final totalSpent = completed.fold(0, (a, b) => a + b.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Summary
        Row(children: [
          Expanded(
              child: MetricCard(
                  value: '${completed.length}',
                  label: 'Total payments',
                  valueColor: AppColors.primary)),
          const SizedBox(width: 12),
          Expanded(
              child: MetricCard(
                  value: '₹$totalSpent',
                  label: 'Total spent',
                  valueColor: AppColors.success)),
          const SizedBox(width: 12),
          Expanded(
              child: MetricCard(
                  value: '₹${state.walletBalance}',
                  label: 'Wallet',
                  valueColor: AppColors.warning)),
        ]),
        const SizedBox(height: 20),

        // Wallet card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(children: [
            const Icon(Icons.account_balance_wallet_outlined,
                color: Colors.white, size: 28),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ParkEase Wallet',
                  style: TextStyle(fontSize: 13, color: Colors.white70)),
              Text('₹${state.walletBalance}',
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
            ]),
            const Spacer(),
            ElevatedButton(
              onPressed: () =>
                  showAppToast(context, 'Wallet top-up coming soon!'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700)),
              child: const Text('Top up'),
            ),
          ]),
        ),
        const SizedBox(height: 20),

        const SectionHeader(text: 'All transactions'),
        if (completed.isEmpty)
          const Center(
              child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No transactions yet',
                      style: TextStyle(color: AppColors.text2)))),
        ...completed.map((b) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                  child: Row(children: [
                Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.local_parking,
                        color: AppColors.success, size: 20)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(b.lotName,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      Text('Slot ${b.slot} · ${b.durationHours}h',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.text2)),
                    ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('−₹${b.amount}',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger)),
                  const Text('UPI / GPay',
                      style: TextStyle(fontSize: 10, color: AppColors.text3)),
                ]),
              ])),
            )),
      ]),
    );
  }
}

// ── Help & Support Screen ──
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Contact card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(children: [
            const Text('Need help?',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            const SizedBox(height: 4),
            const Text("We're available 24/7",
                style: TextStyle(fontSize: 13, color: Colors.white70)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => showAppToast(context, 'Calling 1800-420-7275…'),
              icon: const Icon(Icons.phone, size: 16),
              label: const Text('Call 1800-420-7275'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(0, 42),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
        const SizedBox(height: 20),

        const SectionHeader(text: 'Quick help'),
        ...[
          [
            '📍',
            'How to find parking',
            'Go to Find tab → search by location or filter by amenities.'
          ],
          [
            '💳',
            'Payment issues',
            'If payment failed, check UPI/bank. Refunds take 3–5 business days.'
          ],
          [
            '🚪',
            'Entry not working',
            'Show your QR code at the gate or contact lot staff.'
          ],
          ['❌', 'Cancel a booking', 'Go to Bookings → Upcoming → Cancel.'],
          [
            '⭐',
            'Rate a parking lot',
            'After exit, you\'ll see a rating prompt in Bookings → History.'
          ],
          ['💰', 'Wallet top-up', 'Go to Profile → Wallet → Top up.'],
        ].map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(item[0], style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(item[1],
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(item[2],
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.text2,
                                  height: 1.4)),
                        ])),
                  ])),
            )),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () =>
              showAppToast(context, 'Email sent to support@parkease.in'),
          icon: const Icon(Icons.email_outlined, size: 16),
          label: const Text('Email support@parkease.in'),
        ),
      ]),
    );
  }
}

// ── About Screen ──
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About ParkEase')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        Center(
            child: Column(children: [
          Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20)),
              child: const Center(
                  child: Text('P',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.w800)))),
          const SizedBox(height: 16),
          const Text('ParkEase',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Smart Parking for Everyone',
              style: TextStyle(fontSize: 14, color: AppColors.text2)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20)),
            child: const Text('Version 1.0.0',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary)),
          ),
        ])),
        const SizedBox(height: 32),
        AppCard(
            child: Column(children: [
          InfoRow(
              label: 'Developed by',
              value: const Text('ParkEase Technologies',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          InfoRow(
              label: 'Headquarters',
              value: const Text('Kollam, Kerala, India',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          InfoRow(
              label: 'Support',
              value: const Text('support@parkease.in',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          InfoRow(
              label: 'Website',
              value: const Text('www.parkease.in',
                  style: TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500)),
              isLast: true),
        ])),
        const SizedBox(height: 16),
        AppCard(
            child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Text(
            'ParkEase is a smart parking platform connecting drivers with available parking lots across Kerala. '
            'We make parking simple, safe, and cashless for everyone.\n\n'
            '© 2026 ParkEase Technologies. All rights reserved.',
            style: TextStyle(fontSize: 13, color: AppColors.text2, height: 1.6),
          ),
        )),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: OutlinedButton(
                  onPressed: () =>
                      showAppToast(context, 'Opening privacy policy…'),
                  child: const Text('Privacy Policy'))),
          const SizedBox(width: 12),
          Expanded(
              child: OutlinedButton(
                  onPressed: () => showAppToast(context, 'Opening terms…'),
                  child: const Text('Terms of Use'))),
        ]),
        const SizedBox(height: 32),
      ]),
    );
  }
}
