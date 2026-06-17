import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../services/firebase_service.dart';
import 'models.dart';

enum UserRole { driver, admin, owner, manager }

class AppState extends ChangeNotifier {
  final FirebaseService _firebase = FirebaseService();
  AppUser? user;
  UserRole userRole = UserRole.driver;
  bool isLoading = true;

  List<ParkingLot> _lots = [];
  List<Booking> bookings = [];
  List<TransactionRecord> transactions = [];
  List<PromoCode> promos = [
    PromoCode(code: 'FIRST50', desc: 'First booking discount', type: 'percent', value: 50, uses: 34, maxUses: 100, active: true, expiry: '30 Apr 2026'),
    PromoCode(code: 'FLAT30', desc: '₹30 flat off', type: 'flat', value: 30, uses: 12, maxUses: 50, active: true, expiry: '15 May 2026'),
  ];
  List<HomeAd> ads = [
    HomeAd(id: '1', brandName: 'Shell', title: 'V-Power Performance', subtitle: 'Fuel up at nearest Shell station and get free 1hr parking.', imageUrl: 'https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?auto=format&fit=crop&w=800&q=80', colors: [const Color(0xFFFBCE07), const Color(0xFFDD1612)], type: 'banner'),
    HomeAd(id: '2', brandName: 'Maruti Suzuki', title: 'Smart Hybrid Service', subtitle: 'Premium car wash & service while you park.', imageUrl: 'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=800&q=80', colors: [const Color(0xFF2563EB), const Color(0xFF1E3A8A)], type: 'banner'),
  ];
  List<Review> reviews = List.from(seedReviews);
  Set<String> favs = {};

  ParkingLot? currentLot;
  String? selectedSlot;
  String? selectedVehicle;
  int selectedDuration = 2;
  int selectedPayMethod = 0;
  String? appliedPromo;
  int promoDiscount = 0;
  bool isDynamicPricingEnabled = false;

  bool _notifOn = true;
  bool get notifOn => _notifOn;
  set notifOn(bool v) { _notifOn = v; notifyListeners(); }

  bool _autoPayOn = true;
  bool get autoPayOn => _autoPayOn;
  set autoPayOn(bool v) { _autoPayOn = v; notifyListeners(); }

  int walletBalance = 350;

  AppState() {
    _init();
  }

  // --- Dynamic Pricing Logic ---
  void toggleDynamicPricing() {
    isDynamicPricingEnabled = !isDynamicPricingEnabled;
    notifyListeners();
  }

  bool get isPeakHour {
    if (!isDynamicPricingEnabled) return false;
    final hour = DateTime.now().hour;
    final isWeekend = DateTime.now().weekday >= 6;
    return (hour >= 18 && hour <= 22) || isWeekend;
  }

  int get currentHourlyRate {
    final base = currentLot?.rate ?? 0;
    if (isPeakHour) return (base * 1.25).round();
    return base;
  }

  // --- Lot Getters (Approval Logic) ---
  List<ParkingLot> get lots {
    final all = _lots.isEmpty ? seedLots : _lots;
    if (userRole == UserRole.admin) return all;
    return all.where((l) => l.isApproved).toList();
  }

  List<ParkingLot> get pendingLots => (_lots.isEmpty ? seedLots : _lots).where((l) => !l.isApproved).toList();
  List<ParkingLot> get approvedLots => (_lots.isEmpty ? seedLots : _lots).where((l) => l.isApproved).toList();

  void _init() {
    _firebase.userStream.listen((fbUser) async {
      isLoading = true;
      notifyListeners();
      if (fbUser != null) {
        user = await _firebase.getUserProfile(fbUser.uid);
        if (user != null && user!.vehicles.isNotEmpty) selectedVehicle = user!.vehicles.first;
        if (user == null) {
          user = AppUser(id: fbUser.uid, name: fbUser.displayName ?? 'New User', email: fbUser.email ?? '', phone: fbUser.phoneNumber ?? '', vehicles: [], initials: 'U');
          await _firebase.saveUserProfile(user!);
        }
        if (user?.email.contains('admin') ?? false) userRole = UserRole.admin;
        else if (user?.email.contains('owner') ?? false) userRole = UserRole.owner;
        else if (user?.email.contains('manager') ?? false) userRole = UserRole.manager;
        else userRole = UserRole.driver;
        _listenToData(fbUser.uid);
      } else {
        user = null;
        _lots = [];
        bookings = [];
        userRole = UserRole.driver;
        isLoading = false;
      }
      notifyListeners();
    });
  }

