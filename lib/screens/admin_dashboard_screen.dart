import 'admin_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'admin_users_screen.dart';
import 'admin_analytics_screen.dart';
import 'admin_staff_screen.dart';
import 'admin_ratings_screen.dart';
import 'admin_promos_screen.dart';
import 'admin_ads_screen.dart';
import 'admin_notify_screen.dart';
import 'admin_map_screen.dart';
import 'admin_transactions_screen.dart';
import 'admin_lot_slots_screen.dart';
import 'add_lot_screen.dart';
import 'main_shell.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _navIndex = 0;

  final _pages = const [
    _AdminOverview(),
    _AdminLotsPage(),
    _AdminBookingsPage(),
    _AdminSettingsPage(),
  ];

  void _navigate(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'users': _navigate(const AdminUsersScreen()); break;
                case 'analytics': _navigate(const AdminAnalyticsScreen()); break;
                case 'transactions': _navigate(const AdminTransactionsScreen()); break;
                case 'staff': _navigate(const AdminStaffScreen()); break;
                case 'ratings': _navigate(const AdminRatingsScreen()); break;
                case 'promos': _navigate(const AdminPromosScreen()); break;
                case 'ads': _navigate(const AdminAdsScreen()); break;
                case 'notify': _navigate(const AdminNotifyScreen()); break;
                case 'map': _navigate(const AdminMapScreen()); break;
                case 'logout': state.logout(); break;
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'users', child: Row(children: [Icon(Icons.people_outline, size: 16), SizedBox(width: 8), Text('Users')])),
              const PopupMenuItem(value: 'analytics', child: Row(children: [Icon(Icons.bar_chart, size: 16), SizedBox(width: 8), Text('Analytics')])),
              const PopupMenuItem(value: 'transactions', child: Row(children: [Icon(Icons.receipt_outlined, size: 16), SizedBox(width: 8), Text('Transactions')])),
              const PopupMenuItem(value: 'staff', child: Row(children: [Icon(Icons.badge_outlined, size: 16), SizedBox(width: 8), Text('Staff')])),
              const PopupMenuItem(value: 'ratings', child: Row(children: [Icon(Icons.star_outline, size: 16), SizedBox(width: 8), Text('Ratings')])),
              const PopupMenuItem(value: 'promos', child: Row(children: [Icon(Icons.local_offer_outlined, size: 16), SizedBox(width: 8), Text('Promos')])),
              const PopupMenuItem(value: 'ads', child: Row(children: [Icon(Icons.campaign_outlined, size: 16), SizedBox(width: 8), Text('Ads')])),
              const PopupMenuItem(value: 'notify', child: Row(children: [Icon(Icons.notifications_outlined, size: 16), SizedBox(width: 8), Text('Notify')])),
              const PopupMenuItem(value: 'map', child: Row(children: [Icon(Icons.map_outlined, size: 16), SizedBox(width: 8), Text('Live Map')])),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'logout', child: Row(children: [Icon(Icons.logout, size: 16, color: AppColors.danger), SizedBox(width: 8), Text('Sign out', style: TextStyle(color: AppColors.danger))])),
            ],
          ),
        ],
      ),
      body: _pages[_navIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.local_parking_outlined), label: 'Lots'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}

class _AdminOverview extends StatelessWidget {
  const _AdminOverview();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final occupancyPct = state.totalCapacity > 0 ? (state.totalOccupied / state.totalCapacity * 100).round() : 0;
    final weekData = [55, 65, 48, 72, 80, 95, 88];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = DateTime.now().weekday - 1;

