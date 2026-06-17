import 'package:flutter/material.dart';

// ── Models ──

class ParkingLot {
  final String id;
  final String name;
  final String code;
  final String address;
  final String city;
  final double distance;
  final int totalSlots;
  final int carSlots;
  final int bikeSlots;
  final int floors; // Added for floor configuration
  int availableSlots;
  int rate;
  int bikeRate;
  int dayRate;
  final double rating;
  final String hours;
  final List<String> amenities;
  final String entryMethod;
  final String security;
  bool active;
  bool isApproved;
  final double lat;
  final double lng;
  final String ownerId;
  final String? imageUrl;
  List<SlotInfo> slots; // Now stored inside each lot

  ParkingLot({
    required this.id,
    required this.name,
    required this.code,
    required this.address,
    required this.city,
    required this.distance,
    required this.totalSlots,
    this.carSlots = 0,
    this.bikeSlots = 0,
    this.floors = 1,
    required this.availableSlots,
    required this.rate,
    this.bikeRate = 10,
    required this.dayRate,
    required this.rating,
    required this.hours,
    required this.amenities,
    required this.entryMethod,
    required this.security,
    required this.active,
    this.isApproved = true,
    required this.lat,
    required this.lng,
    this.ownerId = '',
    this.imageUrl,
    this.slots = const [],
  });

  double get occupancyPct => totalSlots > 0 ? (totalSlots - availableSlots) / totalSlots : 0;
  bool get almostFull => !isFull && occupancyPct >= 0.80;
  bool get isFull => availableSlots == 0;

  ParkingLot copyWith({int? availableSlots, int? rate, int? bikeRate, int? dayRate, bool? active, bool? isApproved, List<SlotInfo>? slots}) => ParkingLot(
    id: id, name: name, code: code, address: address, city: city, distance: distance,
    totalSlots: totalSlots, carSlots: carSlots, bikeSlots: bikeSlots, floors: floors,
    availableSlots: availableSlots ?? this.availableSlots,
    rate: rate ?? this.rate, bikeRate: bikeRate ?? this.bikeRate, dayRate: dayRate ?? this.dayRate, rating: rating,
    hours: hours, amenities: amenities, entryMethod: entryMethod, security: security,
    active: active ?? this.active, isApproved: isApproved ?? this.isApproved,
    lat: lat, lng: lng, ownerId: ownerId, imageUrl: imageUrl,
    slots: slots ?? this.slots,
  );

  factory ParkingLot.fromMap(String id, Map<String, dynamic> map) {
    return ParkingLot(
      id: id,
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      distance: (map['distance'] ?? 0.0).toDouble(),
      totalSlots: map['totalSlots'] ?? 0,
      carSlots: map['carSlots'] ?? 0,
      bikeSlots: map['bikeSlots'] ?? 0,
      floors: map['floors'] ?? 1,
      availableSlots: map['availableSlots'] ?? 0,
      rate: map['rate'] ?? 0,
      bikeRate: map['bikeRate'] ?? 10,
      dayRate: map['dayRate'] ?? 0,
      rating: (map['rating'] ?? 0.0).toDouble(),
      hours: map['hours'] ?? '',
      amenities: List<String>.from(map['amenities'] ?? []),
      entryMethod: map['entryMethod'] ?? '',
      security: map['security'] ?? '',
      active: map['active'] ?? true,
      isApproved: map['isApproved'] ?? true,
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
      ownerId: map['ownerId'] ?? '',
      imageUrl: map['imageUrl'],
      slots: (map['slots'] as List?)?.map((s) => SlotInfo.fromMap(s)).toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'code': code,
      'address': address,
      'city': city,
      'distance': distance,
      'totalSlots': totalSlots,
      'carSlots': carSlots,
      'bikeSlots': bikeSlots,
      'floors': floors,
      'availableSlots': availableSlots,
      'rate': rate,
      'bikeRate': bikeRate,
      'dayRate': dayRate,
      'rating': rating,
      'hours': hours,
      'amenities': amenities,
      'entryMethod': entryMethod,
      'security': security,
      'active': active,
      'isApproved': isApproved,
      'lat': lat,
      'lng': lng,
      'ownerId': ownerId,
      'imageUrl': imageUrl,
      'slots': slots.map((s) => s.toMap()).toList(),
    };
  }
}

class PromoCode {
  final String code;
  final String desc;
  final String type; // 'percent' | 'flat'
  final int value;
  int uses;
  final int maxUses;
  bool active;
  final String expiry;

  PromoCode({
    required this.code,
    required this.desc,
    required this.type,
    required this.value,
    required this.uses,
    required this.maxUses,
    required this.active,
    required this.expiry,
  });

