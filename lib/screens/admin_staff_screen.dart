import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

final _staffList = [
  {'name': 'Rajan Kumar', 'phone': '+91 94470 11111', 'role': 'Slot Manager', 'lot': 'City Center Lot A', 'status': 'active'},
  {'name': 'Divya S', 'phone': '+91 94470 22222', 'role': 'Lot Supervisor', 'lot': 'Railway Station Parking', 'status': 'active'},
  {'name': 'Sanjay P', 'phone': '+91 94470 33333', 'role': 'Security', 'lot': 'Beach Road Parking', 'status': 'inactive'},
];

class AdminStaffScreen extends StatefulWidget {
  const AdminStaffScreen({super.key});
  @override
  State<AdminStaffScreen> createState() => _AdminStaffScreenState();
}

class _AdminStaffScreenState extends State<AdminStaffScreen> {
  final _staff = List<Map<String, String>>.from(_staffList.map((e) => Map<String, String>.from(e)));

  void _showAddStaff() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String role = 'Slot Manager';
    String lot = 'City Center Lot A';

    showAppSheet(context, child: StatefulBuilder(builder: (ctx, setS) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 32), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        const Text('Add staff member', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const Text('Staff can log in as Slot Manager', style: TextStyle(fontSize: 13, color: AppColors.text2)),
        const SizedBox(height: 16),
        const Text('Full name *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'e.g. Rajan Kumar')),
        const SizedBox(height: 12),
        const Text('Phone *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: '+91 9xxxx xxxxx')),
        const SizedBox(height: 12),
        const Text('Role', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          value: role, decoration: const InputDecoration(),
          items: ['Slot Manager', 'Lot Supervisor', 'Security'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
          onChanged: (v) => setS(() => role = v!),
        ),
        const SizedBox(height: 12),
        const Text('Assigned lot', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          value: lot, decoration: const InputDecoration(),
          items: ['City Center Lot A', 'Railway Station Parking', 'Beach Road Parking', 'Market Complex']
              .map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
          onChanged: (v) => setS(() => lot = v!),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            if (nameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
              showAppToast(context, 'Please fill required fields'); return;
            }
            setState(() => _staff.add({'name': nameCtrl.text.trim(), 'phone': phoneCtrl.text.trim(), 'role': role, 'lot': lot, 'status': 'active'}));
            Navigator.pop(ctx);
            showAppToast(context, 'Staff member added!');
          },
          child: const Text('Add staff member'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
      ])),
    )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff'),
        actions: [
          TextButton.icon(
            onPressed: _showAddStaff,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Add'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _staff.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final s = _staff[i];
          final initials = (s['name'] ?? '').split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join();
          final isActive = s['status'] == 'active';
          return AppCard(child: Row(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primaryLight,
              child: Text(initials, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(s['name'] ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.successLight : AppColors.background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(isActive ? 'Active' : 'Inactive', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isActive ? AppColors.success : AppColors.text2)),
                ),
              ]),
              const SizedBox(height: 2),
              Text(s['role'] ?? '', style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500)),
              Text('${s['lot']} · ${s['phone']}', style: const TextStyle(fontSize: 11, color: AppColors.text2)),
            ])),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'toggle') {
                  setState(() => _staff[i] = {...s, 'status': isActive ? 'inactive' : 'active'});
                  showAppToast(context, isActive ? '${s['name']} deactivated' : '${s['name']} activated');
                } else if (v == 'remove') {
                  setState(() => _staff.removeAt(i));
                  showAppToast(context, 'Staff removed');
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'toggle', child: Text(isActive ? 'Deactivate' : 'Activate')),
                const PopupMenuItem(value: 'remove', child: Text('Remove', style: TextStyle(color: AppColors.danger))),
              ],
            ),
          ]));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddStaff,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
