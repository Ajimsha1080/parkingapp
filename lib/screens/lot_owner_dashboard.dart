import 'lot_owner_extras.dart';
import 'add_lot_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class LotOwnerDashboard extends StatefulWidget {
  const LotOwnerDashboard({super.key});
  @override
  State<LotOwnerDashboard> createState() => _LotOwnerDashboardState();
}

class _LotOwnerDashboardState extends State<LotOwnerDashboard> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final myLot = state.lots.where((l) => l.ownerId == state.user?.id).isNotEmpty
        ? state.lots.firstWhere((l) => l.ownerId == state.user?.id)
        : (state.lots.isNotEmpty ? state.lots.first : null);
    final pages = [
      _LoOverview(lot: myLot),
      _LoSlots(lot: myLot),
      _LoBookings(lot: myLot),
      _LoReviews(lot: myLot),
      _LoSettings(lot: myLot),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(state.user?.name ?? 'Lot Owner', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(width: 8),
          AppBadge.success('Active'),
        ]),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => state.logout())],
      ),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), label: 'Slots'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.star_outline), label: 'Reviews'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}

class _LoOverview extends StatelessWidget {
  final ParkingLot? lot;
  const _LoOverview({required this.lot});

  @override
  Widget build(BuildContext context) {
    if (lot == null) return const Center(child: Text('No lot assigned'));
    final occ = lot!.totalSlots - lot!.availableSlots;
    final todayRev = occ * lot!.rate * 2;

    return ListView(padding: const EdgeInsets.all(16), children: [
      // Lot card
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(lot!.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
              child: Text(lot!.code, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ]),
          const SizedBox(height: 4),
          Text(lot!.address, style: const TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 16),
          Row(children: [
            _StatPill('${lot!.availableSlots}/${lot!.totalSlots}', 'slots free'),
            const SizedBox(width: 12),
            _StatPill('₹$todayRev', 'today est.'),
            const SizedBox(width: 12),
            _StatPill(lot!.rating.toStringAsFixed(1), 'rating'),
          ]),
        ]),
      ),
      const SizedBox(height: 16),

      // KPIs
      GridView.count(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2, childAspectRatio: 1.8, crossAxisSpacing: 12, mainAxisSpacing: 12,
        children: [
          MetricCard(value: '$occ', label: 'Occupied now', valueColor: AppColors.warning),
          MetricCard(value: '₹$todayRev', label: 'Today (est.)', valueColor: AppColors.success),
          MetricCard(value: '₹${lot!.rate}', label: 'Hourly rate', valueColor: AppColors.primary),
          MetricCard(value: lot!.hours, label: 'Operating hours', valueColor: AppColors.text1),
        ],
      ),
      const SizedBox(height: 16),

      // Occupancy
      const SectionHeader(text: 'Occupancy'),
      AppCard(child: Column(children: [
        AppProgressBar(value: lot!.occupancyPct, color: lot!.occupancyPct > 0.9 ? AppColors.danger : AppColors.primary),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('$occ vehicles', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
          Text('${(lot!.occupancyPct * 100).round()}% full', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
          Text('${lot!.availableSlots} free', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
        ]),
      ])),
      const SizedBox(height: 16),

      // Quick actions
      const SectionHeader(text: 'Quick actions'),
      Row(children: [
        Expanded(child: _ActionTile(icon: Icons.add_circle_outline, label: 'Add new lot', color: AppColors.primary, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddLotScreen())))),
        const SizedBox(width: 12),
        Expanded(child: _ActionTile(icon: Icons.bar_chart, label: 'Revenue report', color: AppColors.success, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoPayoutScreen(lot: lot!))))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _ActionTile(icon: Icons.people_outline, label: 'View customers', color: AppColors.warning, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoCustomersScreen(lot: lot!))))),
        const SizedBox(width: 12),
        Expanded(child: _ActionTile(
          icon: Icons.campaign_outlined, 
          label: 'Announcement', 
          color: AppColors.primaryDark, 
          onTap: () {
            final state = context.read<AppState>();
            _showAnnouncementDialog(context, state, lot!.id);
          },
        )),
      ]),
    ]);
  }
}

void _showAnnouncementDialog(BuildContext context, AppState state, String lotId) {
  final ctrl = TextEditingController();
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Broadcast Announcement'),
      content: TextField(
        controller: ctrl,
        maxLines: 3,
        decoration: const InputDecoration(hintText: 'e.g. Free car wash for next 5 bookings!'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (ctrl.text.trim().isNotEmpty) {
              state.addAnnouncement(lotId, ctrl.text.trim());
              Navigator.pop(ctx);
              showAppToast(context, 'Broadcast sent to all users!');
            }
          },
          child: const Text('Send Broadcast'),
        ),
      ],
    ),
  );
}

