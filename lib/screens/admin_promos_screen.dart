import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class _Promo {
  String code, desc, type;
  int value;
  int uses, maxUses;
  bool active;
  String expiry;
  _Promo({required this.code, required this.desc, required this.type, required this.value, required this.uses, required this.maxUses, required this.active, required this.expiry});
}

class AdminPromosScreen extends StatefulWidget {
  const AdminPromosScreen({super.key});
  @override
  State<AdminPromosScreen> createState() => _AdminPromosScreenState();
}

class _AdminPromosScreenState extends State<AdminPromosScreen> {
  final _promos = [
    _Promo(code: 'FIRST50', desc: 'First booking discount', type: 'percent', value: 50, uses: 34, maxUses: 100, active: true, expiry: '30 Apr 2026'),
    _Promo(code: 'FLAT30', desc: '₹30 flat off', type: 'flat', value: 30, uses: 12, maxUses: 50, active: true, expiry: '15 May 2026'),
    _Promo(code: 'WEEKEND20', desc: '20% off weekends', type: 'percent', value: 20, uses: 88, maxUses: 200, active: false, expiry: '1 Apr 2026'),
  ];

  void _showAddPromo() {
    final codeCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final valueCtrl = TextEditingController();
    final maxCtrl = TextEditingController();
    String type = 'percent';

    showAppSheet(context, child: StatefulBuilder(builder: (ctx, setS) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 32), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        const Text('Create promo code', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        const Text('Promo code *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        TextField(controller: codeCtrl, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(hintText: 'e.g. SAVE30')),
        const SizedBox(height: 12),
        const Text('Description', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        TextField(controller: descCtrl, decoration: const InputDecoration(hintText: 'e.g. First booking discount')),
        const SizedBox(height: 12),
        const Text('Discount type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
        const SizedBox(height: 5),
        Row(children: [
          Expanded(child: GestureDetector(
            onTap: () => setS(() => type = 'percent'),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: type == 'percent' ? AppColors.primaryLight : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: type == 'percent' ? AppColors.primary : AppColors.border),
              ),
              child: Text('% Percentage', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: type == 'percent' ? AppColors.primary : AppColors.text2)),
            ),
          )),
          const SizedBox(width: 10),
          Expanded(child: GestureDetector(
            onTap: () => setS(() => type = 'flat'),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: type == 'flat' ? AppColors.primaryLight : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: type == 'flat' ? AppColors.primary : AppColors.border),
              ),
              child: Text('₹ Flat amount', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: type == 'flat' ? AppColors.primary : AppColors.text2)),
            ),
          )),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(type == 'percent' ? 'Discount %' : 'Amount (₹)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
            const SizedBox(height: 5),
            TextField(controller: valueCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(hintText: type == 'percent' ? '20' : '30')),
          ])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Max uses', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
            const SizedBox(height: 5),
            TextField(controller: maxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '100')),
          ])),
        ]),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            if (codeCtrl.text.trim().isEmpty) { showAppToast(context, 'Enter a promo code'); return; }
            setState(() => _promos.add(_Promo(
              code: codeCtrl.text.trim().toUpperCase(),
              desc: descCtrl.text.trim().isEmpty ? 'Promo' : descCtrl.text.trim(),
              type: type, value: int.tryParse(valueCtrl.text) ?? 10,
              uses: 0, maxUses: int.tryParse(maxCtrl.text) ?? 100,
              active: true, expiry: '31 Dec 2026',
            )));
            Navigator.pop(ctx);
            showAppToast(context, 'Promo code created!');
          },
          child: const Text('Create promo'),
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
        title: const Text('Promo Codes'),
        actions: [TextButton.icon(onPressed: _showAddPromo, icon: const Icon(Icons.add, size: 16), label: const Text('New'))],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _promos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final p = _promos[i];
          final usePct = p.maxUses > 0 ? p.uses / p.maxUses : 0.0;
          return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFEEEDFE), borderRadius: BorderRadius.circular(6)),
                child: Text(p.code, style: const TextStyle(fontFamily: 'monospace', fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF534AB7))),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: p.type == 'percent' ? AppColors.primaryLight : AppColors.successLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(p.type == 'percent' ? '${p.value}% off' : '₹${p.value} off',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.type == 'percent' ? AppColors.primary : AppColors.success)),
              ),
              const Spacer(),
              Switch(value: p.active, onChanged: (v) => setState(() => _promos[i].active = v), activeColor: AppColors.primary),
            ]),
            const SizedBox(height: 6),
            Text(p.desc, style: const TextStyle(fontSize: 13, color: AppColors.text2)),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.people_outline, size: 13, color: AppColors.text2),
              const SizedBox(width: 4),
              Text('${p.uses} / ${p.maxUses} uses', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
              const Spacer(),
              const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.text2),
              const SizedBox(width: 4),
              Text('Expires ${p.expiry}', style: const TextStyle(fontSize: 12, color: AppColors.text2)),
            ]),
            const SizedBox(height: 6),
            AppProgressBar(value: usePct, color: usePct > 0.9 ? AppColors.danger : AppColors.primary),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => showAppToast(context, 'Edit ${p.code}'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), textStyle: const TextStyle(fontSize: 12)),
                child: const Text('Edit'),
              )),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton(
                onPressed: () { setState(() => _promos.removeAt(i)); showAppToast(context, 'Promo deleted'); },
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), textStyle: const TextStyle(fontSize: 12), foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
                child: const Text('Delete'),
              )),
            ]),
          ]));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPromo, backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
