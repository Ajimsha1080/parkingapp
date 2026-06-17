import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class AdminMapScreen extends StatefulWidget {
  const AdminMapScreen({super.key});
  @override
  State<AdminMapScreen> createState() => _AdminMapScreenState();
}

class _AdminMapScreenState extends State<AdminMapScreen> {
  String? _selectedLotId;
  GoogleMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final selectedLot = _selectedLotId != null
        ? state.lots.firstWhere((l) => l.id == _selectedLotId, orElse: () => state.lots.first)
        : null;

    final markers = state.lots.map((lot) {
      return Marker(
        markerId: MarkerId(lot.id),
        position: LatLng(lot.lat, lot.lng),
        infoWindow: InfoWindow(title: lot.name, snippet: lot.address),
        onTap: () => setState(() => _selectedLotId = lot.id),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          lot.isFull ? BitmapDescriptor.hueRed : BitmapDescriptor.hueAzure,
        ),
      );
    }).toSet();

    return Scaffold(
      appBar: AppBar(title: const Text('Live Map')),
      body: Column(children: [
        // Lot selector chips
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              _LotChip(label: 'All lots', selected: _selectedLotId == null, onTap: () => setState(() => _selectedLotId = null)),
              ...state.lots.map((l) => _LotChip(
                label: l.code, selected: _selectedLotId == l.id,
                onTap: () {
                  setState(() => _selectedLotId = l.id);
                  _mapController?.animateCamera(CameraUpdate.newLatLng(LatLng(l.lat, l.lng)));
                },
              )),
            ],
          ),
        ),

        Expanded(
          child: Stack(children: [
            GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(8.8932, 76.6141), // Center of Kollam
                zoom: 13,
              ),
              markers: markers,
              onMapCreated: (controller) => _mapController = controller,
              myLocationEnabled: true,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
            ),
            
            // Bottom Detail Card
            if (selectedLot != null)
              Positioned(
                left: 16, right: 16, bottom: 20,
                child: _LotMapDetail(lot: selectedLot),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _LotChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LotChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 1.5),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? AppColors.primary : AppColors.text2)),
      ),
    );
  }
}

class _LotMapDetail extends StatelessWidget {
  final ParkingLot lot;
  const _LotMapDetail({required this.lot});

  @override
  Widget build(BuildContext context) {
    final occ = lot.totalSlots - lot.availableSlots;
    final pct = lot.occupancyPct;
    return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(lot.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
        if (lot.isFull) AppBadge.danger('FULL')
        else if (lot.almostFull) AppBadge.warning('Busy')
        else AppBadge.success('Available'),
      ]),
      const SizedBox(height: 4),
      Text(lot.address, style: const TextStyle(fontSize: 12, color: AppColors.text2)),
      const SizedBox(height: 10),
      AppProgressBar(
        value: pct,
        color: lot.isFull ? AppColors.danger : lot.almostFull ? AppColors.warning : AppColors.primary,
      ),
      const SizedBox(height: 6),
      Row(children: [
        Text('$occ occupied · ${lot.availableSlots} free · ${lot.totalSlots} total',
          style: const TextStyle(fontSize: 12, color: AppColors.text2)),
        const Spacer(),
        Text('₹${lot.rate}/hr', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
      ]),
    ]));
  }
}