    return ListView(padding: const EdgeInsets.all(16), children: [
      // Enterprise: Pending Approvals Banner
      if (state.pendingLots.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              const Icon(Icons.verified_user_outlined, color: AppColors.warning, size: 28),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${state.pendingLots.length} Pending Lot Approvals', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const Text('Review documents and approve new owners.', style: TextStyle(fontSize: 12, color: AppColors.text2)),
              ])),
              ElevatedButton(
                onPressed: () => MainShell.switchTab(1), // Switch to Lots tab
                style: ElevatedButton.styleFrom(minimumSize: const Size(80, 36), textStyle: const TextStyle(fontSize: 11)),
                child: const Text('Review'),
              ),
            ]),
          ),
        ),

      // KPI Grid
      GridView.count(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2, childAspectRatio: 1.8, crossAxisSpacing: 12, mainAxisSpacing: 12,
        children: [
          MetricCard(value: '₹${state.totalRevenue.toStringAsFixed(0)}', label: 'Today (est.)', valueColor: AppColors.success),
          MetricCard(value: '$occupancyPct%', label: 'Occupancy', valueColor: AppColors.primary),
          MetricCard(value: '${state.totalOccupied}', label: 'Vehicles parked', valueColor: AppColors.warning),
          MetricCard(value: '${state.bookings.length}', label: 'Total bookings', valueColor: AppColors.text1),
        ],
      ),
      const SizedBox(height: 20),

      // Lot occupancy
      const SectionHeader(text: 'Lot occupancy'),
      AppCard(child: Column(children: state.lots.asMap().entries.map((e) {
        final lot = e.value;
        final occ = lot.totalSlots - lot.availableSlots;
        final pct = lot.totalSlots > 0 ? occ / lot.totalSlots : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(lot.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
              Text('$occ/${lot.totalSlots}', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
            ]),
            const SizedBox(height: 4),
            AppProgressBar(value: pct, color: pct > 0.9 ? AppColors.danger : pct > 0.7 ? AppColors.warning : AppColors.primary),
          ]),
        );
      }).toList())),
      const SizedBox(height: 20),

      // Weekly chart
      const SectionHeader(text: 'Weekly trend'),
      AppCard(child: Column(children: [
        SizedBox(
          height: 100,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final pct = weekData[i] / 100.0;
              final isToday = i == today;
              return Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Expanded(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: FractionallySizedBox(
                    alignment: Alignment.bottomCenter,
                    heightFactor: pct,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isToday ? AppColors.primary : AppColors.primaryLight,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                  ),
                )),
                const SizedBox(height: 6),
                Text(days[i], style: TextStyle(fontSize: 10, color: isToday ? AppColors.primary : AppColors.text3, fontWeight: isToday ? FontWeight.w700 : FontWeight.w400)),
              ]));
            }),
          ),
        ),
      ])),
      const SizedBox(height: 20),

      // Quick actions
      const SectionHeader(text: 'Quick actions'),
      GridView.count(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2, childAspectRatio: 2.5, crossAxisSpacing: 12, mainAxisSpacing: 12,
        children: [
          _QuickAction(icon: Icons.bar_chart, label: 'Analytics', color: AppColors.success,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminAnalyticsScreen()))),
          _QuickAction(icon: Icons.people_outline, label: 'Users', color: AppColors.primary,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminUsersScreen()))),
          _QuickAction(icon: Icons.campaign_outlined, label: 'Notify', color: AppColors.primaryDark,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminNotifyScreen()))),
          _QuickAction(icon: Icons.local_offer_outlined, label: 'Promos', color: const Color(0xFF534AB7),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPromosScreen()))),
          _QuickAction(icon: Icons.star_outline, label: 'Ratings', color: const Color(0xFFB45309),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminRatingsScreen()))),
          _QuickAction(icon: Icons.map_outlined, label: 'Live Map', color: AppColors.warning,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminMapScreen()))),
          _QuickAction(icon: Icons.badge_outlined, label: 'Staff', color: AppColors.text2,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminStaffScreen()))),
          _QuickAction(icon: Icons.add_circle_outline, label: 'Add lot', color: AppColors.success,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddLotScreen()))),
        ],
      ),
    ]);
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color))),
        ]),
      ),
    );
  }
}

class _AdminLotsPage extends StatelessWidget {
  const _AdminLotsPage();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pending = state.pendingLots;
    final active = state.approvedLots;

