import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../services/map_service.dart';
import 'booking_confirmed_screen.dart';

class LotDetailScreen extends StatefulWidget {
  final ParkingLot lot;
  const LotDetailScreen({super.key, required this.lot});
  @override
  State<LotDetailScreen> createState() => _LotDetailScreenState();
}

class _LotDetailScreenState extends State<LotDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final lot = state.lots.firstWhere((l) => l.id == widget.lot.id, orElse: () => widget.lot);
    _tab = TabController(length: 3, vsync: this);
    _tab.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    // Always read the freshest lot data from state so changes (bookings, rate edits) reflect live
    final lot = state.lots.firstWhere((l) => l.id == widget.lot.id, orElse: () => widget.lot);
    final isFav = state.isFav(lot.id);
    final reviews = state.reviewsForLot(lot.id);

    return Scaffold(
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            // Hero Header Image & Title
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Hero(
                  tag: 'lot-name-${lot.id}',
                  child: Material(
                    color: Colors.transparent,
                    child: Text(lot.name, style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
                background: Hero(
                  tag: 'lot-image-${lot.id}',
                  child: Image.network(
                    lot.imageUrl ?? 'https://via.placeholder.com/800x400?text=Parking+Lot',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              actions: [
                _DirectionButton(onPressed: () => MapService.openNavigation(lot.lat, lot.lng)),
                IconButton(
                  icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? AppColors.danger : Colors.white),
                  onPressed: () => state.toggleFav(lot.id),
                ),
              ],
              iconTheme: const IconThemeData(color: Colors.white),
            ),

            // TabBar pinned
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tab,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.text2,
                  indicatorColor: AppColors.primary,
                  tabs: const [Tab(text: 'Details'), Tab(text: 'Slots'), Tab(text: 'Reviews')],
                ),
              ),
            ),

            // Body content
            SliverFillRemaining(
              child: TabBarView(controller: _tab, children: [
                _DetailsTab(lot: lot),
                _SlotsTab(lot: lot),
                _ReviewsTab(reviews: reviews, lot: lot),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: lot.isFull || _tab.index == 2 ? null : Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        child: ElevatedButton(
          onPressed: _tab.index == 0
            ? () => _tab.animateTo(1)
            : (state.selectedSlot != null && state.selectedSlot!.isNotEmpty
                ? () => _showBookingSheet(context)
                : null),
          style: ElevatedButton.styleFrom(
            backgroundColor: (_tab.index == 0 || (state.selectedSlot != null && state.selectedSlot!.isNotEmpty))
                ? AppColors.primary
                : AppColors.text3,
          ),
          child: Text(_tab.index == 0
            ? 'Select slot to book'
            : (state.selectedSlot != null && state.selectedSlot!.isNotEmpty
                ? 'Book slot ${state.selectedSlot}'
                : 'Please select a slot')),
        ),
      ),
    );
  }

  void _showBookingSheet(BuildContext context) {
    final state = context.read<AppState>();
    final lot = state.lots.firstWhere((l) => l.id == widget.lot.id, orElse: () => widget.lot);
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => BookingSheet(lot: lot, slots: lot.slots, tabController: _tab),
    );
  }
}

void _showAddVehicleDialog(BuildContext context, AppState state) {
  final ctrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Add Vehicle'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: ctrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'e.g. KL 05 CM 7890',
                labelText: 'Vehicle Number',
                helperText: 'Format: AA 00 AA 0000',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Please enter number';
                // Regex for standard Indian license plate format
                final regex = RegExp(r'^[A-Z]{2}\s[0-9]{2}\s[A-Z]{1,2}\s[0-9]{4}$');
                if (!regex.hasMatch(v.trim().toUpperCase())) {
                  return 'Invalid format. Use KL 05 CM 7890';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              state.addVehicle(ctrl.text.trim().toUpperCase());
              Navigator.pop(ctx);
            }
          },
          style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
          child: const Text('Add'),
        ),
      ],
    ),
  );
}

