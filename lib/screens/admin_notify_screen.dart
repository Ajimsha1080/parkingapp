import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class _Notification {
  final String title, message, type, target, time;
  _Notification({required this.title, required this.message, required this.type, required this.target, required this.time});
}

class AdminNotifyScreen extends StatefulWidget {
  const AdminNotifyScreen({super.key});
  @override
  State<AdminNotifyScreen> createState() => _AdminNotifyScreenState();
}

class _AdminNotifyScreenState extends State<AdminNotifyScreen> {
  final _sent = [
    _Notification(title: 'Lot A Maintenance', message: 'City Center Lot A will be closed Sunday 10AM–4PM.', type: 'warn', target: 'All drivers', time: '2 hours ago'),
    _Notification(title: '20% Weekend Offer!', message: 'Book any slot this weekend and save 20% with code WEEKEND20.', type: 'promo', target: 'All drivers', time: 'Yesterday'),
  ];

  final _titleCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _type = 'info';
  String _target = 'All drivers';

  void _sendNotification() {
    if (_titleCtrl.text.trim().isEmpty || _msgCtrl.text.trim().isEmpty) {
      showAppToast(context, 'Please fill title and message');
      return;
    }
    setState(() {
      _sent.insert(0, _Notification(
        title: _titleCtrl.text.trim(), message: _msgCtrl.text.trim(),
        type: _type, target: _target, time: 'Just now',
      ));
      _titleCtrl.clear(); _msgCtrl.clear();
    });
    showAppToast(context, 'Notification sent!');
  }

  IconData _typeIcon(String t) {
    switch (t) {
      case 'warn': return Icons.warning_amber_outlined;
      case 'promo': return Icons.card_giftcard_outlined;
      case 'urgent': return Icons.campaign_outlined;
      default: return Icons.info_outline;
    }
  }

  Color _typeColor(String t) {
    switch (t) {
      case 'warn': return AppColors.warning;
      case 'promo': return const Color(0xFF534AB7);
      case 'urgent': return AppColors.danger;
      default: return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Notifications')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Compose card
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Compose notification', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          const Text('Title *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
          const SizedBox(height: 5),
          TextField(controller: _titleCtrl, decoration: const InputDecoration(hintText: 'e.g. Lot A closed tomorrow')),
          const SizedBox(height: 12),
          const Text('Message *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
          const SizedBox(height: 5),
          TextField(controller: _msgCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Enter the notification message…')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
              const SizedBox(height: 5),
              DropdownButtonFormField<String>(
                value: _type, decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                items: [
                  DropdownMenuItem(value: 'info', child: Row(children: [Icon(Icons.info_outline, size: 14, color: AppColors.primary), const SizedBox(width: 6), const Text('Info')])),
                  DropdownMenuItem(value: 'warn', child: Row(children: [Icon(Icons.warning_amber_outlined, size: 14, color: AppColors.warning), const SizedBox(width: 6), const Text('Warning')])),
                  DropdownMenuItem(value: 'promo', child: Row(children: [Icon(Icons.card_giftcard_outlined, size: 14, color: const Color(0xFF534AB7)), const SizedBox(width: 6), const Text('Promo')])),
                  DropdownMenuItem(value: 'urgent', child: Row(children: [Icon(Icons.campaign_outlined, size: 14, color: AppColors.danger), const SizedBox(width: 6), const Text('Urgent')])),
                ],
                onChanged: (v) => setState(() => _type = v!),
              ),
            ])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Target', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
              const SizedBox(height: 5),
              DropdownButtonFormField<String>(
                value: _target, decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                items: ['All drivers', 'Active booking holders', 'Specific lot visitors'].map((t) => DropdownMenuItem(value: t, child: Text(t, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) => setState(() => _target = v!),
              ),
            ])),
          ]),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _sendNotification,
            icon: const Icon(Icons.send, size: 16),
            label: const Text('Send notification'),
          ),
        ])),
        const SizedBox(height: 20),

        // Sent notifications
        const SectionHeader(text: 'Sent notifications'),
        ..._sent.map((n) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: _typeColor(n.type).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              child: Icon(_typeIcon(n.type), size: 18, color: _typeColor(n.type)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(n.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
                Text(n.time, style: const TextStyle(fontSize: 11, color: AppColors.text3)),
              ]),
              const SizedBox(height: 3),
              Text(n.message, style: const TextStyle(fontSize: 12, color: AppColors.text2, height: 1.4)),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.people_outline, size: 12, color: AppColors.text3),
                const SizedBox(width: 4),
                Text(n.target, style: const TextStyle(fontSize: 11, color: AppColors.text3)),
              ]),
            ])),
          ])),
        )),
      ]),
    );
  }
}