  void _listenToData(String uid) {
    _firebase.getLots().listen((updatedLots) {
      _lots = updatedLots;
      isLoading = false;
      notifyListeners();
    });

    if (userRole == UserRole.admin) {
      _firebase.getAllBookings().listen((updatedBookings) {
        bookings = updatedBookings;
        notifyListeners();
      });
      _firebase.getTransactions().listen((updatedTxns) {
        transactions = updatedTxns;
        notifyListeners();
      });
    } else {
      _firebase.getUserBookings(uid).listen((updatedBookings) {
        bookings = updatedBookings;
        isLoading = false;
        notifyListeners();
      });
    }

    _firebase.getPromos().listen((updatedPromos) {
      if (updatedPromos.isNotEmpty) promos = updatedPromos;
      notifyListeners();
    });

    _firebase.getAds().listen((updatedAds) {
      if (updatedAds.isNotEmpty) ads = updatedAds;
      notifyListeners();
    });
  }

  // --- Actions ---
  Future<void> loginDriver() async {
    if (_firebase.isInitialized) {
      try { await _firebase.signIn('priya.nair@gmail.com', 'password123'); return; } catch (_) {}
    }
    user = AppUser(id: 'u1', name: 'Priya Nair', email: 'priya.nair@gmail.com', phone: '+91 94470 12345', vehicles: ['KL 05 CM 7890', 'KL 01 AB 9876'], initials: 'PN');
    userRole = UserRole.driver;
    selectedVehicle = user?.vehicles.first;
    notifyListeners();
  }

  void loginAdmin() { user = AppUser(id: 'a1', name: 'Admin', email: 'admin@parkease.in', phone: '1', vehicles: [], initials: 'AD'); userRole = UserRole.admin; notifyListeners(); }
  void loginOwner() { user = AppUser(id: 'o1', name: 'Owner', email: 'owner@parkease.in', phone: '2', vehicles: [], initials: 'OW'); userRole = UserRole.owner; notifyListeners(); }
  void loginManager() { userRole = UserRole.manager; notifyListeners(); }
  void logout() { if (_firebase.isInitialized) _firebase.signOut(); else { user = null; userRole = UserRole.driver; notifyListeners(); } }

  void createAccount({required String name, required String phone, String email = ''}) async {
    final initials = name.trim().split(' ').where((w) => w.isNotEmpty).map((w) => w[0].toUpperCase()).take(2).join();
    final uid = _firebase.auth?.currentUser?.uid ?? 'u${DateTime.now().millisecondsSinceEpoch}';
    final newUser = AppUser(id: uid, name: name, email: email, phone: phone, vehicles: [], initials: initials);
    if (_firebase.isInitialized) await _firebase.saveUserProfile(newUser);
    user = newUser;
    userRole = UserRole.driver;
    notifyListeners();
  }

  void updateProfile({required String name, required String phone, required String email}) async {
    if (user == null) return;
    final initials = name.trim().split(' ').where((w) => w.isNotEmpty).map((w) => w[0].toUpperCase()).take(2).join();
    final updatedUser = AppUser(id: user!.id, name: name, email: email, phone: phone, vehicles: user!.vehicles, initials: initials);
    if (_firebase.isInitialized) await _firebase.saveUserProfile(updatedUser);
    user = updatedUser;
    notifyListeners();
  }

  void addLot(ParkingLot lot) async {
    final List<SlotInfo> generatedSlots = [];
    final carPerFloor = (lot.carSlots / lot.floors).ceil();
    final bikePerFloor = (lot.bikeSlots / lot.floors).ceil();
    for (int f = 0; f < lot.floors; f++) {
      final floorChar = String.fromCharCode(65 + f);
      for (int i = 1; i <= carPerFloor; i++) {
        if (generatedSlots.where((s) => s.type == 'car').length >= lot.carSlots) break;
        generatedSlots.add(SlotInfo(id: '$floorChar-C${i.toString().padLeft(2, '0')}', status: SlotStatus.available, type: 'car'));
      }
      for (int i = 1; i <= bikePerFloor; i++) {
        if (generatedSlots.where((s) => s.type == 'bike').length >= lot.bikeSlots) break;
        generatedSlots.add(SlotInfo(id: '$floorChar-B${i.toString().padLeft(2, '0')}', status: SlotStatus.available, type: 'bike'));
      }
    }
    final finalLot = lot.copyWith(slots: generatedSlots);
    if (_firebase.isInitialized) await _firebase.updateLot(finalLot);
    else {
      if (_lots.isEmpty) _lots = List.from(seedLots);
      _lots.insert(0, finalLot);
      notifyListeners();
    }
  }