class _StatPill extends StatelessWidget {
  final String value, label;
  const _StatPill(this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
    Text(label, style: const TextStyle(fontSize: 10, color: Colors.white60)),
  ]);
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () {
      HapticFeedback.lightImpact();
      onTap();
    },
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.3))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
      ]),
    ),
  );
}

class _LoSlots extends StatefulWidget {
  final ParkingLot? lot;
  const _LoSlots({required this.lot});
  @override
  State<_LoSlots> createState() => _LoSlotsState();
}

class _LoSlotsState extends State<_LoSlots> with SingleTickerProviderStateMixin {
  String? _selected;
  late TabController _floorTab;

  @override
  void initState() {
    super.initState();
    _floorTab = TabController(length: widget.lot?.floors ?? 1, vsync: this);
  }

  @override
  void dispose() { _floorTab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (widget.lot == null) return const Center(child: Text('No lot'));
    final lot = widget.lot!;
    
    return Column(children: [
      if (lot.floors > 1)
        TabBar(
          controller: _floorTab,
          labelColor: AppColors.primary,
          indicatorColor: AppColors.primary,
          tabs: List.generate(lot.floors, (i) => Tab(text: 'Floor ${String.fromCharCode(65 + i)}')),
        ),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          _legend('Available', AppColors.successLight, AppColors.success),
          const SizedBox(width: 12),
          _legend('Occupied', AppColors.dangerLight, AppColors.danger),
          const SizedBox(width: 12),
          _legend('Reserved', AppColors.warningLight, AppColors.warning),
          const SizedBox(width: 12),
          _legend('Maint.', AppColors.background, AppColors.text3),
        ]),
      ),
      Expanded(
        child: TabBarView(
          controller: _floorTab,
          children: List.generate(lot.floors, (fIdx) {
            final floorChar = String.fromCharCode(65 + fIdx);
            final slots = lot.slots.where((s) => s.id.startsWith(floorChar)).toList();
            
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 1.2, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemCount: slots.length,
              itemBuilder: (_, i) {
                final slot = slots[i];
                final isSelected = slot.id == _selected;
                Color color;
                if (slot.status == SlotStatus.available) color = AppColors.success;
                else if (slot.status == SlotStatus.occupied) color = AppColors.danger;
                else if (slot.status == SlotStatus.reserved) color = AppColors.warning;
                else color = AppColors.text3;

                return GestureDetector(
                  onTap: () => setState(() => _selected = isSelected ? null : slot.id),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary.withOpacity(0.1) : color.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8), 
                      border: Border.all(color: isSelected ? AppColors.primary : color, width: isSelected ? 2 : 1.5)
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(slot.type == 'car' ? Icons.directions_car : Icons.directions_bike, size: 14, color: isSelected ? AppColors.primary : color),
                        const SizedBox(height: 2),
                        Text(slot.id, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: isSelected ? AppColors.primary : color)),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ),
      if (_selected != null)
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          color: Colors.white,
          child: Row(children: [
            Expanded(child: OutlinedButton(onPressed: () { showAppToast(context, 'Slot $_selected set to maintenance'); setState(() => _selected = null); }, child: const Text('Set maintenance'))),
            const SizedBox(width: 10),
            Expanded(child: ElevatedButton(onPressed: () { showAppToast(context, 'Walk-in recorded for slot $_selected'); setState(() => _selected = null); }, child: const Text('Walk-in entry'))),
          ]),
        ),
    ]);
  }

  Widget _legend(String label, Color bg, Color color) => Row(children: [
    Container(width: 14, height: 14, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(3), border: Border.all(color: color))),
    const SizedBox(width: 4),
    Text(label, style: const TextStyle(fontSize: 10, color: AppColors.text2)),
  ]);
}

class _LoBookings extends StatelessWidget {
  final ParkingLot? lot;
  const _LoBookings({required this.lot});

