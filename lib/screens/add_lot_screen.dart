import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../services/location_service.dart';

class AddLotScreen extends StatefulWidget {
  const AddLotScreen({super.key});
  @override
  State<AddLotScreen> createState() => _AddLotScreenState();
}

class _AddLotScreenState extends State<AddLotScreen> {
  int _step = 0;
  final _steps = ['Basic info', 'Capacity', 'Amenities', 'Review'];
  final ImagePicker _picker = ImagePicker();
  String? _pickedImagePath;

  // Step 1
  final _nameCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Kollam');
  final _phoneCtrl = TextEditingController();

  // Step 2
  final _carSlotsCtrl = TextEditingController(text: '10');
  final _bikeSlotsCtrl = TextEditingController(text: '10');
  final _floorsCtrl = TextEditingController(text: '1');
  final _carRateCtrl = TextEditingController(text: '30');
  final _bikeRateCtrl = TextEditingController(text: '15');
  final _dayRateCtrl = TextEditingController(text: '180');
  String _hours = '24 hours';
  String _entry = 'QR code scan';
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _pickedImagePath = image.path);
    }
  }

  // Step 3
  final _selectedAmenities = <int>{0, 1};

  bool _canNextStep1() => _nameCtrl.text.trim().isNotEmpty && _addrCtrl.text.trim().isNotEmpty;
  bool _canNextStep2() => _carSlotsCtrl.text.isNotEmpty && _bikeSlotsCtrl.text.isNotEmpty && _carRateCtrl.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add lot — ${_steps[_step]}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _step == 0 ? () => Navigator.pop(context) : () => setState(() => _step--),
        ),
      ),
      body: Column(children: [
        // Step indicator
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(children: List.generate(_steps.length, (i) => Expanded(child: Row(children: [
            Expanded(child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i <= _step ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            )),
            if (i < _steps.length - 1) const SizedBox(width: 4),
          ])))),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: _steps.asMap().entries.map((e) => Text(
            e.value, style: TextStyle(fontSize: 10, fontWeight: e.key == _step ? FontWeight.w700 : FontWeight.w400,
              color: e.key <= _step ? AppColors.primary : AppColors.text3),
          )).toList()),
        ),
        const SizedBox(height: 12),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: [_step1(), _step2(), _step3(), _step4()][_step],
        )),
        _bottomBar(),
      ]),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.text2)),
  );

  Widget _step1() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _label('Parking Lot Photo'),
    GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          image: _pickedImagePath != null ? DecorationImage(image: FileImage(File(_pickedImagePath!)), fit: BoxFit.cover) : null,
        ),
        child: _pickedImagePath == null ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.add_a_photo_outlined, color: AppColors.primary, size: 32),
          SizedBox(height: 8),
          Text('Tap to upload photo', style: TextStyle(fontSize: 12, color: AppColors.text2)),
        ])) : null,
      ),
    ),
    const SizedBox(height: 16),
    _label('Lot name *'), TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'e.g. City Center Lot A')),
    const SizedBox(height: 12),
    _label('Address *'), TextField(controller: _addrCtrl, decoration: const InputDecoration(hintText: 'Street, City, PIN')),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('City'), TextField(controller: _cityCtrl),
      ])),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('Contact phone'), TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: '+91 9xxxx')),
      ])),
    ]),
  ]);

  Widget _step2() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('Car slots *'), TextField(controller: _carSlotsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '10')),
      ])),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('Car rate (₹/h) *'), TextField(controller: _carRateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '30')),
      ])),
    ]),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('Bike slots *'), TextField(controller: _bikeSlotsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '10')),
      ])),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('Bike rate (₹/h) *'), TextField(controller: _bikeRateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '15')),
      ])),
    ]),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('Daily max (₹)'), TextField(controller: _dayRateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '180')),
      ])),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('Number of floors *'), TextField(controller: _floorsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '1')),
      ])),
    ]),
    const SizedBox(height: 12),
    _label('Opening hours'),
    DropdownButtonFormField<String>(
      value: _hours, decoration: const InputDecoration(),
      items: ['24 hours', '6 AM – 10 PM', '7 AM – 9 PM', '8 AM – 8 PM'].map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
      onChanged: (v) => setState(() => _hours = v!),
    ),
    const SizedBox(height: 12),
    _label('Entry method'),
    DropdownButtonFormField<String>(
      value: _entry, decoration: const InputDecoration(),
      items: ['QR code scan', 'Boom barrier', 'Manual check'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (v) => setState(() => _entry = v!),
    ),
    const SizedBox(height: 12),
    _label('GPS Coordinates (optional)'),
    Row(children: [
      Expanded(child: TextField(controller: _latCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Latitude'))),
      const SizedBox(width: 12),
      Expanded(child: TextField(controller: _lngCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Longitude'))),
    ]),
    const SizedBox(height: 8),
    OutlinedButton.icon(
      onPressed: () async {
        showAppToast(context, 'Fetching real GPS coordinates...');
        final pos = await LocationService.getCurrentLocation();
        if (pos != null) {
          setState(() {
            _latCtrl.text = pos.latitude.toStringAsFixed(6);
            _lngCtrl.text = pos.longitude.toStringAsFixed(6);
          });
          showAppToast(context, 'Location updated successfully!');
        } else {
          showAppToast(context, 'Failed to get location. Check permissions.');
        }
      },
      icon: const Icon(Icons.my_location, size: 14),
      label: const Text('Use my real location'),
      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36), textStyle: const TextStyle(fontSize: 12)),
    ),
  ]);

  Widget _step3() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Select amenities available at your lot:', style: TextStyle(fontSize: 13, color: AppColors.text2)),
    const SizedBox(height: 12),
    Wrap(spacing: 8, runSpacing: 8, children: amenitiesAll.asMap().entries.map((e) {
      final selected = _selectedAmenities.contains(e.key);
      return GestureDetector(
        onTap: () => setState(() => selected ? _selectedAmenities.remove(e.key) : _selectedAmenities.add(e.key)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 1.5),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (selected) const Icon(Icons.check, size: 12, color: AppColors.primary),
            if (selected) const SizedBox(width: 4),
            Text(e.value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: selected ? AppColors.primary : AppColors.text2)),
          ]),
        ),
      );
    }).toList()),
  ]);

  Widget _step4() {
    final amenities = _selectedAmenities.map((i) => amenitiesAll[i]).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Review your lot details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      const SizedBox(height: 16),
      AppCard(child: Column(children: [
        InfoRow(label: 'Lot name', value: Text(_nameCtrl.text.trim().isEmpty ? '—' : _nameCtrl.text.trim(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        InfoRow(label: 'Address', value: Flexible(child: Text(_addrCtrl.text.trim().isEmpty ? '—' : _addrCtrl.text.trim(), style: const TextStyle(fontSize: 13), textAlign: TextAlign.right))),
        InfoRow(label: 'Floors', value: Text(_floorsCtrl.text.isEmpty ? '1' : _floorsCtrl.text, style: const TextStyle(fontSize: 13))),
        InfoRow(label: 'Car capacity', value: Text('${_carSlotsCtrl.text} slots @ ₹${_carRateCtrl.text}/h', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        InfoRow(label: 'Bike capacity', value: Text('${_bikeSlotsCtrl.text} slots @ ₹${_bikeRateCtrl.text}/h', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        InfoRow(label: 'Hours', value: Text(_hours, style: const TextStyle(fontSize: 13))),
        InfoRow(label: 'Entry', value: Text(_entry, style: const TextStyle(fontSize: 13)), isLast: amenities.isEmpty),
        if (amenities.isNotEmpty) InfoRow(
          label: 'Amenities',
          value: Flexible(child: Text(amenities.join(', '), style: const TextStyle(fontSize: 12), textAlign: TextAlign.right)),
          isLast: true,
        ),
      ])),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(10)),
        child: const Row(children: [
          Icon(Icons.info_outline, size: 16, color: AppColors.warning),
          SizedBox(width: 8),
          Expanded(child: Text('Your lot will be reviewed by admin before going live.', style: TextStyle(fontSize: 12, color: AppColors.warning))),
        ]),
      ),
    ]);
  }

  Widget _bottomBar() {
    final isLast = _step == _steps.length - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
      child: ElevatedButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          if (_step == 0 && !_canNextStep1()) { showAppToast(context, 'Please fill name and address'); return; }
          if (_step == 1 && !_canNextStep2()) { showAppToast(context, 'Please fill capacity and rates'); return; }
          if (isLast) {
            HapticFeedback.heavyImpact();
            // Submit lot
            final state = context.read<AppState>();
            final cSlots = int.tryParse(_carSlotsCtrl.text) ?? 10;
            final bSlots = int.tryParse(_bikeSlotsCtrl.text) ?? 10;
            final newLot = ParkingLot(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: _nameCtrl.text.trim(),
              code: 'LOT-${String.fromCharCode(65 + state.lots.length)}',
              address: _addrCtrl.text.trim(),
              city: _cityCtrl.text.trim().isEmpty ? 'Kollam' : _cityCtrl.text.trim(),
              distance: 1.0,
              totalSlots: cSlots + bSlots,
              carSlots: cSlots,
              bikeSlots: bSlots,
              floors: int.tryParse(_floorsCtrl.text) ?? 1,
              availableSlots: cSlots + bSlots,
              rate: int.tryParse(_carRateCtrl.text) ?? 30,
              bikeRate: int.tryParse(_bikeRateCtrl.text) ?? 15,
              dayRate: int.tryParse(_dayRateCtrl.text) ?? 180,
              rating: 0.0,
              hours: _hours,
              amenities: _selectedAmenities.map((i) => amenitiesAll[i]).toList(),
              entryMethod: _entry,
              security: 'CCTV only',
              active: false,
              isApproved: false, // Explicitly set for enterprise workflow
              lat: double.tryParse(_latCtrl.text) ?? 8.8932,
              lng: double.tryParse(_lngCtrl.text) ?? 76.6141,
              ownerId: state.user?.id ?? '',
              imageUrl: _pickedImagePath,
            );
            state.addLot(newLot);
            Navigator.pop(context);
            showAppToast(context, 'Lot submitted for approval!');
          } else {
            setState(() => _step++);
          }
        },
        child: Text(isLast ? 'Submit for approval' : 'Continue'),
      ),
    );
  }
}
