import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

// Seed admin users data
final adminUsers = [
  {'id':'u1','name':'Priya Nair','phone':'+91 94470 12345','email':'priya.nair@gmail.com','type':'driver','status':'active','vehicles':['KL 05 CM 7890'],'bookings':4},
  {'id':'u2','name':'Arjun Menon','phone':'+91 98000 12345','email':'arjun@example.com','type':'driver','status':'active','vehicles':['KL 01 AB 1234'],'bookings':2},
  {'id':'u3','name':'Mohammed Rafi','phone':'+91 94470 99999','email':'rafi@parkease.in','type':'owner','status':'active','vehicles':[],'bookings':0},
  {'id':'u4','name':'Sreelakshmi R','phone':'+91 98765 43210','email':'sree@example.com','type':'driver','status':'blocked','vehicles':['KL 07 CD 5678'],'bookings':1},
];

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  String _query = '';

  @override
  void initState() { super.initState(); _tab = TabController(length: 3, vsync: this); }
  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.text2,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'Drivers'), Tab(text: 'Lot Owners'), Tab(text: 'Blocked')],
        ),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(hintText: 'Search by name or phone…', prefixIcon: Icon(Icons.search, size: 18, color: AppColors.text3)),
          ),
        ),
        Expanded(child: TabBarView(controller: _tab, children: [
          _UserList(type: 'driver', query: _query),
          _UserList(type: 'owner', query: _query),
          _UserList(type: 'blocked', query: _query),
        ])),
      ]),
    );
  }
}

class _UserList extends StatelessWidget {
  final String type;
  final String query;
  const _UserList({required this.type, required this.query});

  @override
  Widget build(BuildContext context) {
    var users = adminUsers.where((u) {
      if (type == 'blocked') return u['status'] == 'blocked';
      if (type == 'owner') return u['type'] == 'owner' && u['status'] != 'blocked';
      return u['type'] == 'driver' && u['status'] != 'blocked';
    }).toList();

    if (query.isNotEmpty) {
      users = users.where((u) =>
        (u['name'] as String).toLowerCase().contains(query.toLowerCase()) ||
        (u['phone'] as String).contains(query)).toList();
    }

    if (users.isEmpty) return const Center(child: Text('No users found', style: TextStyle(color: AppColors.text2)));

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: users.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _UserCard(user: users[i]),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final name = user['name'] as String;
    final initials = name.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join();
    final isBlocked = user['status'] == 'blocked';
    final isOwner = user['type'] == 'owner';

    return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: isOwner ? AppColors.warningLight : AppColors.primaryLight,
          child: Text(initials, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isOwner ? AppColors.warning : AppColors.primary)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          Text(user['phone'] as String, style: const TextStyle(fontSize: 12, color: AppColors.text2)),
        ])),
        if (isBlocked) AppBadge.danger('Blocked')
        else if (isOwner) AppBadge.warning('Lot Owner')
        else AppBadge.success('Driver'),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        const Icon(Icons.directions_car_outlined, size: 13, color: AppColors.text2),
        const SizedBox(width: 4),
        Text('${(user['vehicles'] as List).length} vehicle(s)', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
        const SizedBox(width: 12),
        const Icon(Icons.receipt_long_outlined, size: 13, color: AppColors.text2),
        const SizedBox(width: 4),
        Text('${user['bookings']} booking(s)', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: OutlinedButton(
          onPressed: () => showAppToast(context, 'Viewing ${name}\'s details'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 10), textStyle: const TextStyle(fontSize: 12)),
          child: const Text('View details'),
        )),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton(
          onPressed: () => showAppToast(context, isBlocked ? '${name} unblocked' : '${name} blocked'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 10),
            textStyle: const TextStyle(fontSize: 12),
            foregroundColor: isBlocked ? AppColors.success : AppColors.danger,
            side: BorderSide(color: isBlocked ? AppColors.success : AppColors.danger),
          ),
          child: Text(isBlocked ? 'Unblock' : 'Block'),
        )),
      ]),
    ]));
  }
}