  @override
  Widget build(BuildContext context) {
    if (lot == null) return const Center(child: Text('No lot'));
    final state = context.watch<AppState>();
    final books = state.bookings.where((b) => b.lotId == lot!.id).toList();
    if (books.isEmpty) return const Center(child: Text('No bookings yet', style: TextStyle(color: AppColors.text2)));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: books.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final b = books[i];
        return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('#${b.id}', style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: AppColors.text2)),
            const Spacer(),
            AppBadge(
              text: b.status.toUpperCase(),
              background: b.status == 'active' ? AppColors.successLight : AppColors.background,
              color: b.status == 'active' ? AppColors.success : AppColors.text2,
            ),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Text('Slot ${b.slot}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary, fontFamily: 'monospace')),
            const SizedBox(width: 10),
            LicensePlate(text: b.vehicle),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.access_time, size: 12, color: AppColors.text2),
            const SizedBox(width: 4),
            Text('${b.durationHours}h · ₹${b.amount}', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
          ]),
          if (b.status == 'active') ...[
            const SizedBox(height: 8),
            SizedBox(height: 32, child: ElevatedButton(
              onPressed: () { state.markExit(b.id); showAppToast(context, 'Exit marked'); },
              style: ElevatedButton.styleFrom(textStyle: const TextStyle(fontSize: 12)),
              child: const Text('Mark exit'),
            )),
          ],
        ]));
      },
    );
  }
}

class _LoReviews extends StatelessWidget {
  final ParkingLot? lot;
  const _LoReviews({required this.lot});

  @override
  Widget build(BuildContext context) {
    if (lot == null) return const Center(child: Text('No lot'));
    final state = context.watch<AppState>();
    final reviews = state.reviewsForLot(lot!.id);
    if (reviews.isEmpty) return const Center(child: Text('No reviews yet', style: TextStyle(color: AppColors.text2)));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: reviews.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final r = reviews[i];
        return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(radius: 16, backgroundColor: AppColors.primaryLight, child: Text(r.userInitials, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary))),
            const SizedBox(width: 10),
            Expanded(child: Text(r.userName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
            StarRating(rating: r.stars.toDouble()),
          ]),
          const SizedBox(height: 8),
          Text(r.comment, style: const TextStyle(fontSize: 13, height: 1.4)),
          if (r.adminReply != null) ...[
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
              child: Text('Your reply: ${r.adminReply}', style: const TextStyle(fontSize: 12, color: AppColors.primaryDark))),
          ],
          if (r.adminReply == null) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => showAppToast(context, 'Reply feature available'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), textStyle: const TextStyle(fontSize: 12)),
              child: const Text('Reply'),
            ),
          ],
        ]));
      },
    );
  }
}

class _LoSettings extends StatelessWidget {
  final ParkingLot? lot;
  const _LoSettings({required this.lot});

  @override
  Widget build(BuildContext context) {
    if (lot == null) return const Center(child: Text('No lot'));
    return ListView(padding: const EdgeInsets.all(16), children: [
      const SectionHeader(text: 'Lot information'),
      AppCard(child: Column(children: [
        InfoRow(label: 'Lot name', value: Text(lot!.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
        InfoRow(label: 'Address', value: Flexible(child: Text(lot!.address, style: const TextStyle(fontSize: 13), textAlign: TextAlign.right))),
        InfoRow(label: 'Hours', value: Text(lot!.hours, style: const TextStyle(fontSize: 13))),
        InfoRow(label: 'Entry method', value: Text(lot!.entryMethod, style: const TextStyle(fontSize: 13))),
        InfoRow(label: 'Hourly rate', value: Text('₹${lot!.rate}/hr', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary))),
        InfoRow(label: 'Daily max', value: Text('₹${lot!.dayRate}', style: const TextStyle(fontSize: 13)), isLast: true),
      ])),
      const SizedBox(height: 16),
      const SectionHeader(text: 'Actions'),
      AppCard(child: Column(children: [
        _SettingRow(icon: Icons.edit_outlined, label: 'Edit lot info', onTap: () => showAppToast(context, 'Edit lot info - shown inline')),
        const Divider(color: AppColors.border, height: 1),
        _SettingRow(icon: Icons.attach_money, label: 'Update pricing', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoPricingScreen(lot: lot!)))),
        const Divider(color: AppColors.border, height: 1),
        _SettingRow(icon: Icons.account_balance_outlined, label: 'Payout details', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoPayoutScreen(lot: lot!)))),
        const Divider(color: AppColors.border, height: 1),
        _SettingRow(icon: Icons.add_business_outlined, label: 'Add another lot', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddLotScreen()))),
      ])),
      const SizedBox(height: 20),
      OutlinedButton(
        onPressed: () => context.read<AppState>().logout(),
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
        child: const Text('Sign out'),
      ),
    ]);
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SettingRow({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Row(children: [
      Icon(icon, size: 18, color: AppColors.text2),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
      const Icon(Icons.chevron_right, size: 16, color: AppColors.text3),
    ])),
  );
}
