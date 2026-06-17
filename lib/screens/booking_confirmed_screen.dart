import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../services/map_service.dart';
import 'package:intl/intl.dart';
import 'main_shell.dart';

class BookingConfirmedScreen extends StatelessWidget {
  final Booking booking;
  const BookingConfirmedScreen({super.key, required this.booking});

  String _fmt(DateTime dt) => DateFormat('d MMM, h:mm a').format(dt);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
        ),
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Success banner
        Column(children: [
          const SizedBox(height: 10),
          Container(
            width: 60, height: 60,
            decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
            child: const Icon(Icons.check, size: 30, color: AppColors.success),
          ),
          const SizedBox(height: 12),
          const Text("You're all set! 🎉", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
        ]),

        // QR Code (Moved Up)
        AppCard(
          child: Column(children: [
            const Text('Entry QR Code', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            const Text('Show at gate to enter', style: TextStyle(fontSize: 12, color: AppColors.text2)),
            const SizedBox(height: 14),
            Container(
              width: 140, height: 140,
              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
              child: Center(child: CustomPaint(size: const Size(100, 100), painter: _QrPainter())),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(6)),
              child: Text('#${booking.id}', style: const TextStyle(fontFamily: 'monospace', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
          ]),
        ),
        const SizedBox(height: 16),

        // Receipt
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: AppColors.primary,
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('BOOKING ID', style: TextStyle(fontSize: 11, color: Colors.white70)),
                  const SizedBox(height: 2),
                  Text('#${booking.id}', style: const TextStyle(fontFamily: 'monospace', fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                ]),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                  child: const Text('CONFIRMED', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ]),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                InfoRow(label: 'Parking lot', value: Text(booking.lotName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
                InfoRow(label: 'Slot number', value: Text(booking.slot, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary, fontFamily: 'monospace'))),
                InfoRow(label: 'Vehicle', value: LicensePlate(text: booking.vehicle)),
                InfoRow(label: 'Entry after', value: Text(_fmt(booking.start), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
                InfoRow(label: 'Exit before', value: Text(_fmt(booking.end), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
                InfoRow(label: 'Duration', value: Text('${booking.durationHours}h', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
                const DashedDivider(),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Amount paid', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  Text('₹${booking.amount}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.success)),
                ]),
              ]),
            ),
            Container(height: 1, color: AppColors.border),
          ]),
        ),
        const SizedBox(height: 12),

        // QR Code (simulated)
        AppCard(
          child: Column(children: [
            const Text('Entry QR Code', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            const Text('Show at gate to enter · Valid until exit', style: TextStyle(fontSize: 12, color: AppColors.text2)),
            const SizedBox(height: 14),
            Container(
              width: 140, height: 140,
              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
              child: Center(child: CustomPaint(size: const Size(100, 100), painter: _QrPainter())),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(6)),
              child: Text('#${booking.id}', style: const TextStyle(fontFamily: 'monospace', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
            const SizedBox(height: 10),
            const Text('Screenshot or present this screen at the gate', style: TextStyle(fontSize: 11, color: AppColors.text3)),
          ]),
        ),
        const SizedBox(height: 12),

        // Reminders
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Reminders', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ...[
              ['🕐', 'Arrive within 15 min of your booking start time'],
              ['📵', 'Do not share your QR code with others'],
              ['💸', 'Additional hours charged at ₹${booking.hourlyRate}/hr on exit'],
              ['📞', 'Need help? Call 1800-420-7275'],
            ].map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r[0], style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                Expanded(child: Text(r[1], style: const TextStyle(fontSize: 12, color: AppColors.text2, height: 1.5))),
              ]),
            )),
          ]),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () {
            final lot = context.read<AppState>().lots.firstWhere((l) => l.id == booking.lotId);
            MapService.openNavigation(lot.lat, lot.lng);
          },
          icon: const Icon(Icons.navigation_outlined, size: 18),
          label: const Text('Start Navigation'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst), child: const Text('Back to home')),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () {
            Navigator.of(context).popUntil((r) => r.isFirst);
            MainShell.switchTab(2);
          },
          child: const Text('View all bookings'),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}

// Simple QR-like decoration painter
class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.text1..style = PaintingStyle.fill;
    const cell = 10.0;
    const grid = [
      [1,1,1,1,1,1,1,0,1,1],
      [1,0,0,0,0,0,1,0,0,1],
      [1,0,1,1,1,0,1,0,1,0],
      [1,0,1,1,1,0,1,1,1,1],
      [1,0,1,1,1,0,1,0,0,0],
      [1,0,0,0,0,0,1,0,1,1],
      [1,1,1,1,1,1,1,0,1,0],
      [0,0,0,0,0,0,0,0,0,1],
      [1,0,1,1,0,1,1,1,0,1],
      [1,1,1,0,0,0,1,1,1,0],
    ];
    for (int r = 0; r < grid.length; r++) {
      for (int c = 0; c < grid[r].length; c++) {
        if (grid[r][c] == 1) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell - 1, cell - 1), paint);
        }
      }
    }
  }
  @override
  bool shouldRepaint(_) => false;
}
