import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

// ── Lot Owner Pricing Screen ──
class LoPricingScreen extends StatefulWidget {
  final ParkingLot lot;
  const LoPricingScreen({super.key, required this.lot});
  @override
  State<LoPricingScreen> createState() => _LoPricingScreenState();
}

class _LoPricingScreenState extends State<LoPricingScreen> {
  bool _weekendEnabled = false;
  bool _peakEnabled = false;
  bool _nightEnabled = false;
  late int _weekendRate;
  late int _peakRate;
  late int _nightRate;
  String _peakStart = '08:00';
  String _peakEnd = '20:00';

  @override
  void initState() {
    super.initState();
    _weekendRate = (widget.lot.rate * 1.2).round();
    _peakRate = (widget.lot.rate * 1.5).round();
    _nightRate = (widget.lot.rate * 0.8).round();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pricing Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Warning
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(10)),
          child: const Row(children: [
            Icon(Icons.info_outline, size: 16, color: AppColors.warning),
            SizedBox(width: 8),
            Expanded(child: Text('Custom pricing overrides the standard hourly rate for specific times. Admin approval may be needed.',
              style: TextStyle(fontSize: 12, color: AppColors.warning))),
          ]),
        ),
        const SizedBox(height: 16),

        // Standard rate
        const SectionHeader(text: 'Standard rate'),
        AppCard(child: Column(children: [
          InfoRow(label: 'Hourly rate', value: Text('₹${widget.lot.rate}/hr', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary))),
          InfoRow(label: 'Daily max', value: Text('₹${widget.lot.dayRate}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)), isLast: true),
        ])),
        const SizedBox(height: 16),

        // Weekend pricing
        const SectionHeader(text: 'Weekend pricing'),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Enable weekend rate', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              const Text('Sat & Sun special pricing', style: TextStyle(fontSize: 11, color: AppColors.text2)),
            ])),
            Switch(value: _weekendEnabled, onChanged: (v) => setState(() => _weekendEnabled = v), activeColor: AppColors.primary),
          ]),
          const SizedBox(height: 8),
          _rateField('Weekend hourly rate (₹)', _weekendRate, _weekendEnabled, (v) => setState(() => _weekendRate = v)),
        ])),
        const SizedBox(height: 16),

        // Peak hour pricing
        const SectionHeader(text: 'Peak hour pricing'),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Enable peak pricing', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              const Text('Higher rate during busy hours', style: TextStyle(fontSize: 11, color: AppColors.text2)),
            ])),
            Switch(value: _peakEnabled, onChanged: (v) => setState(() => _peakEnabled = v), activeColor: AppColors.primary),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('From', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
              const SizedBox(height: 4),
              TextField(
                decoration: InputDecoration(hintText: _peakStart),
                enabled: _peakEnabled,
                onChanged: (v) => _peakStart = v,
              ),
            ])),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('To', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
              const SizedBox(height: 4),
              TextField(
                decoration: InputDecoration(hintText: _peakEnd),
                enabled: _peakEnabled,
                onChanged: (v) => _peakEnd = v,
              ),
            ])),
          ]),
          const SizedBox(height: 8),
          _rateField('Peak hourly rate (₹)', _peakRate, _peakEnabled, (v) => setState(() => _peakRate = v)),
        ])),
        const SizedBox(height: 16),

        // Night pricing
        const SectionHeader(text: 'Night pricing'),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Enable night rate', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              const Text('Discounted after 10 PM', style: TextStyle(fontSize: 11, color: AppColors.text2)),
            ])),
            Switch(value: _nightEnabled, onChanged: (v) => setState(() => _nightEnabled = v), activeColor: AppColors.primary),
          ]),
          const SizedBox(height: 8),
          _rateField('Night hourly rate (₹)', _nightRate, _nightEnabled, (v) => setState(() => _nightRate = v)),
        ])),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: () => showAppToast(context, 'Pricing saved!'), child: const Text('Save pricing')),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _rateField(String label, int value, bool enabled, ValueChanged<int> onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
      const SizedBox(height: 4),
      Opacity(opacity: enabled ? 1.0 : 0.4, child: TextField(
        enabled: enabled,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: '$value'),
        onChanged: (v) { final n = int.tryParse(v); if (n != null) onChanged(n); },
      )),
    ]);
  }
}

// ── Lot Owner Customers Screen ──
class LoCustomersScreen extends StatelessWidget {
  final ParkingLot lot;
  const LoCustomersScreen({super.key, required this.lot});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final books = state.bookings.where((b) => b.lotId == lot.id).toList();

    // Build unique vehicle → visit data
    final Map<String, Map<String, dynamic>> vMap = {};
    for (final b in books) {
      vMap.putIfAbsent(b.vehicle, () => {'veh': b.vehicle, 'visits': 0, 'spent': 0});
      vMap[b.vehicle]!['visits'] = (vMap[b.vehicle]!['visits'] as int) + 1;
      vMap[b.vehicle]!['spent'] = (vMap[b.vehicle]!['spent'] as int) + b.amount;
    }

