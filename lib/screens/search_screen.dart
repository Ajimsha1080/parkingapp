import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../services/map_service.dart';
import 'lot_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _filter = 'all';
  String _query = '';

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  List<ParkingLot> _filtered(List<ParkingLot> lots) {
    var res = lots.where((l) => l.active).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      res = res.where((l) => l.name.toLowerCase().contains(q) || l.address.toLowerCase().contains(q)).toList();
    }
    switch (_filter) {
      case 'cheap': res.sort((a, b) => a.rate.compareTo(b.rate)); break;
      case 'near': res.sort((a, b) => a.distance.compareTo(b.distance)); break;
      case 'ev': res = res.where((l) => l.amenities.contains('EV charging')).toList(); break;
      case 'avail': res = res.where((l) => l.availableSlots >= 5).toList(); break;
      case 'open': res = res.where((l) => l.hours == '24 hours').toList(); break;
    }
    return res;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lots = _filtered(state.lots);
    return Scaffold(
      appBar: AppBar(title: const Text('Find Parking')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            controller: _ctrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search lot name or location…',
              prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.text3),
              suffixIcon: _query.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _ctrl.clear(); setState(() => _query = ''); })
                : null,
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Filter chips
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _chip('all', 'All'),
              _chip('cheap', 'Cheapest'),
              _chip('near', 'Nearest'),
              _chip('ev', 'EV charging'),
              _chip('avail', '5+ free'),
              _chip('open', 'Open 24h'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: state.isLoading
            ? ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 5,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, __) => const LotCardSkeleton(),
              )
            : lots.isEmpty
              ? AppEmptyState(
                  icon: Icons.search_off_outlined,
                  title: 'No lots found',
                  subtitle: _query.isEmpty
                    ? 'No parking lots match the selected filter.'
                    : 'No parking lots found for "$_query". Try a different name or location.',
                  actionLabel: 'Clear search',
                  onAction: () { _ctrl.clear(); setState(() => _query = ''); },
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: lots.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SearchLotCard(lot: lots[i]),
                  ),
                ),
        ),
      ]),
    );
  }

  Widget _chip(String value, String label) {
    final active = _filter == value;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _filter = value);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? AppColors.primary : AppColors.border, width: 1.5),
        ),
        child: Text(label, style: TextStyle(
          fontSize: 12, fontWeight: active ? FontWeight.w600 : FontWeight.w500,
          color: active ? AppColors.primary : AppColors.text2,
        )),
      ),
    );
  }
}

class _SearchLotCard extends StatelessWidget {
  final ParkingLot lot;
  const _SearchLotCard({required this.lot});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isFav = state.isFav(lot.id);
    return AppCard(
      onTap: () {
        state.setCurrentLot(lot);
        Navigator.push(context, MaterialPageRoute(builder: (_) => LotDetailScreen(lot: lot)));
      },
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Hero(
            tag: 'lot-image-${lot.id}',
            child: Container(
              width: 100,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                image: DecorationImage(
                  image: NetworkImage(lot.imageUrl ?? 'https://via.placeholder.com/400x200?text=Parking+Lot'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text(lot.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  GestureDetector(
                    onTap: () { state.toggleFav(lot.id); },
                    child: Icon(isFav ? Icons.favorite : Icons.favorite_border, size: 18, color: isFav ? AppColors.danger : AppColors.text3),
                  ),
                ]),
                const SizedBox(height: 4),
                Text('${lot.city} · ${lot.distance} km', style: const TextStyle(fontSize: 11, color: AppColors.text2)),
                const Spacer(),
                Row(children: [
                  StarRating(rating: lot.rating, size: 12),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.directions_outlined, size: 20, color: AppColors.primary),
                    onPressed: () => MapService.openNavigation(lot.lat, lot.lng),
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  Text('₹${lot.rate}/hr', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primary)),
                ]),
                const SizedBox(height: 4),
                if (lot.isFull) AppBadge.danger('Full')
                else AppBadge.success('${lot.availableSlots} free'),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