class _DetailsTab extends StatelessWidget {
  final ParkingLot lot;
  const _DetailsTab({required this.lot});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return ListView(padding: const EdgeInsets.all(16), children: [
      // Availability card
      AppCard(child: Column(children: [
        Row(children: [
          const Text('Availability', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const Spacer(),
          if (lot.isFull) AppBadge.danger('Full')
          else if (lot.almostFull) AppBadge.warning('Almost full')
          else AppBadge.success('${lot.availableSlots} slots free'),
        ]),
        const SizedBox(height: 10),
        AppProgressBar(
          value: lot.occupancyPct,
          color: lot.isFull ? AppColors.danger : lot.almostFull ? AppColors.warning : AppColors.primary,
        ),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${lot.availableSlots} available', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
          Text('${lot.totalSlots} total', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
        ]),
      ])),
      const SizedBox(height: 12),

      // Navigation Action Card
      AppCard(
        onTap: () => MapService.openNavigation(lot.lat, lot.lng),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.navigation_outlined, color: AppColors.success, size: 20),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Get Directions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            Text('Open in Google Maps for navigation', style: TextStyle(fontSize: 12, color: AppColors.text2)),
          ])),
          const Icon(Icons.chevron_right, color: AppColors.text3),
        ]),
      ),
      const SizedBox(height: 12),

      // Info card
      AppCard(child: Column(children: [
        InfoRow(label: 'Address', value: Flexible(child: Text(lot.address, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500), textAlign: TextAlign.right))),
        InfoRow(label: 'Hours', value: Text(lot.hours, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
        InfoRow(label: 'Entry method', value: Text(lot.entryMethod, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
        InfoRow(label: 'Security', value: Text(lot.security, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
        InfoRow(label: 'Hourly rate', value: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('₹${state.currentHourlyRate}/hr', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
          if (state.isPeakHour)
            const Text('Peak Pricing Active', style: TextStyle(fontSize: 10, color: AppColors.secondary, fontWeight: FontWeight.w600)),
        ])),
        InfoRow(label: 'Daily max', value: Text('₹${lot.dayRate}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)), isLast: true),
      ])),
      const SizedBox(height: 12),

      // Amenities
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Amenities', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8,
          children: lot.amenities.map((a) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(20)),
            child: Text(a, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text1)),
          )).toList(),
        ),
      ])),
      const SizedBox(height: 12),

      // Rating summary
      AppCard(child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lot.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800)),
          StarRating(rating: lot.rating, size: 18),
          const SizedBox(height: 4),
          const Text('Overall rating', style: TextStyle(fontSize: 11, color: AppColors.text2)),
        ]),
      ])),
    ]);
  }
}

class _SlotsTab extends StatefulWidget {
  final ParkingLot lot;
  const _SlotsTab({required this.lot});
  @override
  State<_SlotsTab> createState() => _SlotsTabState();
}

class _SlotsTabState extends State<_SlotsTab> with SingleTickerProviderStateMixin {
  late TabController _floorTab;

  @override
  void initState() {
    super.initState();
    _floorTab = TabController(length: widget.lot.floors, vsync: this);
  }

  @override
  void dispose() { _floorTab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final selected = state.selectedSlot;

    return Column(children: [
      if (widget.lot.floors > 1)
        TabBar(
          controller: _floorTab,
          isScrollable: true,
          labelColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: List.generate(widget.lot.floors, (i) => Tab(text: 'Floor ${String.fromCharCode(65 + i)}')),
        ),
      // Legend
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(children: [
          _legend('Available', AppColors.successLight, AppColors.success),
          const SizedBox(width: 12),
          _legend('Occupied', AppColors.dangerLight, AppColors.danger),
          const SizedBox(width: 12),
          _legend('Reserved', AppColors.warningLight, AppColors.warning),
          const SizedBox(width: 12),
          _legend('Maint.', AppColors.background, AppColors.text3),
        ]),
      ),
      Expanded(
        child: TabBarView(
          controller: _floorTab,
          children: List.generate(widget.lot.floors, (fIdx) {
            final floorChar = String.fromCharCode(65 + fIdx);
            final slots = widget.lot.slots.where((s) => s.id.startsWith(floorChar)).toList();
            
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 1.2, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemCount: slots.length,
              itemBuilder: (_, i) {
                final slot = slots[i];
                final isSelected = slot.id == selected;
                final canSelect = slot.status == SlotStatus.available;
                Color bg, border, textColor;
                if (isSelected) { bg = AppColors.primary; border = AppColors.primaryDark; textColor = Colors.white; }
                else if (slot.status == SlotStatus.available) { bg = AppColors.successLight; border = AppColors.success; textColor = AppColors.success; }
                else if (slot.status == SlotStatus.occupied) { bg = AppColors.dangerLight; border = AppColors.danger; textColor = AppColors.danger; }
                else if (slot.status == SlotStatus.reserved) { bg = AppColors.warningLight; border = AppColors.warning; textColor = AppColors.warning; }
                else { bg = AppColors.background; border = AppColors.text3; textColor = AppColors.text3; }

                return GestureDetector(
                  onTap: canSelect ? () {
                    HapticFeedback.lightImpact();
                    state.selectSlot(isSelected ? '' : slot.id);
                  } : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(slot.type == 'car' ? Icons.directions_car : Icons.directions_bike, size: 14, color: textColor),
                        const SizedBox(height: 2),
                        Text(slot.id, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: textColor)),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ),
    ]);
  }

  Widget _legend(String label, Color bg, Color color) {
    return Row(children: [
      Container(width: 14, height: 14, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(3), border: Border.all(color: color))),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.text2)),
    ]);
  }
}

