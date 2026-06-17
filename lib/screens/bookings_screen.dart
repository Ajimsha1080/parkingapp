import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'main_shell.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.text2,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'Active'), Tab(text: 'Upcoming'), Tab(text: 'History')],
        ),
      ),
      body: TabBarView(controller: _tab, children: [
        _BookingList(type: 'active'),
        _BookingList(type: 'upcoming'),
        _BookingList(type: 'history'),
      ]),
    );
  }
}

class _BookingList extends StatelessWidget {
  final String type;
  const _BookingList({required this.type});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (state.isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => const BookingSkeleton(),
      );
    }

    final List<Booking> items = type == 'active'
        ? state.activeBookings
        : type == 'upcoming'
            ? state.upcomingBookings
            : state.historyBookings;

    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No $type bookings',
        subtitle: 'You don\'t have any ${type == 'history' ? 'past' : type} bookings at the moment.',
        actionLabel: type == 'active' ? 'Book now' : null,
        onAction: type == 'active' ? () => MainShell.switchTab(0) : null,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _BookingCard(booking: items[i]),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  const _BookingCard({required this.booking});

  String _fmtDateTime(DateTime dt) => DateFormat('d MMM, h:mm a').format(dt);
  String _fmtDate(DateTime dt) => DateFormat('d MMM yyyy').format(dt);

  Color get _statusColor {
    switch (booking.status) {
      case 'active': return AppColors.success;
      case 'upcoming': return AppColors.primary;
      case 'completed': return AppColors.text2;
      case 'cancelled': return AppColors.danger;
      default: return AppColors.text2;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();

    return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(booking.lotName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: _statusColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(booking.status.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _statusColor)),
        ),
      ]),
      const SizedBox(height: 4),
      Text('#${booking.id}', style: const TextStyle(fontSize: 12, color: AppColors.text2, fontFamily: 'monospace')),
      const SizedBox(height: 10),
      Row(children: [
        const Icon(Icons.local_parking, size: 14, color: AppColors.text2),
        const SizedBox(width: 4),
        Text('Slot ${booking.slot}', style: const TextStyle(fontSize: 13, fontFamily: 'monospace', fontWeight: FontWeight.w700, color: AppColors.primary)),
        const SizedBox(width: 12),
        LicensePlate(text: booking.vehicle),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        const Icon(Icons.access_time, size: 12, color: AppColors.text2),
        const SizedBox(width: 4),
        Text('${_fmtDateTime(booking.start)} → ${_fmtDateTime(booking.end)}',
          style: const TextStyle(fontSize: 12, color: AppColors.text2)),
      ]),
      const SizedBox(height: 10),
      const Divider(color: AppColors.border, height: 1),
      const SizedBox(height: 10),
      Row(children: [
        Text('₹${booking.amount}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.success)),
        const Spacer(),
        if (booking.status == 'active') ...[
          OutlinedButton(
            onPressed: () {
              showAppSheet(context, child: _ExitSheet(booking: booking));
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            child: const Text('Exit'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => showAppToast(context, 'QR shown at gate'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            child: const Text('Show QR'),
          ),
        ],
        if (booking.status == 'upcoming')
          OutlinedButton(
            onPressed: () {
              showDialog(context: context, builder: (_) => AlertDialog(
                title: const Text('Cancel booking?'),
                content: const Text('This booking will be cancelled and a refund processed within 3–5 business days.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Keep')),
                  TextButton(
                    onPressed: () { state.cancelBooking(booking.id); Navigator.pop(context); showAppToast(context, 'Booking cancelled'); },
                    child: const Text('Cancel booking', style: TextStyle(color: AppColors.danger)),
                  ),
                ],
              ));
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
            ),
            child: const Text('Cancel'),
          ),
        if (booking.status == 'completed')
          OutlinedButton(
            onPressed: () => showAppToast(context, 'Review feature available in lot detail'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            child: const Text('Rate'),
          ),
      ]),
    ]));
  }
}

class _ExitSheet extends StatelessWidget {
  final Booking booking;
  const _ExitSheet({required this.booking});

  String _elapsed(DateTime start) {
    final diff = DateTime.now().difference(start);
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        const Text('Confirm exit', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        InfoRow(label: 'Slot', value: Text(booking.slot, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'monospace'))),
        InfoRow(label: 'Duration parked', value: Text(_elapsed(booking.start), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
        InfoRow(label: 'Total due', value: Text('₹${booking.amount}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.success)), isLast: true),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            context.read<AppState>().markExit(booking.id);
            Navigator.pop(context);
            showAppToast(context, 'Exit confirmed! Have a great day!');
          },
          child: Text('Confirm exit & pay ₹${booking.amount}'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      ]),
    );
  }
}
