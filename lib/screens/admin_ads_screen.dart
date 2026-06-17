import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class AdminAdsScreen extends StatefulWidget {
  const AdminAdsScreen({super.key});

  @override
  State<AdminAdsScreen> createState() => _AdminAdsScreenState();
}

class _AdminAdsScreenState extends State<AdminAdsScreen> {
  final ImagePicker _picker = ImagePicker();
  String? _localImagePath;
  String? _localLogoPath;

  Future<void> _pickImage(bool isLogo, StateSetter setS) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setS(() {
        if (isLogo) _localLogoPath = image.path;
        else _localImagePath = image.path;
      });
    }
  }

  void _showAddAd({HomeAd? existingAd}) {
    final brandCtrl = TextEditingController(text: existingAd?.brandName);
    final titleCtrl = TextEditingController(text: existingAd?.title);
    final subCtrl = TextEditingController(text: existingAd?.subtitle);
    final imgUrlCtrl = TextEditingController(text: existingAd?.imageUrl?.startsWith('http') == true ? existingAd?.imageUrl : '');
    final logoUrlCtrl = TextEditingController(text: existingAd?.brandLogoUrl?.startsWith('http') == true ? existingAd?.brandLogoUrl : '');
    
    _localImagePath = (existingAd?.imageUrl?.startsWith('http') == false) ? existingAd?.imageUrl : null;
    _localLogoPath = (existingAd?.brandLogoUrl?.startsWith('http') == false) ? existingAd?.brandLogoUrl : null;
    
    String type = existingAd?.type ?? 'banner';

    showAppSheet(context, child: StatefulBuilder(builder: (ctx, setS) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 32), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        Text(existingAd == null ? 'Create Brand Placement' : 'Edit Brand Placement', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        
        _label('Ad Placement Type'),
        Row(children: [
          _typeChip('banner', 'Main Banner', type, (v) => setS(() => type = v)),
          const SizedBox(width: 8),
          _typeChip('strip', 'Small Strip', type, (v) => setS(() => type = v)),
        ]),
        const SizedBox(height: 12),

        _label('1. Brand Name (e.g. Shell, Maruti Suzuki)'),
        TextField(controller: brandCtrl, decoration: const InputDecoration(hintText: 'Display name of the company')),
        const SizedBox(height: 12),

        _label('2. Main Headline (The big text users see)'),
        TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'e.g. 50% Off First Parking')),
        const SizedBox(height: 12),

        _label('3. Description / Call to Action'),
        TextField(controller: subCtrl, decoration: const InputDecoration(hintText: 'Small text explaining the deal')),
        const SizedBox(height: 12),

        _label('4. Main Background (Image or Video Link)'),
        Row(children: [
          Expanded(child: TextField(controller: imgUrlCtrl, decoration: const InputDecoration(hintText: 'Paste Image or .mp4 URL link...'))),
          const SizedBox(width: 8),
          const Text('OR'),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => _pickImage(false, setS),
            icon: Icon(Icons.video_collection_outlined, color: _localImagePath != null ? AppColors.success : AppColors.primary),
          ),
        ]),
        const Text('Enterprise tip: Video ads increase click-rates by 40%.', style: TextStyle(fontSize: 10, color: AppColors.text3)),
        if (_localImagePath != null) Text('File picked: ${_localImagePath!.split('/').last}', style: const TextStyle(fontSize: 10, color: AppColors.success)),
        const SizedBox(height: 12),

        _label('5. Brand Logo (Shows in corner)'),
        Row(children: [
          Expanded(child: TextField(controller: logoUrlCtrl, decoration: const InputDecoration(hintText: 'Paste PNG logo link...'))),
          const SizedBox(width: 8),
          const Text('OR'),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => _pickImage(true, setS),
            icon: Icon(Icons.insert_emoticon, color: _localLogoPath != null ? AppColors.success : AppColors.primary),
          ),
        ]),
        const SizedBox(height: 24),

        ElevatedButton(
          onPressed: () {
            if (titleCtrl.text.isEmpty || brandCtrl.text.isEmpty) { showAppToast(context, 'Fill Brand and Title'); return; }
            
            final String finalImg = _localImagePath ?? imgUrlCtrl.text.trim();
            final String? finalLogo = _localLogoPath ?? (logoUrlCtrl.text.isNotEmpty ? logoUrlCtrl.text.trim() : null);

            final updatedAd = HomeAd(
              id: existingAd?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
              brandName: brandCtrl.text.trim(),
              title: titleCtrl.text.trim(),
              subtitle: subCtrl.text.trim(),
              imageUrl: finalImg.isEmpty ? null : finalImg,
              brandLogoUrl: finalLogo,
              colors: existingAd?.colors ?? [AppColors.primary, AppColors.primaryDark],
              type: type,
            );
            
            if (existingAd == null) {
              context.read<AppState>().addAd(updatedAd);
              showAppToast(context, 'Banner Published Live!');
            } else {
              context.read<AppState>().updateAd(updatedAd);
              showAppToast(context, 'Banner Updated!');
            }
            
            Navigator.pop(ctx);
          },
          child: Text(existingAd == null ? 'Publish Placement' : 'Update Placement'),
        ),
      ])),
    )));
  }

  Widget _typeChip(String val, String label, String current, Function(String) onSet) {
    final active = val == current;
    return GestureDetector(
      onTap: () => onSet(val),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? AppColors.primary : AppColors.border),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.text2)),
      ),
    );
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text2)));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Ads')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: state.ads.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final ad = state.ads[i];
          return AppCard(child: Column(children: [
            Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(gradient: LinearGradient(colors: ad.colors), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.rocket_launch, color: Colors.white, size: 20)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(ad.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text(ad.brandName, style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600)),
                Text(ad.subtitle, style: const TextStyle(fontSize: 12, color: AppColors.text2), maxLines: 1, overflow: TextOverflow.ellipsis),
              ])),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 20),
                onPressed: () => _showAddAd(existingAd: ad),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                onPressed: () => state.removeAd(ad.id),
              ),
            ]),
          ]));
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: _showAddAd, backgroundColor: AppColors.primary, child: const Icon(Icons.add, color: Colors.white)),
    );
  }
}
