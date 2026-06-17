import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final weekData = [55, 65, 48, 72, 80, 95, 88];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = DateTime.now().weekday - 1;
    final hours = ['6A','8A','10A','12P','2P','4P','6P','8P','10P'];
    final hourData = [10, 28, 45, 62, 58, 75, 90, 70, 40];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(
            tooltip: 'Export Financial CSV',
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () => showAppToast(context, 'Report exported to Downloads folder'),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [

        // Dynamic Pricing Control Card (Enterprise Feature)
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            const Icon(Icons.bolt, color: AppColors.secondary, size: 28),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Dynamic Pricing Engine', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              Text(state.isDynamicPricingEnabled ? 'Active: High demand rates applied' : 'Inactive: Using fixed rates',
                style: const TextStyle(fontSize: 12, color: AppColors.text2)),
            ])),
            Switch.adaptive(
              value: state.isDynamicPricingEnabled,
              onChanged: (_) => state.toggleDynamicPricing(),
              activeColor: AppColors.primary,
            ),
          ]),
        ),
        const SizedBox(height: 20),

        // KPI Row
        GridView.count(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2, childAspectRatio: 2.0, crossAxisSpacing: 12, mainAxisSpacing: 12,
          children: [
            MetricCard(value: '₹${state.totalRevenue.toLocaleString()}', label: 'Today\'s gross revenue', valueColor: AppColors.success),
            MetricCard(value: '${state.bookings.length}', label: 'Total bookings', valueColor: AppColors.primary),
            MetricCard(value: '${(state.totalCapacity > 0 ? state.totalOccupied / state.totalCapacity * 100 : 0).round()}%', label: 'Avg occupancy', valueColor: AppColors.warning),
            MetricCard(value: '₹${state.completedRevenue}', label: 'Collected', valueColor: AppColors.primaryDark),
          ],
        ),
        const SizedBox(height: 20),

        // Weekly trend
        const SectionHeader(text: 'Weekly occupancy trend'),
        AppCard(child: Column(children: [
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final pct = weekData[i] / 100.0;
                final isToday = i == today;
                return Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Text('${weekData[i]}%', style: TextStyle(fontSize: 9, color: isToday ? AppColors.primary : AppColors.text3)),
                  const SizedBox(height: 3),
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
        const SizedBox(height: 16),

        // Hourly heatmap
        const SectionHeader(text: 'Today — hourly traffic'),
        AppCard(child: Column(children: [
          SizedBox(
            height: 100,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(hours.length, (i) {
                final pct = hourData[i] / 100.0;
                Color barColor;
                if (hourData[i] > 75) barColor = AppColors.danger;
                else if (hourData[i] > 50) barColor = AppColors.warning;
                else barColor = AppColors.success;
                return Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Expanded(child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FractionallySizedBox(
                      alignment: Alignment.bottomCenter,
                      heightFactor: pct,
                      child: Container(
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                        ),
                      ),
                    ),
                  )),
                  const SizedBox(height: 4),
                  Text(hours[i], style: const TextStyle(fontSize: 9, color: AppColors.text3)),
                ]));
              }),
            ),
          ),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _Legend('Low', AppColors.success),
            const SizedBox(width: 12),
            _Legend('Medium', AppColors.warning),
            const SizedBox(width: 12),
            _Legend('High', AppColors.danger),
          ]),
        ])),
        const SizedBox(height: 16),

        // Revenue by lot
        const SectionHeader(text: 'Revenue by lot'),
        AppCard(child: Column(children: state.lots.asMap().entries.map((e) {
          final lot = e.value;
          final lotRev = (lot.totalSlots - lot.availableSlots) * lot.rate * 2;
          final pct = state.totalRevenue > 0 ? lotRev / state.totalRevenue : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(lot.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                Text('₹$lotRev', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.success)),
              ]),
              const SizedBox(height: 4),
              AppProgressBar(value: pct, color: AppColors.primary),
              const SizedBox(height: 3),
              Text('${(pct * 100).round()}% of total · ${lot.totalSlots - lot.availableSlots} vehicles', style: const TextStyle(fontSize: 10, color: AppColors.text2)),
            ]),
          );
        }).toList())),
        const SizedBox(height: 16),

        // Platform fee summary
        AppCard(child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Platform income (10% fee)', style: TextStyle(fontSize: 12, color: Colors.white70)),
              const SizedBox(height: 4),
              Text('₹${(state.completedRevenue * 0.1).round()}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 2),
              Text('from ${state.historyBookings.where((b) => b.status == 'completed').length} completed bookings', style: const TextStyle(fontSize: 11, color: Colors.white54)),
            ])),
            const Icon(Icons.account_balance_wallet_outlined, size: 40, color: Colors.white30),
          ]),
        )),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  final String label;
  final Color color;
  const _Legend(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.text2)),
    ]);
  }
}

extension on int {
  String toLocaleString() {
    // Simple Indian number formatting (no ₹ prefix — caller adds it)
    if (this >= 100000) return '${(this / 100000).toStringAsFixed(1)}L';
    if (this >= 1000) return '${(this / 1000).toStringAsFixed(1)}K';
    return toString();
  }
}