    return ListView(padding: const EdgeInsets.all(16), children: [
      if (pending.isNotEmpty) ...[
        const SectionHeader(text: 'Pending Approvals'),
        ...pending.map((lot) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(lot.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            Text(lot.address, style: const TextStyle(fontSize: 12, color: AppColors.text2)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => showAppToast(context, 'Document verification not available in demo'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 34), textStyle: const TextStyle(fontSize: 12)),
                child: const Text('View Docs'),
              )),
              const SizedBox(width: 8),
              Expanded(child: ElevatedButton(
                onPressed: () { state.approveLot(lot.id); showAppToast(context, 'Lot Approved!'); },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, minimumSize: const Size(0, 34), textStyle: const TextStyle(fontSize: 12)),
                child: const Text('Approve'),
              )),
            ]),
          ])),
        )),
        const SizedBox(height: 20),
      ],

      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${active.length} active parking lots', style: const TextStyle(fontSize: 13, color: AppColors.text2)),
        ElevatedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddLotScreen())),
          icon: const Icon(Icons.add, size: 14),
          label: const Text('Add lot'),
          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 34), padding: const EdgeInsets.symmetric(horizontal: 14), textStyle: const TextStyle(fontSize: 13)),
        ),
      ]),
      const SizedBox(height: 12),
      ...active.map((lot) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(lot.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            Switch(
              value: lot.active,
              onChanged: (_) => state.toggleLotActive(lot.id),
              activeColor: AppColors.primary,
            ),
          ]),
          Text(lot.address, style: const TextStyle(fontSize: 12, color: AppColors.text2)),
          const SizedBox(height: 10),
          Row(children: [
            _InfoPill('${lot.availableSlots}/${lot.totalSlots} free', AppColors.primaryLight, AppColors.primary),
            const SizedBox(width: 8),
            _InfoPill('₹${lot.rate}/hr', AppColors.successLight, AppColors.success),
            const SizedBox(width: 8),
            _InfoPill('Day ₹${lot.dayRate}', AppColors.warningLight, AppColors.warning),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminLotSlotsScreen(lotId: lot.id))),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 34), padding: const EdgeInsets.symmetric(horizontal: 12), textStyle: const TextStyle(fontSize: 12)),
              child: const Text('Manage slots'),
            )),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton(
              onPressed: () => _showEditRates(context, lot),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 34), padding: const EdgeInsets.symmetric(horizontal: 12), textStyle: const TextStyle(fontSize: 12)),
              child: const Text('Edit rates'),
            )),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton(
              onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
                title: const Text('Delete lot?'),
                content: Text('Remove ${lot.name}? This cannot be undone.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  TextButton(onPressed: () { state.deleteLot(lot.id); Navigator.pop(context); showAppToast(context, 'Lot deleted'); }, child: const Text('Delete', style: TextStyle(color: AppColors.danger))),
                ],
              )),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger), minimumSize: const Size(0, 34), padding: const EdgeInsets.symmetric(horizontal: 12), textStyle: const TextStyle(fontSize: 12)),
              child: const Text('Delete'),
            )),
          ]),
        ])),
      )),
    ]);
  }

  void _showEditRates(BuildContext context, ParkingLot lot) {
    final rateCtrl = TextEditingController(text: lot.rate.toString());
    final dayCtrl = TextEditingController(text: lot.dayRate.toString());
    showAppSheet(context, child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        Text('Edit rates — ${lot.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        const Text('Hourly rate (₹)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        TextField(controller: rateCtrl, keyboardType: TextInputType.number),
        const SizedBox(height: 12),
        const Text('Daily max (₹)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        TextField(controller: dayCtrl, keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            final r = int.tryParse(rateCtrl.text) ?? lot.rate;
            final d = int.tryParse(dayCtrl.text) ?? lot.dayRate;
            context.read<AppState>().updateLotRates(lot.id, r, d);
            Navigator.pop(context);
            showAppToast(context, 'Rates updated!');
          },
          child: const Text('Save rates'),
        ),
      ]),
    ));
  }
}

class _InfoPill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color color;
  const _InfoPill(this.text, this.bg, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

class _AdminBookingsPage extends StatelessWidget {
  const _AdminBookingsPage();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all = state.bookings;

    return ListView(padding: const EdgeInsets.all(16), children: [
      // Summary row
      Row(children: [
        Expanded(child: MetricCard(value: '${state.activeBookings.length}', label: 'Active', valueColor: AppColors.success)),
        const SizedBox(width: 10),
        Expanded(child: MetricCard(value: '${state.upcomingBookings.length}', label: 'Upcoming', valueColor: AppColors.primary)),
        const SizedBox(width: 10),
        Expanded(child: MetricCard(value: '${state.historyBookings.length}', label: 'Completed', valueColor: AppColors.text2)),
      ]),
      const SizedBox(height: 20),
      const SectionHeader(text: 'All bookings'),
      ...all.map((b) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(b.lotName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
            AppBadge(
              text: b.status.toUpperCase(),
              background: b.status == 'active' ? AppColors.successLight : b.status == 'upcoming' ? AppColors.primaryLight : AppColors.background,
              color: b.status == 'active' ? AppColors.success : b.status == 'upcoming' ? AppColors.primary : AppColors.text2,
            ),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Text('#${b.id}', style: const TextStyle(fontSize: 11, color: AppColors.text2, fontFamily: 'monospace')),
            const SizedBox(width: 10),
            Text('Slot ${b.slot}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary, fontFamily: 'monospace')),
            const Spacer(),
            Text('₹${b.amount}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.success)),
          ]),
          const SizedBox(height: 4),
          LicensePlate(text: b.vehicle),
          if (b.status == 'active') ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 32,
              child: ElevatedButton(
                onPressed: () { state.markExit(b.id); showAppToast(context, 'Exit marked for ${b.id}'); },
                style: ElevatedButton.styleFrom(textStyle: const TextStyle(fontSize: 12)),
                child: const Text('Mark exit'),
              ),
            ),
          ],
        ])),
      )),
    ]);
  }
}

// Delegated to AdminSettingsScreen
class _AdminSettingsPage extends StatelessWidget {
  const _AdminSettingsPage();

  @override
  Widget build(BuildContext context) {
    return const AdminSettingsScreen();
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;
  const _SettingItem({required this.icon, required this.label, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          Icon(icon, size: 18, color: AppColors.text2),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.text2)),
          ])),
          const Icon(Icons.chevron_right, size: 16, color: AppColors.text3),
        ]),
      ),
    );
  }
}
