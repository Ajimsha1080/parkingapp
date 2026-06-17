import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'package:intl/intl.dart';

class SlotManagerDashboard extends StatefulWidget {
  const SlotManagerDashboard({super.key});
  @override
  State<SlotManagerDashboard> createState() => _SlotManagerDashboardState();
}

class _SlotManagerDashboardState extends State<SlotManagerDashboard> with SingleTickerProviderStateMixin {
  int _index = 0;
  String? _selectedSlot;
  late TabController _floorTab;
  final _activityLog = <Map<String, String>>[
    {'time': '10:32 AM', 'desc': 'KL 05 CM 7890 entered → B-C07', 'type': 'entry'},
    {'time': '09:45 AM', 'desc': 'KL 01 AB 1234 exited ← A-C03 · ₹60', 'type': 'exit'},
  ];

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final lot = state.lots.isNotEmpty ? state.lots.first : null;
    _floorTab = TabController(length: lot?.floors ?? 1, vsync: this);
  }

  @override
  void dispose() { _floorTab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lot = state.lots.isNotEmpty ? state.lots.first : null;

    if (lot == null) return const Scaffold(body: Center(child: Text('No lot assigned')));

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Slot Manager', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(lot.name, style: const TextStyle(fontSize: 11, color: AppColors.text2)),
        ]),
        bottom: lot.floors > 1 ? TabBar(
          controller: _floorTab,
          labelColor: AppColors.primary,
          indicatorColor: AppColors.primary,
          tabs: List.generate(lot.floors, (i) => Tab(text: 'Floor ${String.fromCharCode(65 + i)}')),
        ) : null,
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => state.logout())],
      ),
      body: [
        _MapTab(
          lot: lot,
          selectedSlot: _selectedSlot,
          onSlotSelected: (s) => setState(() => _selectedSlot = s),
          floorTab: _floorTab,
        ),
        _EntryExitTab(
          lot: lot,
          onLog: (entry) => setState(() => _activityLog.insert(0, entry)),
        ),
        _VehiclesTab(bookings: state.activeBookings),
        _LogTab(log: _activityLog),
      ][_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), label: 'Slot Map'),
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Entry/Exit'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_car_outlined), label: 'Vehicles'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Log'),
        ],
      ),
    );
  }
}

class _MapTab extends StatelessWidget {
  final ParkingLot lot;
  final String? selectedSlot;
  final ValueChanged<String?> onSlotSelected;
  final TabController floorTab;
  const _MapTab({required this.lot, required this.selectedSlot, required this.onSlotSelected, required this.floorTab});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // Summary bar
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: Colors.white,
        child: Row(children: [
          _pill('${lot.availableSlots}', 'free', AppColors.success),
          const SizedBox(width: 10),
          _pill('${lot.totalSlots - lot.availableSlots}', 'occupied', AppColors.danger),
          const SizedBox(width: 10),
          _pill('${lot.floors}', 'floors', AppColors.primary),
        ]),
      ),
      const Divider(color: AppColors.border, height: 1),
      Expanded(
        child: TabBarView(
          controller: floorTab,
          children: List.generate(lot.floors, (fIdx) {
            final floorChar = String.fromCharCode(65 + fIdx);
            final slots = lot.slots.where((s) => s.id.startsWith(floorChar)).toList();
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 1.2, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemCount: slots.length,
              itemBuilder: (_, i) {
                final slot = slots[i];
                final isSelected = slot.id == selectedSlot;
                Color color;
                if (slot.status == SlotStatus.available) color = AppColors.success;
                else if (slot.status == SlotStatus.occupied) color = AppColors.danger;
                else if (slot.status == SlotStatus.reserved) color = AppColors.warning;
                else color = AppColors.text3;

                return GestureDetector(
                  onTap: () => onSlotSelected(isSelected ? null : slot.id),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary.withOpacity(0.1) : color.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: isSelected ? AppColors.primary : color, width: 1.5),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(slot.type == 'car' ? Icons.directions_car : Icons.directions_bike, size: 14, color: isSelected ? AppColors.primary : color),
                      const SizedBox(height: 2),
                      Text(slot.id, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: isSelected ? AppColors.primary : color)),
                    ]),
                  ),
                );
              },
            );
          }),
        ),
      ),
      if (selectedSlot != null)
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          color: Colors.white,
          child: Row(children: [
            Expanded(child: OutlinedButton(onPressed: () { showAppToast(context, 'Slot $selectedSlot set to maintenance'); onSlotSelected(null); }, child: const Text('Maintenance'))),
            const SizedBox(width: 10),
            Expanded(child: ElevatedButton(onPressed: () { showAppToast(context, 'Walk-in recorded for $selectedSlot'); onSlotSelected(null); }, child: const Text('Record Walk-in'))),
          ]),
        ),
    ]);
  }

  Widget _pill(String val, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
    child: Column(children: [
      Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 9, color: AppColors.text2)),
    ]),
  );
}