class _DirectionButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _DirectionButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: IconButton(
        tooltip: 'Get Directions',
        icon: const Icon(Icons.directions_outlined, color: Colors.white, size: 20),
        onPressed: onPressed,
        constraints: const BoxConstraints(),
        padding: const EdgeInsets.all(8),
      ),
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final List<Review> reviews;
  final ParkingLot lot;
  const _ReviewsTab({required this.reviews, required this.lot});

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      ...reviews.map((r) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(radius: 16, backgroundColor: AppColors.primaryLight,
              child: Text(r.userInitials, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.userName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Text('${r.date.day} ${['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][r.date.month]}',
                style: const TextStyle(fontSize: 11, color: AppColors.text2)),
            ])),
            StarRating(rating: r.stars.toDouble()),
          ]),
          const SizedBox(height: 8),
          Text(r.comment, style: const TextStyle(fontSize: 13, color: AppColors.text1, height: 1.4)),
          if (r.adminReply != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('🏢 ', style: TextStyle(fontSize: 12)),
                Expanded(child: Text(r.adminReply!, style: const TextStyle(fontSize: 12, color: AppColors.primaryDark))),
              ]),
            ),
          ],
        ])),
      )),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: () => _showRateSheet(context),
        child: const Text('Write a review'),
      ),
    ]);
  }

  void _showRateSheet(BuildContext context) {
    int stars = 0;
    final commentCtrl = TextEditingController();
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20,12,20,32), child: Column(children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Rate your experience', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => GestureDetector(
            onTap: () => setS(() => stars = i + 1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(i < stars ? Icons.star : Icons.star_border, size: 40, color: const Color(0xFFFFB800)),
            ),
          ))),
          const SizedBox(height: 16),
          TextField(controller: commentCtrl, maxLines: 3,
            decoration: const InputDecoration(hintText: 'How was the parking experience?')),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () {
              if (stars == 0) { showAppToast(context, 'Please select a rating'); return; }
              context.read<AppState>().addReview(Review(
                lotId: lot.id, userName: context.read<AppState>().user?.name ?? 'You',
                userInitials: context.read<AppState>().user?.initials ?? 'U',
                stars: stars, comment: commentCtrl.text.isEmpty ? 'No comment.' : commentCtrl.text,
                date: DateTime.now(),
              ));
              Navigator.pop(ctx);
              showAppToast(context, 'Review submitted!');
            },
            child: const Text('Submit review'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ])),
      )),
    );
  }
}

// ── Silver Header Delegate ──
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);
  final TabBar _tabBar;
  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: Theme.of(context).cardColor, child: _tabBar);
  }
  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}