    // Add simulated regulars
    final extras = [
      {'veh': 'KL 07 AX 3344', 'visits': 18, 'spent': 2160},
      {'veh': 'KL 04 CD 5566', 'visits': 12, 'spent': 1440},
      {'veh': 'KL 11 ZZ 9900', 'visits': 7, 'spent': 840},
      {'veh': 'KL 02 BB 1122', 'visits': 5, 'spent': 600},
    ];
    for (final e in extras) {
      vMap.putIfAbsent(e['veh'] as String, () => e);
    }

    final customers = vMap.values.toList()..sort((a, b) => (b['visits'] as int).compareTo(a['visits'] as int));
    final totalSpent = customers.fold(0, (a, c) => a + (c['spent'] as int));
    final regulars = customers.where((c) => (c['visits'] as int) > 3).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Summary
        Row(children: [
          Expanded(child: MetricCard(value: '${customers.length}', label: 'Unique vehicles', valueColor: AppColors.text1)),
          const SizedBox(width: 12),
          Expanded(child: MetricCard(value: '$regulars', label: 'Regulars', valueColor: AppColors.primary)),
          const SizedBox(width: 12),
          Expanded(child: MetricCard(value: '₹$totalSpent', label: 'Total earned', valueColor: AppColors.success)),
        ]),
        const SizedBox(height: 16),
        const SectionHeader(text: 'Top customers'),
        ...customers.take(10).toList().asMap().entries.map((e) {
          final i = e.key;
          final c = e.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: i < 3 ? AppColors.primaryLight : AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: Center(child: Text('#${i + 1}', style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w800,
                  color: i < 3 ? AppColors.primary : AppColors.text2,
                ))),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                LicensePlate(text: c['veh'] as String),
                const SizedBox(height: 4),
                Text('${c['visits']} visits', style: const TextStyle(fontSize: 11, color: AppColors.text2)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('₹${c['spent']}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.success)),
              ]),
            ])),
          );
        }),
      ]),
    );
  }
}

// ── Lot Owner Announcements Screen ──
class LoAnnouncementsScreen extends StatefulWidget {
  const LoAnnouncementsScreen({super.key});
  @override
  State<LoAnnouncementsScreen> createState() => _LoAnnouncementsScreenState();
}

class _LoAnnouncementsScreenState extends State<LoAnnouncementsScreen> {
  final _titleCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _type = 'info';
  final List<Map<String, String>> _announces = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Post announcement', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Visible to drivers on your lot\'s detail page', style: TextStyle(fontSize: 12, color: AppColors.text2)),
          const SizedBox(height: 14),
          const Text('Title', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
          const SizedBox(height: 5),
          TextField(controller: _titleCtrl, decoration: const InputDecoration(hintText: 'e.g. Closed for maintenance')),
          const SizedBox(height: 12),
          const Text('Message', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
          const SizedBox(height: 5),
          TextField(controller: _msgCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'e.g. Lot will be closed Sunday 10AM–2PM for resurfacing.')),
          const SizedBox(height: 12),
          const Text('Type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
          const SizedBox(height: 5),
          DropdownButtonFormField<String>(
            value: _type, decoration: const InputDecoration(),
            items: [
              const DropdownMenuItem(value: 'info', child: Text('ℹ️ Info')),
              const DropdownMenuItem(value: 'warn', child: Text('⚠️ Warning')),
              const DropdownMenuItem(value: 'promo', child: Text('🎁 Offer')),
            ],
            onChanged: (v) => setState(() => _type = v!),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () {
              if (_titleCtrl.text.trim().isEmpty || _msgCtrl.text.trim().isEmpty) {
                showAppToast(context, 'Title and message required'); return;
              }
              setState(() => _announces.insert(0, {
                'title': _titleCtrl.text.trim(),
                'msg': _msgCtrl.text.trim(),
                'type': _type,
                'posted': 'Today',
              }));
              _titleCtrl.clear(); _msgCtrl.clear();
              showAppToast(context, 'Announcement posted!');
            },
            child: const Text('Post announcement'),
          ),
        ])),
        const SizedBox(height: 16),
        if (_announces.isNotEmpty) ...[
          const SectionHeader(text: 'Posted announcements'),
          ..._announces.asMap().entries.map((e) {
            final a = e.value;
            final borderColor = a['type'] == 'warn' ? AppColors.warning
              : a['type'] == 'promo' ? AppColors.success : AppColors.primary;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border(left: BorderSide(color: borderColor, width: 4)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4)],
                ),
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(a['title']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
                    GestureDetector(
                      onTap: () => setState(() => _announces.removeAt(e.key)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.dangerLight, borderRadius: BorderRadius.circular(6)),
                        child: const Text('Remove', style: TextStyle(fontSize: 11, color: AppColors.danger, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(a['msg']!, style: const TextStyle(fontSize: 12, color: AppColors.text2, height: 1.4)),
                  const SizedBox(height: 6),
                  Text('Posted ${a['posted']}', style: const TextStyle(fontSize: 11, color: AppColors.text3)),
                ]),
              ),
            );
          }),
        ] else
          const Center(child: Padding(
            padding: EdgeInsets.all(32),
            child: Text('No announcements posted', style: TextStyle(color: AppColors.text2)),
          )),
      ]),
    );
  }
}