  void approveLot(String lotId) async {
    final list = _lots.isEmpty ? seedLots : _lots;
    final idx = list.indexWhere((l) => l.id == lotId);
    if (idx != -1) {
      final updated = list[idx].copyWith(isApproved: true, active: true);
      if (_firebase.isInitialized) await _firebase.updateLot(updated);
      else {
        list[idx] = updated;
        if (_lots.isEmpty) _lots = List.from(list);
        notifyListeners();
      }
    }
  }

  void toggleLotActive(String lotId) async {
    final list = _lots.isEmpty ? seedLots : _lots;
    final idx = list.indexWhere((l) => l.id == lotId);
    if (idx != -1) {
      final updated = list[idx].copyWith(active: !list[idx].active);
      if (_firebase.isInitialized) await _firebase.updateLot(updated);
      else {
        list[idx] = updated;
        if (_lots.isEmpty) _lots = List.from(list);
        notifyListeners();
      }
    }
  }

  void updateLotRates(String lotId, int rate, int dayRate) async {
    final list = _lots.isEmpty ? seedLots : _lots;
    final idx = list.indexWhere((l) => l.id == lotId);
    if (idx != -1) {
      final updated = list[idx].copyWith(rate: rate, dayRate: dayRate);
      if (_firebase.isInitialized) await _firebase.updateLot(updated);
      else {
        list[idx] = updated;
        if (_lots.isEmpty) _lots = List.from(list);
        notifyListeners();
      }
    }
  }

  void deleteLot(String lotId) async {
    if (_firebase.isInitialized) await _firebase.deleteLot(lotId);
    else {
      final list = _lots.isEmpty ? seedLots : _lots;
      list.removeWhere((l) => l.id == lotId);
      if (_lots.isEmpty) _lots = List.from(list);
      notifyListeners();
    }
  }

  void updateLotSlots(String lotId, List<SlotInfo> slots) async {
    final list = _lots.isEmpty ? seedLots : _lots;
    final idx = list.indexWhere((l) => l.id == lotId);
    if (idx != -1) {
      final updated = list[idx].copyWith(slots: slots);
      if (_firebase.isInitialized) await _firebase.updateLot(updated);
      else {
        list[idx] = updated;
        if (_lots.isEmpty) _lots = List.from(list);
        notifyListeners();
      }
    }
  }

  void clearBookingHistory() {
    bookings.removeWhere((b) => b.status != 'active');
    notifyListeners();
  }

  Future<Booking> confirmBooking() async {
    if (currentLot == null || selectedSlot == null) throw StateError('Selection missing');
    final b = Booking(id: 'PK-${20490 + bookings.length + 1}', lotId: currentLot!.id, lotName: currentLot!.name, slot: selectedSlot!, vehicle: selectedVehicle ?? 'N/A', start: DateTime.now(), end: DateTime.now().add(Duration(hours: selectedDuration)), amount: bookingCost, status: 'active', hourlyRate: currentHourlyRate);
    final t = TransactionRecord(id: 'TXN-${DateTime.now().millisecondsSinceEpoch}', bookingId: b.id, userEmail: user?.email ?? 'guest', amount: b.amount, platformCommission: (b.amount * 0.1).round(), timestamp: DateTime.now());
    
    if (_firebase.isInitialized) {
      await _firebase.addBooking(user?.id ?? 'guest', b);
      await _firebase.addTransaction(t);
      final updatedSlots = currentLot!.slots.map((s) => s.id == selectedSlot ? SlotInfo(id: s.id, status: SlotStatus.occupied, type: s.type) : s).toList();
      await _firebase.updateLot(currentLot!.copyWith(slots: updatedSlots, availableSlots: currentLot!.availableSlots - 1));
    } else {
      bookings.insert(0, b);
      transactions.insert(0, t);
      final idx = lots.indexWhere((l) => l.id == currentLot!.id);
      if (idx != -1) {
        final updatedSlots = lots[idx].slots.map((s) => s.id == selectedSlot ? SlotInfo(id: s.id, status: SlotStatus.occupied, type: s.type) : s).toList();
        lots[idx] = lots[idx].copyWith(slots: updatedSlots, availableSlots: lots[idx].availableSlots - 1);
      }
      notifyListeners();
    }
    return b;
  }

  void markExit(String id) async {
    final i = bookings.indexWhere((b) => b.id == id);
    if (i != -1) {
      if (_firebase.isInitialized) {
        await _firebase.updateBookingStatus(id, 'completed');
        final b = bookings[i];
        final lotIdx = _lots.indexWhere((l) => l.id == b.lotId);
        if (lotIdx != -1) {
          final updatedSlots = _lots[lotIdx].slots.map((s) => s.id == b.slot ? SlotInfo(id: s.id, status: SlotStatus.available, type: s.type) : s).toList();
          await _firebase.updateLot(_lots[lotIdx].copyWith(slots: updatedSlots, availableSlots: _lots[lotIdx].availableSlots + 1));
        }
      } else {
        bookings[i].status = 'completed';
        final lotId = bookings[i].lotId;
        final li = lots.indexWhere((l) => l.id == lotId);
        if (li != -1) {
          final updatedSlots = lots[li].slots.map((s) => s.id == bookings[i].slot ? SlotInfo(id: s.id, status: SlotStatus.available, type: s.type) : s).toList();
          lots[li] = lots[li].copyWith(slots: updatedSlots, availableSlots: lots[li].availableSlots + 1);
        }
        notifyListeners();
      }
    }
  }

