import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class AdminLotSlotsScreen extends StatefulWidget {
  final String lotId;
  const AdminLotSlotsScreen({super.key, required this.lotId});

  @override
  State<AdminLotSlotsScreen> createState() => _AdminLotSlotsScreenState();
}

class _AdminLotSlotsScreenState extends State<AdminLotSlotsScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final lot = state.lots.firstWhere((l) => l.id == widget.lotId);
    _tab = TabController(length: lot.floors, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lot = state.lots.firstWhere((l) => l.id == widget.lotId);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Slots — ${lot.code}'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: lot.floors > 4,
          labelColor: AppColors.primary,
          indicatorColor: AppColors.primary,
          tabs: List.generate(lot.floors, (i) => Tab(text: 'Floor ${String.fromCharCode(65 + i)}')),
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: List.generate(lot.floors, (fIdx) {
          final floorChar = String.fromCharCode(65 + fIdx);
          final floorSlots = lot.slots.where((s) => s.id.startsWith(floorChar)).toList();
          
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, childAspectRatio: 1.2, crossAxisSpacing: 8, mainAxisSpacing: 8
            ),
            itemCount: floorSlots.length,
            itemBuilder: (context, i) {
              final slot = floorSlots[i];
              Color color;
              if (slot.status == SlotStatus.available) color = AppColors.success;
              else if (slot.status == SlotStatus.occupied) color = AppColors.danger;
              else if (slot.status == SlotStatus.reserved) color = AppColors.warning;
              else color = AppColors.text3;

              return InkWell(
                onLongPress: () => _showSlotAction(context, lot, slot),
                child: Container(
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color, width: 1.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(slot.type == 'car' ? Icons.directions_car : Icons.directions_bike, size: 16, color: color),
                      const SizedBox(height: 4),
                      Text(slot.id, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }

  void _showSlotAction(BuildContext context, ParkingLot lot, SlotInfo slot) {
    final state = context.read<AppState>();
    showAppSheet(context, child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        Text('Manage Slot ${slot.id}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        _ActionBtn(label: 'Mark as Maintenance', icon: Icons.build_outlined, color: AppColors.text3, onTap: () {
          final updatedSlots = lot.slots.map((s) => s.id == slot.id ? SlotInfo(id: s.id, status: SlotStatus.maintenance, type: s.type) : s).toList();
          state.updateLotSlots(lot.id, updatedSlots);
          Navigator.pop(context);
          showAppToast(context, 'Slot updated to Maintenance');
        }),
        const SizedBox(height: 8),
        _ActionBtn(label: 'Force Clear Slot', icon: Icons.cleaning_services_outlined, color: AppColors.primary, onTap: () {
          final updatedSlots = lot.slots.map((s) => s.id == slot.id ? SlotInfo(id: s.id, status: SlotStatus.available, type: s.type) : s).toList();
          state.updateLotSlots(lot.id, updatedSlots);
          Navigator.pop(context);
          showAppToast(context, 'Slot Cleared and Available');
        }),
      ]),
    ));
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: color),
      label: Text(label, style: TextStyle(color: color)),
      style: OutlinedButton.styleFrom(side: BorderSide(color: color)),
    );
  }
}