// ── Lot Owner Payout Screen ──
class LoPayoutScreen extends StatefulWidget {
  final ParkingLot lot;
  const LoPayoutScreen({super.key, required this.lot});
  @override
  State<LoPayoutScreen> createState() => _LoPayoutScreenState();
}

class _LoPayoutScreenState extends State<LoPayoutScreen> {
  final _nameCtrl = TextEditingController();
  final _accCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final books = state.bookings.where((b) => b.lotId == widget.lot.id && b.status == 'completed').toList();
    final totalEarned = books.fold(0, (a, b) => a + b.amount);
    const feeRate = 10;
    final platformFee = (totalEarned * feeRate / 100).round();
    final netEarned = totalEarned - platformFee;
    final paid = (netEarned * 0.6).round();
    final pending = netEarned - paid;

    // Simulated if no real data
    final displayTotal = totalEarned == 0 ? 8250 : totalEarned;
    final displayFee = (displayTotal * feeRate / 100).round();
    final displayNet = displayTotal - displayFee;
    final displayPaid = 4950;
    final displayPending = displayNet - displayPaid;

    return Scaffold(
      appBar: AppBar(title: const Text('Payouts')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Summary
        Row(children: [
          Expanded(child: MetricCard(value: '₹$displayNet', label: 'Net earned', valueColor: AppColors.success)),
          const SizedBox(width: 12),
          Expanded(child: MetricCard(value: '₹$displayPending', label: 'Pending payout', valueColor: AppColors.primary)),
        ]),
        const SizedBox(height: 16),

        // Breakdown
        AppCard(child: Column(children: [
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
            child: Row(children: [
              const Icon(Icons.info_outline, size: 14, color: AppColors.text3),
              const SizedBox(width: 6),
              Text('Platform fee: $feeRate% deducted by ParkEase from all bookings',
                style: const TextStyle(fontSize: 11, color: AppColors.text2)),
            ]),
          ),
          InfoRow(label: 'Gross revenue', value: Text('₹$displayTotal', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          InfoRow(label: 'ParkEase fee ($feeRate%)', value: Text('−₹$displayFee', style: const TextStyle(fontSize: 13, color: AppColors.danger))),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Your net earnings', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              Text('₹$displayNet', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.success)),
            ]),
          ),
          InfoRow(label: 'Already paid out', value: Text('₹$displayPaid', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
          InfoRow(label: 'Pending', value: Text('₹$displayPending', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)), isLast: true),
        ])),
        const SizedBox(height: 14),

        if (displayPending > 0)
          ElevatedButton(
            onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
              title: const Text('Request payout?'),
              content: Text('₹$displayPending will be transferred within 2 business days.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                TextButton(onPressed: () { Navigator.pop(context); showAppToast(context, 'Payout of ₹$displayPending requested! Credit in 2 days.'); }, child: const Text('Request')),
              ],
            )),
            child: Text('Request payout of ₹$displayPending'),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(10)),
            child: const Text('✓ All earnings paid out', style: TextStyle(fontSize: 13, color: AppColors.success, fontWeight: FontWeight.w600)),
          ),
        const SizedBox(height: 20),

        // Bank details
        const SectionHeader(text: 'Bank / UPI details'),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _bankField('Account holder name', _nameCtrl, 'As per bank records'),
          _bankField('Account number', _accCtrl, 'XXXX XXXX XXXX', TextInputType.number),
          _bankField('IFSC code', _ifscCtrl, 'SBIN0001234'),
          _bankField('UPI ID (optional)', _upiCtrl, 'name@upi'),
          OutlinedButton(
            onPressed: () => showAppToast(context, 'Bank details saved!'),
            child: const Text('Save bank details'),
          ),
        ])),
        const SizedBox(height: 16),

        // Payout history
        const SectionHeader(text: 'Payout history'),
        AppCard(child: Column(children: [
          InfoRow(label: '15 Mar 2025', value: const Text('₹2,400 ✓ Paid', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.success))),
          InfoRow(label: '28 Feb 2025', value: const Text('₹1,850 ✓ Paid', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.success))),
          InfoRow(label: '15 Feb 2025', value: const Text('₹3,100 ✓ Paid', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.success)), isLast: true),
        ])),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _bankField(String label, TextEditingController ctrl, String hint, [TextInputType? type]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        TextField(controller: ctrl, keyboardType: type, decoration: InputDecoration(hintText: hint)),
      ]),
    );
  }
}
