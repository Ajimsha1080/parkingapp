import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'lot_detail_screen.dart';
import 'main_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user!;
    final nearby = state.lots.where((l) => l.active).toList()
      ..sort((a, b) => a.distance.compareTo(b.distance));
    final activeBook = state.activeBookings;

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
            child: const Center(child: Text('P', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800))),
          ),
          const SizedBox(width: 8),
          const Text('ParkEase'),
        ]),
        titleSpacing: 16,
        actions: [
          IconButton(
            icon: Icon(Theme.of(context).brightness == Brightness.dark ? Icons.light_mode : Icons.dark_mode_outlined),
            onPressed: () => showAppToast(context, 'Theme follows system settings'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => showAppToast(context, 'No new notifications'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: Text(user.initials, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      body: state.isLoading
        ? ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 4,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, __) => const LotCardSkeleton(),
          )
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Greeting
              Text('Hello, ${user.name.split(' ').first}! 👋',
                style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Find and book parking near you', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 20),

              // Enterprise Ad Carousel
              _AdCarousel(ads: state.ads),
              const SizedBox(height: 20),

              // Search bar
              GestureDetector(
                onTap: () => MainShell.switchTab(1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Row(children: [
                    Icon(Icons.search, color: Theme.of(context).hintColor, size: 20),
                    const SizedBox(width: 10),
                    Text('Search parking lots…', style: TextStyle(fontSize: 14, color: Theme.of(context).hintColor)),
                  ]),
                ),
              ),
              const SizedBox(height: 20),

              // Stats row
              Row(children: [
                Expanded(child: _StatCard(value: '${state.lots.fold(0, (a, l) => a + l.availableSlots)}', label: 'Slots available', color: AppColors.success)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(value: '${state.lots.length}', label: 'Parking lots', color: AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(value: state.lots.isEmpty ? '—' : '₹${state.lots.map((l) => l.rate).reduce((a, b) => a < b ? a : b)}', label: 'From /hr', color: AppColors.warning)),
              ]),
              const SizedBox(height: 24),

              // Active booking banner
              if (activeBook.isNotEmpty) ...[
                _ActiveBookingBanner(booking: activeBook.first),
                const SizedBox(height: 24),
              ],

              // Nearby lots
              const SectionHeader(text: 'Nearby lots'),
              if (nearby.isEmpty)
                const AppEmptyState(
                  icon: Icons.location_off_outlined,
                  title: 'No lots nearby',
                  subtitle: 'We couldn\'t find any active parking lots in your area right now.',
                )
              else
                ...nearby.map((lot) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _LotCard(lot: lot),
                )),
            ],
          ),
    );
  }
}

class _AdCarousel extends StatefulWidget {
  final List<HomeAd> ads;
  const _AdCarousel({required this.ads});

  @override
  State<_AdCarousel> createState() => _AdCarouselState();
}

class _AdCarouselState extends State<_AdCarousel> {
  final _controller = PageController(viewportFraction: 0.94);
  int _currentPage = 0;
  late var _timer;

  @override
  void initState() {
    super.initState();
    _timer = Stream.periodic(const Duration(seconds: 4)).listen((_) {
      if (widget.ads.length > 1) {
        _currentPage = (_currentPage + 1) % widget.ads.length;
        _controller.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('http') || kIsWeb) return NetworkImage(path);
    return FileImage(File(path));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.ads.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 200, 
      child: PageView.builder(
        itemCount: widget.ads.length,
        controller: _controller,
        onPageChanged: (i) => _currentPage = i,
        itemBuilder: (context, index) {
          final ad = widget.ads[index];
          return Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: ad.imageUrl != null 
                ? DecorationImage(
                    image: _getImageProvider(ad.imageUrl!),
                    fit: BoxFit.cover,
                  ) 
                : null,
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                ),
              ),
              child: Stack(children: [
                if (ad.brandLogoUrl != null)
                  Positioned(
                    top: 16, left: 16,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)]),
                      child: Image(image: _getImageProvider(ad.brandLogoUrl!), height: 20),
                    ),
                  ),
                Positioned(
                  top: 16, right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(6)),
                    child: const Text('SPONSORED', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
                    Text(ad.brandName.toUpperCase(), style: const TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                    const SizedBox(height: 4),
                    Text(ad.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    Text(ad.subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                  ]),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatCard({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.labelLarge),
      ]),
    );
  }
}

class _ActiveBookingBanner extends StatelessWidget {
  final booking;
  const _ActiveBookingBanner({required this.booking});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(20)),
            child: Row(children: const [
              Icon(Icons.circle, size: 7, color: AppColors.success),
              SizedBox(width: 5),
              Text('Active booking', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success)),
            ]),
          ),
          const Spacer(),
          Text('#${booking.id}', style: const TextStyle(fontSize: 11, color: AppColors.text2, fontFamily: 'monospace')),
        ]),
        const SizedBox(height: 12),
        Text(booking.lotName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Row(children: [
          const Icon(Icons.local_parking, size: 14, color: AppColors.text2),
          const SizedBox(width: 4),
          Text('Slot ${booking.slot}', style: const TextStyle(fontSize: 13, color: AppColors.text2, fontFamily: 'monospace', fontWeight: FontWeight.w700)),
          const SizedBox(width: 12),
          LicensePlate(text: booking.vehicle),
        ]),
        const SizedBox(height: 12),
        SizedBox(
          height: 36,
          child: ElevatedButton(
            onPressed: () => showAppToast(context, 'Show QR at gate to exit'),
            child: const Text('Show entry QR'),
          ),
        ),
      ]),
    );
  }
}

class _LotCard extends StatelessWidget {
  final ParkingLot lot;
  const _LotCard({required this.lot});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return AppCard(
      onTap: () {
        state.setCurrentLot(lot);
        Navigator.push(context, MaterialPageRoute(builder: (_) => LotDetailScreen(lot: lot)));
      },
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Side Image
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
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text(lot.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 4),
                  if (lot.isFull) AppBadge.danger('Full')
                  else AppBadge.success('${lot.availableSlots} free'),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 12, color: AppColors.text2),
                  const SizedBox(width: 3),
                  Expanded(child: Text('${lot.distance} km · ${lot.city}', style: const TextStyle(fontSize: 11, color: AppColors.text2))),
                ]),
                const Spacer(),
                Row(children: [
                  StarRating(rating: lot.rating, size: 12),
                  const Spacer(),
                  Text('₹${lot.rate}/hr', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primary)),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
