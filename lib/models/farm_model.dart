import 'package:cloud_firestore/cloud_firestore.dart';

class FarmModel {
  const FarmModel({
    required this.id,
    required this.ownerId,
    required this.farmName,
    this.description = '',
    this.area = '',
    this.address = '',
    this.ownerName = '',
    this.ownerPhone = '',
    this.whatsappNumber = '',
    this.photos = const [],
    this.guestCapacity = 0,
    this.acRooms = 0,
    this.parkingCapacity = 0,
    this.outsideCateringAllowed = false,
    this.googleMapsLink = '',
    this.youtubeVideoLink = '',
    this.bookedDates = const [],
    this.isApproved = false,
    this.subscriptionEndDate,
    this.createdAt,
  });

  final String id;
  final String ownerId;
  final String farmName;
  final String description;
  final String area;
  final String address;
  final String ownerName;
  final String ownerPhone;
  final String whatsappNumber;
  final List<String> photos;
  final int guestCapacity;
  final int acRooms;
  final int parkingCapacity;
  final bool outsideCateringAllowed;
  final String googleMapsLink;
  final String youtubeVideoLink;
  final List<String> bookedDates;
  final bool isApproved;
  final DateTime? subscriptionEndDate;
  final DateTime? createdAt;

  bool get hasActiveSubscription =>
      subscriptionEndDate != null &&
      subscriptionEndDate!.isAfter(DateTime.now());

  bool get visibleToCustomers => isApproved && hasActiveSubscription;

  bool isDateBooked(DateTime date) => bookedDates.contains(dateKey(date));

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  factory FarmModel.fromMap(String id, Map<String, dynamic> map) {
    DateTime? readDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return FarmModel(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      farmName: map['farmName'] as String? ?? '',
      description: map['description'] as String? ?? '',
      area: map['area'] as String? ?? '',
      address: map['address'] as String? ?? '',
      ownerName: map['ownerName'] as String? ?? '',
      ownerPhone: map['ownerPhone'] as String? ?? '',
      whatsappNumber: map['whatsappNumber'] as String? ?? '',
      photos: List<String>.from(map['photos'] as List? ?? const []),
      guestCapacity: (map['guestCapacity'] as num?)?.toInt() ?? 0,
      acRooms: (map['acRooms'] as num?)?.toInt() ?? 0,
      parkingCapacity: (map['parkingCapacity'] as num?)?.toInt() ?? 0,
      outsideCateringAllowed: map['outsideCateringAllowed'] as bool? ?? false,
      googleMapsLink: map['googleMapsLink'] as String? ?? '',
      youtubeVideoLink: map['youtubeVideoLink'] as String? ?? '',
      bookedDates: List<String>.from(map['bookedDates'] as List? ?? const []),
      isApproved: map['isApproved'] as bool? ?? false,
      subscriptionEndDate: readDate(map['subscriptionEndDate']),
      createdAt: readDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'farmName': farmName,
        'description': description,
        'area': area,
        'address': address,
        'ownerName': ownerName,
        'ownerPhone': ownerPhone,
        'whatsappNumber': whatsappNumber,
        'photos': photos,
        'guestCapacity': guestCapacity,
        'acRooms': acRooms,
        'parkingCapacity': parkingCapacity,
        'outsideCateringAllowed': outsideCateringAllowed,
        'googleMapsLink': googleMapsLink,
        'youtubeVideoLink': youtubeVideoLink,
        'bookedDates': bookedDates,
        'isApproved': isApproved,
        'subscriptionEndDate': subscriptionEndDate == null
            ? null
            : Timestamp.fromDate(subscriptionEndDate!),
        'createdAt': createdAt == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(createdAt!),
      };

  FarmModel copyWith({
    String? farmName,
    String? description,
    String? area,
    String? address,
    String? ownerName,
    String? ownerPhone,
    String? whatsappNumber,
    List<String>? photos,
    int? guestCapacity,
    int? acRooms,
    int? parkingCapacity,
    bool? outsideCateringAllowed,
    String? googleMapsLink,
    String? youtubeVideoLink,
    List<String>? bookedDates,
    bool? isApproved,
    DateTime? subscriptionEndDate,
  }) {
    return FarmModel(
      id: id,
      ownerId: ownerId,
      farmName: farmName ?? this.farmName,
      description: description ?? this.description,
      area: area ?? this.area,
      address: address ?? this.address,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      photos: photos ?? this.photos,
      guestCapacity: guestCapacity ?? this.guestCapacity,
      acRooms: acRooms ?? this.acRooms,
      parkingCapacity: parkingCapacity ?? this.parkingCapacity,
      outsideCateringAllowed:
          outsideCateringAllowed ?? this.outsideCateringAllowed,
      googleMapsLink: googleMapsLink ?? this.googleMapsLink,
      youtubeVideoLink: youtubeVideoLink ?? this.youtubeVideoLink,
      bookedDates: bookedDates ?? this.bookedDates,
      isApproved: isApproved ?? this.isApproved,
      subscriptionEndDate: subscriptionEndDate ?? this.subscriptionEndDate,
      createdAt: createdAt,
    );
  }
}