  factory PromoCode.fromMap(Map<String, dynamic> map) {
    return PromoCode(
      code: map['code'] ?? '',
      desc: map['desc'] ?? '',
      type: map['type'] ?? 'percent',
      value: map['value'] ?? 0,
      uses: map['uses'] ?? 0,
      maxUses: map['maxUses'] ?? 100,
      active: map['active'] ?? true,
      expiry: map['expiry'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'desc': desc,
      'type': type,
      'value': value,
      'uses': uses,
      'maxUses': maxUses,
      'active': active,
      'expiry': expiry,
    };
  }
}

class HomeAd {
  final String id;
  final String brandName;
  final String title;
  final String subtitle;
  final String? code;
  final String? imageUrl;
  final String? brandLogoUrl;
  final List<Color> colors;
  final String type; // 'banner', 'strip', 'partner'

  HomeAd({
    required this.id,
    required this.brandName,
    required this.title,
    required this.subtitle,
    this.code,
    this.imageUrl,
    this.brandLogoUrl,
    required this.colors,
    this.type = 'banner',
  });
}

class TransactionRecord {
  final String id;
  final String bookingId;
  final String userEmail;
  final int amount;
  final int platformCommission;
  final DateTime timestamp;
  final String status; // 'success' | 'failed'

  TransactionRecord({
    required this.id,
    required this.bookingId,
    required this.userEmail,
    required this.amount,
    required this.platformCommission,
    required this.timestamp,
    this.status = 'success',
  });

  factory TransactionRecord.fromMap(String id, Map<String, dynamic> map) {
    return TransactionRecord(
      id: id,
      bookingId: map['bookingId'] ?? '',
      userEmail: map['userEmail'] ?? '',
      amount: map['amount'] ?? 0,
      platformCommission: map['platformCommission'] ?? 0,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      status: map['status'] ?? 'success',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'userEmail': userEmail,
      'amount': amount,
      'platformCommission': platformCommission,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'status': status,
    };
  }
}

class Booking {
  final String id;
  final String lotId;
  final String lotName;
  final String slot;
  final String vehicle;
  final DateTime start;
  final DateTime end;
  final int amount;
  final int hourlyRate;
  String status; // active | upcoming | completed | cancelled

  Booking({
    required this.id,
    required this.lotId,
    required this.lotName,
    required this.slot,
    required this.vehicle,
    required this.start,
    required this.end,
    required this.amount,
    required this.status,
    this.hourlyRate = 30,
  });

  int get durationHours => end.difference(start).inHours;

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      lotId: map['lotId'] ?? '',
      lotName: map['lotName'] ?? '',
      slot: map['slot'] ?? '',
      vehicle: map['vehicle'] ?? '',
      start: map['start'] != null ? DateTime.fromMillisecondsSinceEpoch(map['start']) : DateTime.now(),
      end: map['end'] != null ? DateTime.fromMillisecondsSinceEpoch(map['end']) : DateTime.now(),
      amount: map['amount'] ?? 0,
      status: map['status'] ?? 'active',
      hourlyRate: map['hourlyRate'] ?? 30,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lotId': lotId,
      'lotName': lotName,
      'slot': slot,
      'vehicle': vehicle,
      'start': start.millisecondsSinceEpoch,
      'end': end.millisecondsSinceEpoch,
      'amount': amount,
      'status': status,
      'hourlyRate': hourlyRate,
    };
  }
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final List<String> vehicles;
  final String initials;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.vehicles,
    required this.initials,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      vehicles: List<String>.from(map['vehicles'] ?? []),
      initials: map['initials'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'vehicles': vehicles,
      'initials': initials,
    };
  }
}

class SlotStatus {
  static const available = 'av';
  static const occupied = 'oc';
  static const reserved = 'rs';
  static const maintenance = 'me';
}

class SlotInfo {
  final String id;
  final String status;
  final String type; // 'car' | 'bike'
  
  SlotInfo({required this.id, required this.status, this.type = 'car'});

  factory SlotInfo.fromMap(Map<String, dynamic> map) {
    return SlotInfo(
      id: map['id'] ?? '',
      status: map['status'] ?? SlotStatus.available,
      type: map['type'] ?? 'car',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'status': status,
      'type': type,
    };
  }
}

class Review {
  final String lotId;
  final String userName;
  final String userInitials;
  final int stars;
  final String comment;
  final DateTime date;
  String? adminReply;

  Review({
    required this.lotId,
    required this.userName,
    required this.userInitials,
    required this.stars,
    required this.comment,
    required this.date,
    this.adminReply,
  });
}

// ── Seed data ──

List<SlotInfo> generateInitialSlots(int car, int bike, int floors) {
  final List<SlotInfo> res = [];
  final carPerFloor = (car / floors).ceil();
  final bikePerFloor = (bike / floors).ceil();
  for (int f = 0; f < floors; f++) {
    final floorChar = String.fromCharCode(65 + f);
    for (int i = 1; i <= carPerFloor; i++) {
      if (res.where((s) => s.type == 'car').length >= car) break;
      res.add(SlotInfo(id: '$floorChar-C${i.toString().padLeft(2, '0')}', status: SlotStatus.available, type: 'car'));
    }
    for (int i = 1; i <= bikePerFloor; i++) {
      if (res.where((s) => s.type == 'bike').length >= bike) break;
      res.add(SlotInfo(id: '$floorChar-B${i.toString().padLeft(2, '0')}', status: SlotStatus.available, type: 'bike'));
    }
  }
  return res;
}

