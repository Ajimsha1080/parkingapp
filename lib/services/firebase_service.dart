import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';

class FirebaseService {
  bool get isInitialized {
    try {
      Firebase.app();
      return true;
    } catch (_) {
      return false;
    }
  }

  // Safe getters that don't throw if Firebase is missing
  FirebaseAuth? get auth => isInitialized ? FirebaseAuth.instance : null;
  FirebaseFirestore? get db => isInitialized ? FirebaseFirestore.instance : null;

  // --- Auth ---
  Stream<User?> get userStream {
    final a = auth;
    if (a == null) return Stream.value(null);
    return a.authStateChanges();
  }

  Future<UserCredential?> signIn(String email, String password) async {
    final a = auth;
    if (a == null) return null;
    return await a.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await auth?.signOut();
  }

  // --- User Profile ---
  Future<AppUser?> getUserProfile(String uid) async {
    final d = db;
    if (d == null) return null;
    try {
      final doc = await d.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.id, doc.data()!);
    } catch (e) {
      debugPrint("Error fetching profile: $e");
      return null;
    }
  }

  Future<void> saveUserProfile(AppUser user) async {
    await db?.collection('users').doc(user.id).set(user.toMap());
  }

  // --- Parking Lots ---
  Stream<List<ParkingLot>> getLots() {
    final d = db;
    if (d == null) return Stream.value([]);
    return d.collection('lots').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ParkingLot.fromMap(doc.id, doc.data())).toList());
  }

  Future<void> updateLot(ParkingLot lot) async {
    await db?.collection('lots').doc(lot.id).set(lot.toMap());
  }

  Future<void> deleteLot(String lotId) async {
    await db?.collection('lots').doc(lotId).delete();
  }

  // --- Bookings ---
  Stream<List<Booking>> getUserBookings(String uid) {
    final d = db;
    if (d == null) return Stream.value([]);
    return d
        .collection('bookings')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Booking.fromMap(doc.id, doc.data())).toList());
  }

  Stream<List<Booking>> getAllBookings() {
    final d = db;
    if (d == null) return Stream.value([]);
    return d.collection('bookings').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Booking.fromMap(doc.id, doc.data())).toList());
  }

  Future<void> addBooking(String uid, Booking booking) async {
    final d = db;
    if (d == null) return;
    final data = booking.toMap();
    data['userId'] = uid;
    await d.collection('bookings').doc(booking.id.isEmpty ? null : booking.id).set(data);
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await db?.collection('bookings').doc(bookingId).update({'status': status});
  }

  // --- Transactions ---
  Stream<List<TransactionRecord>> getTransactions() {
    final d = db;
    if (d == null) return Stream.value([]);
    return d.collection('transactions').orderBy('timestamp', descending: true).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => TransactionRecord.fromMap(doc.id, doc.data())).toList());
  }

  Future<void> addTransaction(TransactionRecord txn) async {
    await db?.collection('transactions').doc(txn.id).set(txn.toMap());
  }

  // --- Promos ---
  Stream<List<PromoCode>> getPromos() {
    final d = db;
    if (d == null) return Stream.value([]);
    return d.collection('promos').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => PromoCode.fromMap(doc.data())).toList());
  }

  Future<void> updatePromo(PromoCode promo) async {
    await db?.collection('promos').doc(promo.code).set(promo.toMap());
  }

  Future<void> deletePromo(String code) async {
    await db?.collection('promos').doc(code).delete();
  }

  // --- Ads ---
  Stream<List<HomeAd>> getAds() {
    final d = db;
    if (d == null) return Stream.value([]);
    return d.collection('ads').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => HomeAd(
          id: doc.id,
          brandName: doc.data()['brandName'] ?? '',
          title: doc.data()['title'] ?? '',
          subtitle: doc.data()['subtitle'] ?? '',
          code: doc.data()['code'],
          imageUrl: doc.data()['imageUrl'],
          brandLogoUrl: doc.data()['brandLogoUrl'],
          colors: (doc.data()['colors'] as List?)?.map((c) => Color(c as int)).toList() ?? [const Color(0xFF185FA5), const Color(0xFF0C447C)],
          type: doc.data()['type'] ?? 'banner',
        )).toList());
  }

  Future<void> updateAd(HomeAd ad) async {
    final data = {
      'brandName': ad.brandName,
      'title': ad.title,
      'subtitle': ad.subtitle,
      'code': ad.code,
      'imageUrl': ad.imageUrl,
      'brandLogoUrl': ad.brandLogoUrl,
      'colors': ad.colors.map((c) => c.value).toList(),
      'type': ad.type,
    };
    await db?.collection('ads').doc(ad.id).set(data);
  }

  Future<void> deleteAd(String id) async {
    await db?.collection('ads').doc(id).delete();
  }
}