// ── Booking Sheet ──
class BookingSheet extends StatefulWidget {
  final ParkingLot lot;
  final List<SlotInfo> slots;
  final TabController tabController;
  const BookingSheet({super.key, required this.lot, required this.slots, required this.tabController});
  @override
  State<BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<BookingSheet> {
  int _step = 0; // 0 = configure, 1 = payment

  @override
  Widget build(BuildContext context) {
    return _step == 0 ? _configureStep() : _paymentStep();
  }

  Widget _configureStep() {
    final state = context.watch<AppState>();
    final durations = [1, 2, 3, 4, 6, 8, 12, 24];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        Text(widget.lot.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        Text(widget.lot.address, style: const TextStyle(fontSize: 13, color: AppColors.text2)),
        const SizedBox(height: 20),

        // Slot
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Selected slot', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text2)),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close sheet
              widget.tabController.animateTo(1); // Switch to Slots tab
            },
            child: const Text('Change slot', style: TextStyle(fontSize: 12))
          ),
        ]),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
          child: Row(children: [
            const Icon(Icons.local_parking, color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            Text(
              state.selectedSlot?.isNotEmpty == true ? state.selectedSlot! : 'Auto-assigned',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ]),
        ),
        const SizedBox(height: 16),

        // Duration
        const Text('Duration', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text2)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8,
          children: durations.map((d) {
            final selected = state.selectedDuration == d;
            return GestureDetector(
              onTap: () => state.setDuration(d),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                ),
                child: Text('${d}h', style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.text1,
                )),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Vehicle
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Vehicle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text2)),
          TextButton.icon(
            onPressed: () => _showAddVehicleDialog(context, state),
            icon: const Icon(Icons.add, size: 14),
            label: const Text('Add new', style: TextStyle(fontSize: 11)),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 30)),
          ),
        ]),
        const SizedBox(height: 4),
        if (state.user?.vehicles.isNotEmpty == true)
          ...state.user!.vehicles.map((v) {
            final isSelected = state.selectedVehicle == v;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () => state.selectVehicle(v),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryLight : AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 2 : 1)
                  ),
                  child: Row(children: [
                    Icon(Icons.directions_car, size: 16, color: isSelected ? AppColors.primary : AppColors.text2),
                    const SizedBox(width: 8),
                    LicensePlate(text: v),
                    const Spacer(),
                    if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary, size: 18),
                    if (!isSelected) IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                      onPressed: () => state.removeVehicle(v),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ]),
                ),
              ),
            );
          })
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.dangerLight, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.danger.withOpacity(0.3))),
            child: Row(children: [
              const Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.danger),
              const SizedBox(width: 8),
              const Expanded(child: Text('No vehicle added. Go to Profile → Add vehicle before booking.', style: TextStyle(fontSize: 12, color: AppColors.danger))),
            ]),
          ),
        const SizedBox(height: 16),
        // Promo code
        const Divider(color: AppColors.border),
        const SizedBox(height: 12),
        _PromoRow(),
        const Divider(color: AppColors.border),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Total', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('₹${state.bookingCost}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.success)),
            if (state.promoDiscount > 0)
              Text('₹${state.bookingCostBase} − ₹${state.promoDiscount} promo', style: const TextStyle(fontSize: 11, color: AppColors.success)),
          ]),
        ]),
        const SizedBox(height: 4),
        Text('₹${widget.lot.rate}/hr × ${state.selectedDuration}h', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: state.selectedSlot?.isNotEmpty == true
            ? () => setState(() => _step = 1)
            : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: state.selectedSlot?.isNotEmpty == true ? AppColors.primary : AppColors.text3,
          ),
          child: Text(state.selectedSlot?.isNotEmpty == true ? 'Continue to payment' : 'Please select a slot first'),
        ),
      ]),
    );
  }

  Widget _paymentStep() {
    final state = context.watch<AppState>();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => _step = 0)),
          const Text('Select payment method', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 16),
        ...List.generate(payMethods.length, (i) {
          final m = payMethods[i];
          final selected = state.selectedPayMethod == i;
          return GestureDetector(
            onTap: () => state.setPayMethod(i),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected ? AppColors.primaryLight : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 2 : 1),
              ),
              child: Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                  child: Center(child: Text(m['char'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m['label'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  Text(m['sub'] as String, style: const TextStyle(fontSize: 12, color: AppColors.text2)),
                ])),
                if (selected) const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
              ]),
            ),
          );
        }),
        const SizedBox(height: 12),
        const Divider(color: AppColors.border),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Total amount', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          Text('₹${state.bookingCost}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.success)),
        ]),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () async {
            HapticFeedback.mediumImpact();
            final booking = await state.confirmBooking();
            if (context.mounted) {
              Navigator.pop(context); // close sheet
              Navigator.push(context, MaterialPageRoute(builder: (_) => BookingConfirmedScreen(booking: booking)));
            }
          },
          child: Text('Pay ₹${state.bookingCost} securely'),
        ),
        const SizedBox(height: 8),
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.lock_outline, size: 12, color: AppColors.text3),
          SizedBox(width: 4),
          Text('256-bit SSL · PCI-DSS compliant', style: TextStyle(fontSize: 11, color: AppColors.text3)),
        ]),
      ]),
    );
  }
}

// ── Promo Code Widget ──
class _PromoRow extends StatefulWidget {
  const _PromoRow();
  @override
  State<_PromoRow> createState() => _PromoRowState();
}

class _PromoRowState extends State<_PromoRow> {
  final _ctrl = TextEditingController();
  String? _err;

  final _validPromos = {
    'FIRST50': 50,
    'FLAT30': 30,
    'WEEKEND20': 20,
    'SAVE10': 10,
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final applied = state.appliedPromo;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Promo code', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text2)),
      const SizedBox(height: 6),
      if (applied != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.success)),
          child: Row(children: [
            const Icon(Icons.check_circle, size: 16, color: AppColors.success),
            const SizedBox(width: 8),
            Text('$applied applied — ₹${state.promoDiscount} off!', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.success)),
            const Spacer(),
            GestureDetector(onTap: () => state.removePromo(), child: const Icon(Icons.close, size: 16, color: AppColors.success)),
          ]),
        )
      else
        Row(children: [
          Expanded(child: TextField(
            controller: _ctrl,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'Enter promo code',
              errorText: _err,
            ),
          )),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              final code = _ctrl.text.trim().toUpperCase();
              if (_validPromos.containsKey(code)) {
                state.applyPromo(code, _validPromos[code]!);
                setState(() => _err = null);
                _ctrl.clear();
              } else {
                setState(() => _err = 'Invalid promo code');
              }
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(80, 46),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              textStyle: const TextStyle(fontSize: 13),
            ),
            child: const Text('Apply'),
          ),
        ]),
    ]);
  }
}