final seedLots = [
  ParkingLot(
    id: '1', name: 'City Center Lot A', code: 'LOT-A',
    address: 'Main Road, Kollam', city: 'Kollam', distance: 0.3,
    totalSlots: 32, carSlots: 20, bikeSlots: 12, availableSlots: 14, rate: 30, bikeRate: 15, dayRate: 200,
    rating: 4.5, hours: '24 hours',
    amenities: ['24/7 lighting', 'EV charging', 'CCTV', 'Accessible slots'],
    entryMethod: 'QR code scan', security: '24/7 CCTV',
    active: true, lat: 8.8932, lng: 76.6141, ownerId: 'o1',
    imageUrl: 'https://images.unsplash.com/photo-1506521781263-d8422e82f27a?auto=format&fit=crop&w=800&q=80',
    slots: generateInitialSlots(20, 12, 2),
    floors: 2,
  ),
  ParkingLot(
    id: '2', name: 'Railway Station Parking', code: 'LOT-B',
    address: 'Station Road, Kollam', city: 'Kollam', distance: 0.8,
    totalSlots: 40, carSlots: 25, bikeSlots: 15, availableSlots: 6, rate: 20, bikeRate: 10, dayRate: 150,
    rating: 4.2, hours: '6 AM – 10 PM',
    amenities: ['24/7 lighting', 'CCTV'],
    entryMethod: 'Boom barrier', security: 'Guarded',
    active: true, lat: 8.8873, lng: 76.5936, ownerId: 'o1',
    imageUrl: 'https://images.unsplash.com/photo-1590674899484-d5640e854abe?auto=format&fit=crop&w=800&q=80',
    slots: generateInitialSlots(25, 15, 1),
  ),
  ParkingLot(
    id: '3', name: 'Beach Road Parking', code: 'LOT-C',
    address: 'Beach Road, Kollam', city: 'Kollam', distance: 1.2,
    totalSlots: 24, carSlots: 14, bikeSlots: 10, availableSlots: 22, rate: 25, bikeRate: 12, dayRate: 180,
    rating: 4.7, hours: '24 hours',
    amenities: ['24/7 lighting', 'Accessible slots', 'Restrooms'],
    entryMethod: 'Manual check', security: 'CCTV only',
    active: true, lat: 8.9003, lng: 76.6019,
    imageUrl: 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?auto=format&fit=crop&w=800&q=80',
    slots: generateInitialSlots(14, 10, 1),
  ),
  ParkingLot(
    id: '4', name: 'Market Complex', code: 'LOT-D',
    address: 'Market Road, Kollam', city: 'Kollam', distance: 0.5,
    totalSlots: 20, carSlots: 10, bikeSlots: 10, availableSlots: 3, rate: 15, bikeRate: 8, dayRate: 100,
    rating: 3.9, hours: '7 AM – 9 PM',
    amenities: ['CCTV'],
    entryMethod: 'Manual check', security: 'CCTV only',
    active: true, lat: 8.8952, lng: 76.6098,
    imageUrl: 'https://images.unsplash.com/photo-1573348722427-f1d6819fdf98?auto=format&fit=crop&w=800&q=80',
    slots: generateInitialSlots(10, 10, 1),
  ),
];

final List<String> slotStatuses = [
  'oc','av','av','me','av','av','oc','av','av','oc','rs','av','av','av','oc','oc','av','av','oc','rs','av','av','av','av'
];

final seedReviews = [
  Review(
    lotId: '1', userName: 'Arjun Menon', userInitials: 'AM',
    stars: 5, comment: 'Very clean and well-lit. QR entry is smooth and fast.',
    date: DateTime.now().subtract(const Duration(days: 2)),
  ),
  Review(
    lotId: '1', userName: 'Sreelakshmi R', userInitials: 'SR',
    stars: 4, comment: 'Great location. Slightly pricey but worth it for the safety.',
    date: DateTime.now().subtract(const Duration(days: 5)),
    adminReply: 'Thank you! We keep rates competitive for the services offered.',
  ),
  Review(
    lotId: '2', userName: 'Rajan Kumar', userInitials: 'RK',
    stars: 4, comment: 'Good for station visits. Gets busy in evenings.',
    date: DateTime.now().subtract(const Duration(days: 1)),
  ),
  Review(
    lotId: '3', userName: 'Divya S', userInitials: 'DS',
    stars: 5, comment: 'Love the beach view! Plenty of space always.',
    date: DateTime.now().subtract(const Duration(days: 3)),
  ),
];

const amenitiesAll = [
  '24/7 lighting','Accessible slots','EV charging','Wash area',
  'Restrooms','Shopping nearby','CCTV','Guarded','Wi-Fi',
];

const payMethods = [
  {'label':'UPI / GPay','sub':'Instant payment','char':'U'},
  {'label':'Credit / Debit card','sub':'Visa, Mastercard, RuPay','char':'C'},
  {'label':'ParkEase Wallet','sub':'Balance: ₹350','char':'W'},
  {'label':'Net banking','sub':'All major banks','char':'N'},
];
