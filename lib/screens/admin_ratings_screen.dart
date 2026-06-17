import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class AdminRatingsScreen extends StatelessWidget {
  const AdminRatingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final reviews = state.reviews;
    final needsReply = reviews.where((r) => r.adminReply == null).length;
    final avgRating = reviews.isEmpty ? 0.0 : reviews.map((r) => r.stars).reduce((a, b) => a + b) / reviews.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Ratings & Reviews')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Summary
        Row(children: [
          Expanded(child: MetricCard(value: avgRating.toStringAsFixed(1), label: 'Avg rating', valueColor: const Color(0xFFFFB800))),
          const SizedBox(width: 12),
          Expanded(child: MetricCard(value: '${reviews.length}', label: 'Total reviews', valueColor: AppColors.primary)),
          const SizedBox(width: 12),
          Expanded(child: MetricCard(value: '$needsReply', label: 'Need reply', valueColor: AppColors.danger)),
        ]),
        const SizedBox(height: 20),

        // Rating breakdown
        const SectionHeader(text: 'Rating breakdown'),
        AppCard(child: Column(children: List.generate(5, (i) {
          final stars = 5 - i;
          final count = reviews.where((r) => r.stars == stars).length;
          final pct = reviews.isEmpty ? 0.0 : count / reviews.length;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Text('$stars', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text2)),
              const Icon(Icons.star, size: 12, color: Color(0xFFFFB800)),
              const SizedBox(width: 8),
              Expanded(child: AppProgressBar(value: pct, color: const Color(0xFFFFB800))),
              const SizedBox(width: 8),
              SizedBox(width: 24, child: Text('$count', textAlign: TextAlign.end, style: const TextStyle(fontSize: 12, color: AppColors.text2))),
            ]),
          );
        }))),
        const SizedBox(height: 20),

        const SectionHeader(text: 'All reviews'),
        ...reviews.map((r) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(radius: 16, backgroundColor: AppColors.primaryLight,
                child: Text(r.userInitials, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary))),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.userName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(state.lots.firstWhere((l) => l.id == r.lotId, orElse: () => state.lots.isNotEmpty ? state.lots.first : ParkingLot(id:'',name:'Unknown lot',code:'',address:'',city:'',distance:0,totalSlots:0,availableSlots:0,rate:0,dayRate:0,rating:0,hours:'',amenities:[],entryMethod:'',security:'',active:false,lat:0,lng:0)).name,
                  style: const TextStyle(fontSize: 11, color: AppColors.text2)),
              ])),
              StarRating(rating: r.stars.toDouble()),
            ]),
            const SizedBox(height: 8),
            Text(r.comment, style: const TextStyle(fontSize: 13, height: 1.4)),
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
            const SizedBox(height: 10),
            Row(children: [
              if (r.adminReply == null)
                Expanded(child: ElevatedButton(
                  onPressed: () => _showReplySheet(context, r, state),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 32), textStyle: const TextStyle(fontSize: 12)),
                  child: const Text('Reply'),
                ))
              else
                Expanded(child: OutlinedButton(
                  onPressed: () => showAppToast(context, 'Reply already posted'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), textStyle: const TextStyle(fontSize: 12)),
                  child: const Text('Replied ✓'),
                )),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  final idx = state.reviews.indexOf(r);
                  state.deleteReview(idx);
                  showAppToast(context, 'Review deleted');
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 12),
                  foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger),
                  textStyle: const TextStyle(fontSize: 12),
                ),
                child: const Text('Delete'),
              ),
            ]),
          ])),
        )),
      ]),
    );
  }

  void _showReplySheet(BuildContext context, Review review, AppState state) {
    final ctrl = TextEditingController();
    showAppSheet(context, child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 32), child: Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        const Text('Reply to review', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('"${review.comment}"', style: const TextStyle(fontSize: 13, color: AppColors.text2, fontStyle: FontStyle.italic)),
        const SizedBox(height: 12),
        TextField(controller: ctrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Thank the driver, address concerns…')),
        const SizedBox(height: 14),
        ElevatedButton(
          onPressed: () {
            if (ctrl.text.trim().isEmpty) { showAppToast(context, 'Please enter a reply'); return; }
            review.adminReply = ctrl.text.trim();
            state.notifyListeners();
            Navigator.pop(context);
            showAppToast(context, 'Reply posted!');
          },
          child: const Text('Post reply'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      ])),
    ));
  }
}
