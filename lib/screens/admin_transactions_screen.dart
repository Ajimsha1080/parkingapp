import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class AdminTransactionsScreen extends StatefulWidget {
  const AdminTransactionsScreen({super.key});

  @override
  State<AdminTransactionsScreen> createState() => _AdminTransactionsScreenState();
}

class _AdminTransactionsScreenState extends State<AdminTransactionsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    List<TransactionRecord> txns = state.transactions;

    if (_filter != 'All') {
      txns = txns.where((t) => t.userEmail.contains(_filter.toLowerCase()) || t.bookingId.contains(_filter)).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Ledger'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _filterChip('All'),
                _filterChip('guest'),
                _filterChip('priya'),
              ],
            ),
          ),
        ),
      ),
      body: txns.isEmpty
          ? const AppEmptyState(
              icon: Icons.account_balance_outlined,
              title: 'No transactions yet',
              subtitle: 'The audit log will appear here once bookings are confirmed.')
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: txns.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final t = txns[i];
                return AppCard(
                  child: Column(children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                        child: const Icon(Icons.arrow_upward, color: AppColors.success, size: 16),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Booking Receipt', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        Text(t.userEmail, style: const TextStyle(fontSize: 11, color: AppColors.text2)),
                      ])),
                      Text('₹${t.amount}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.success)),
                    ]),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('COMMISSION (10%)', style: TextStyle(fontSize: 9, color: AppColors.text3, fontWeight: FontWeight.w700)),
                        Text('₹${t.platformCommission}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ]),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        const Text('TRANSACTION DATE', style: TextStyle(fontSize: 9, color: AppColors.text3, fontWeight: FontWeight.w700)),
                        Text(DateFormat('d MMM, HH:mm').format(t.timestamp), style: const TextStyle(fontSize: 12, color: AppColors.text2)),
                      ]),
                    ]),
                  ]),
                );
              },
            ),
    );
  }

  Widget _filterChip(String label) {
    final active = _filter == label;
    return GestureDetector(
      onTap: () => setState(() => _filter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? AppColors.primary : AppColors.border),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.text2)),
      ),
    );
  }
}