  void cancelBooking(String id) async {
    final i = bookings.indexWhere((b) => b.id == id);
    if (i != -1) {
      if (_firebase.isInitialized) {
        await _firebase.updateBookingStatus(id, 'cancelled');
      } else {
        bookings[i].status = 'cancelled';
        notifyListeners();
      }
    }
  }

  void addVehicle(String p) async { if (user != null) { user!.vehicles.add(p); selectedVehicle = p; if (_firebase.isInitialized) await _firebase.saveUserProfile(user!); notifyListeners(); } }
  void removeVehicle(String p) async { if (user != null) { user!.vehicles.remove(p); if (selectedVehicle == p) selectedVehicle = null; if (_firebase.isInitialized) await _firebase.saveUserProfile(user!); notifyListeners(); } }
  
  void applyPromo(String c, int d) { appliedPromo = c; promoDiscount = d; notifyListeners(); }
  void addAd(HomeAd ad) async { if (_firebase.isInitialized) await _firebase.updateAd(ad); else { ads.insert(0, ad); notifyListeners(); } }
  void updateAd(HomeAd ad) async { if (_firebase.isInitialized) await _firebase.updateAd(ad); else { final idx = ads.indexWhere((a) => a.id == ad.id); if (idx != -1) { ads[idx] = ad; notifyListeners(); } } }
  void removeAd(String id) { if (_firebase.isInitialized) _firebase.deleteAd(id); else { ads.removeWhere((a) => a.id == id); notifyListeners(); } }

  void deleteReview(int index) {
    reviews.removeAt(index);
    notifyListeners();
  }

  void addAnnouncement(String lotId, String message) {
    // Enterprise: Announcements go to a global stream that users see as notifications or in-app alerts
    final lot = approvedLots.firstWhere((l) => l.id == lotId);
    final ad = HomeAd(
      id: 'ANN-${DateTime.now().millisecondsSinceEpoch}',
      brandName: lot.name,
      title: 'ANNOUNCEMENT',
      subtitle: message,
      colors: [const Color(0xFFF59E0B), const Color(0xFFD97706)],
      type: 'banner',
    );
    ads.insert(0, ad);
    notifyListeners();
  }

  void selectSlot(String s) { selectedSlot = s; notifyListeners(); }
  void selectVehicle(String v) { selectedVehicle = v; notifyListeners(); }
  void setCurrentLot(ParkingLot l) { currentLot = l; selectedSlot = null; selectedVehicle = user?.vehicles.isNotEmpty == true ? user!.vehicles.first : null; notifyListeners(); }
  void setDuration(int h) { selectedDuration = h; notifyListeners(); }
  void setPayMethod(int i) { selectedPayMethod = i; notifyListeners(); }
  void removePromo() { appliedPromo = null; promoDiscount = 0; notifyListeners(); }
  void addReview(Review r) { reviews.insert(0, r); notifyListeners(); }
  List<Review> reviewsForLot(String id) => reviews.where((r) => r.lotId == id).toList();
  void toggleFav(String id) { favs.contains(id) ? favs.remove(id) : favs.add(id); notifyListeners(); }
  bool isFav(String id) => favs.contains(id);

  int get bookingCostBase => currentHourlyRate * selectedDuration;
  int get bookingCost => (bookingCostBase - promoDiscount).clamp(0, 9999);
  List<Booking> get activeBookings => bookings.where((b) => b.status == 'active').toList();
  List<Booking> get upcomingBookings => bookings.where((b) => b.status == 'upcoming').toList();
  List<Booking> get historyBookings => bookings.where((b) => b.status == 'completed' || b.status == 'cancelled').toList();
  int get totalRevenue => approvedLots.fold(0, (a, l) => a + (l.totalSlots - l.availableSlots) * l.rate * 2);
  int get totalOccupied => approvedLots.fold(0, (a, l) => a + (l.totalSlots - l.availableSlots));
  int get totalCapacity => approvedLots.fold(0, (a, l) => a + l.totalSlots);
  int get completedRevenue => historyBookings.where((b) => b.status == 'completed').fold(0, (a, b) => a + b.amount);
}