class _EntryExitTab extends StatefulWidget {
  final ParkingLot lot;
  final ValueChanged<Map<String, String>> onLog;
  const _EntryExitTab({required this.lot, required this.onLog});
  @override
  State<_EntryExitTab> createState() => _EntryExitTabState();
}

class _EntryExitTabState extends State<_EntryExitTab> {
  final _plateCtrl = TextEditingController();
  bool _isEntry = true;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        Expanded(child: GestureDetector(onTap: () => setState(() => _isEntry = true), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _isEntry ? AppColors.successLight : Colors.white, borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)), border: Border.all(color: _isEntry ? AppColors.success : AppColors.border)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.login, size: 16, color: _isEntry ? AppColors.success : AppColors.text2), const SizedBox(width: 6), Text('Entry', style: TextStyle(fontWeight: FontWeight.w700, color: _isEntry ? AppColors.success : AppColors.text2))])))),
        Expanded(child: GestureDetector(onTap: () => setState(() => _isEntry = false), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: !_isEntry ? AppColors.dangerLight : Colors.white, borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)), border: Border.all(color: !_isEntry ? AppColors.danger : AppColors.border)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.logout, size: 16, color: !_isEntry ? AppColors.danger : AppColors.text2), const SizedBox(width: 6), Text('Exit', style: TextStyle(fontWeight: FontWeight.w700, color: !_isEntry ? AppColors.danger : AppColors.text2))])))),
      ]),
      const SizedBox(height: 16),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_isEntry ? 'Vehicle entry' : 'Vehicle exit', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        const Text('License plate', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        TextField(controller: _plateCtrl, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(hintText: 'KL XX YY 0000')),
        const SizedBox(height: 14),
        ElevatedButton(onPressed: () {
          if (_plateCtrl.text.trim().isEmpty) { showAppToast(context, 'Enter license plate'); return; }
          final plate = _plateCtrl.text.trim().toUpperCase();
          final now = DateFormat('h:mm a').format(DateTime.now());
          final avail = widget.lot.slots.where((s) => s.status == SlotStatus.available).toList();
          final slot = avail.isNotEmpty ? avail.first.id : 'N/A';
          widget.onLog({'time': now, 'desc': '$plate ${_isEntry ? 'entered → $slot' : 'exited ← ₹60 collected'}', 'type': _isEntry ? 'entry' : 'exit'});
          showAppToast(context, _isEntry ? '$plate: Entry for $slot' : '$plate: Exit marked');
          _plateCtrl.clear();
        }, style: ElevatedButton.styleFrom(backgroundColor: _isEntry ? AppColors.success : AppColors.danger), child: Text(_isEntry ? 'Record entry' : 'Record exit'))
      ])),
    ]);
  }
}

class _VehiclesTab extends StatelessWidget {
  final List<Booking> bookings;
  const _VehiclesTab({required this.bookings});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) return const Center(child: Text('No vehicles parked', style: TextStyle(color: AppColors.text2)));
    return ListView.separated(padding: const EdgeInsets.all(16), itemCount: bookings.length, separatorBuilder: (_, __) => const SizedBox(height: 10), itemBuilder: (_, i) {
      final b = bookings[i];
      return AppCard(child: Row(children: [
        const Icon(Icons.directions_car, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [LicensePlate(text: b.vehicle), const SizedBox(height: 4), Text('Slot ${b.slot}', style: const TextStyle(fontSize: 12, color: AppColors.text2))])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('₹${b.amount}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.success)), Text('${b.durationHours}h', style: const TextStyle(fontSize: 11, color: AppColors.text2))]),
      ]));
    });
  }
}

class _LogTab extends StatelessWidget {
  final List<Map<String, String>> log;
  const _LogTab({required this.log});

  @override
  Widget build(BuildContext context) {
    if (log.isEmpty) return const Center(child: Text('No activity yet', style: TextStyle(color: AppColors.text2)));
    return ListView.separated(padding: const EdgeInsets.all(16), itemCount: log.length, separatorBuilder: (_, __) => const SizedBox(height: 8), itemBuilder: (_, i) {
      final e = log[i];
      final isEntry = e['type'] == 'entry';
      return AppCard(child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: isEntry ? AppColors.successLight : AppColors.dangerLight, borderRadius: BorderRadius.circular(8)), child: Icon(isEntry ? Icons.login : Icons.logout, size: 18, color: isEntry ? AppColors.success : AppColors.danger)),
        const SizedBox(width: 12),
        Expanded(child: Text(e['desc'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
        Text(e['time'] ?? '', style: const TextStyle(fontSize: 11, color: AppColors.text3)),
      ]));
    });
  }
}
